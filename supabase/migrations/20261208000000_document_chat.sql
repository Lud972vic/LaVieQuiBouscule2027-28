-- =====================================================================
-- Partage d'un document dans le chat de son cercle (décision D-41).
--
-- Un message de type 'document' référence la ligne `documents` : ce n'est
-- PAS une copie du contenu. Le titre et le texte restent donc synchronisés,
-- et le document reste modifiable depuis l'éditeur.
--
-- Garde-fous :
--   * un document ne peut être partagé que dans le chat de SON cercle ;
--   * le partage passe par une RPC qui vérifie l'appartenance au cercle ;
--   * supprimer le document supprime les cartes de chat associées.
-- =====================================================================

-- ---------- Schéma ----------

alter table public.messages
  add column if not exists document_id uuid
  references public.documents(id) on delete cascade;

-- Le type 'document' rejoint 'text' et 'media'.
alter table public.messages
  drop constraint if exists messages_kind_check;
alter table public.messages
  add constraint messages_kind_check
  check (kind in ('text', 'media', 'document'));

-- Un message texte a un corps, un média a un fichier, un document a une
-- référence. Les colonnes des autres types restent vides.
alter table public.messages
  drop constraint if exists messages_content_check;
alter table public.messages
  add constraint messages_content_check check (
    (
      kind = 'text'
      and body is not null
      and char_length(trim(body)) > 0
      and media_asset_id is null
      and document_id is null
    )
    or (
      kind = 'media'
      and media_asset_id is not null
      and document_id is null
    )
    or (
      kind = 'document'
      and document_id is not null
      and media_asset_id is null
    )
  );

create index if not exists messages_document_id_idx
  on public.messages(document_id)
  where document_id is not null;

-- ---------- Garde-fou : même cercle uniquement ----------

-- Même si un client contourne l'interface et insère directement un message,
-- la base refuse un document partagé dans une conversation privée ou dans
-- le chat d'un autre cercle. `security definer` permet de lire `documents`
-- et `conversations` sans dépendre de la RLS de l'appelant.
create or replace function public.validate_document_message()
returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_document_circle uuid;
  v_conversation_kind text;
  v_conversation_circle uuid;
begin
  if new.kind <> 'document' then
    return new;
  end if;

  select d.circle_id into v_document_circle
  from public.documents d
  where d.id = new.document_id;

  select c.kind, c.circle_id into v_conversation_kind, v_conversation_circle
  from public.conversations c
  where c.id = new.conversation_id;

  if v_document_circle is null
     or v_conversation_kind <> 'circle'
     or v_conversation_circle <> v_document_circle then
    raise exception
      'Un document ne peut être partagé que dans le chat de son cercle';
  end if;

  return new;
end;
$$;

drop trigger if exists messages_validate_document on public.messages;
create trigger messages_validate_document
  before insert or update on public.messages
  for each row execute function public.validate_document_message();

-- ---------- RPC utilisée par l'application ----------

create or replace function public.share_document_in_circle_chat(
  p_document_id uuid
) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_circle_id uuid;
  v_conversation_id uuid;
  v_message_id uuid;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;

  select d.circle_id into v_circle_id
  from public.documents d
  where d.id = p_document_id;

  if v_circle_id is null then
    raise exception 'Document introuvable';
  end if;

  if not public.is_circle_member(v_circle_id, auth.uid()) then
    raise exception 'Vous n''êtes pas membre de ce cercle';
  end if;

  -- Crée le salon du cercle au besoin et garantit l'adhésion de l'appelant.
  v_conversation_id := public.get_or_create_circle_conversation(v_circle_id);

  insert into public.messages (conversation_id, author_id, kind, document_id)
  values (v_conversation_id, auth.uid(), 'document', p_document_id)
  returning id into v_message_id;

  return v_message_id;
end;
$$;

revoke all on function public.share_document_in_circle_chat(uuid) from public;
grant execute on function public.share_document_in_circle_chat(uuid)
  to authenticated;

-- ---------- Notification : libellé correct ----------

-- La fonction d'origine annonçait « A partagé un média » pour tout message
-- sans corps. On distingue maintenant les documents.
create or replace function public.notify_new_message()
returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_author_name text;
  v_circle_name text;
begin
  select display_name into v_author_name
  from public.profiles where id = new.author_id;

  select ci.name into v_circle_name
  from public.conversations c
  left join public.circles ci on ci.id = c.circle_id
  where c.id = new.conversation_id;

  insert into public.notifications (user_id, type, title, body, payload)
  select cm.user_id, 'message',
         coalesce(v_author_name, 'Un membre'),
         left(
           coalesce(
             new.body,
             case new.kind
               when 'document' then 'A partagé un document'
               else 'A partagé un média'
             end
           ),
           140
         ),
         jsonb_build_object(
           'conversation_id', new.conversation_id,
           'message_id', new.id,
           'circle_name', v_circle_name)
  from public.conversation_members cm
  where cm.conversation_id = new.conversation_id
    and cm.user_id <> new.author_id;

  return new;
end;
$$;
