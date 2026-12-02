-- =====================================================================
-- Phase 3 — Communication : conversations, messages, médias, réactions
-- Modèle :
--   * conversations 'circle'  : salon du cercle (adhésion synchronisée
--     depuis circle_members — un nouveau membre du cercle rejoint le salon)
--   * conversations 'direct'  : échange privé 1-à-1 (conversation_members)
-- RLS : un admin de cercle ne lit JAMAIS les messages d'autrui
-- (CDC §3) — seules les conversations dont on est membre sont visibles.
-- =====================================================================

-- ---------- Tables ----------

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('circle', 'direct')),
  circle_id uuid references public.circles(id) on delete cascade,
  created_by uuid not null references public.profiles(id),
  title text,
  last_message_at timestamptz,
  created_at timestamptz not null default now(),
  -- un salon 'circle' est rattaché à un cercle, jamais l'inverse
  constraint conversations_circle_kind check (
    (kind = 'circle' and circle_id is not null)
    or (kind = 'direct' and circle_id is null)
  )
);

-- Un seul salon 'circle' par cercle.
create unique index conversations_one_circle_chat
  on public.conversations (circle_id) where kind = 'circle';

create table public.conversation_members (
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  last_read_at timestamptz,
  joined_at timestamptz not null default now(),
  primary key (conversation_id, user_id)
);

create table public.media_assets (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  storage_path text not null unique,
  kind text not null check (kind in ('image', 'video', 'audio', 'file')),
  mime_type text not null,
  size_bytes bigint not null check (size_bytes > 0),
  file_name text,
  created_at timestamptz not null default now()
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  author_id uuid not null references public.profiles(id),
  kind text not null default 'text' check (kind in ('text', 'media')),
  body text check (body is null or char_length(body) <= 4000),
  media_asset_id uuid references public.media_assets(id),
  reply_to_id uuid references public.messages(id) on delete set null,
  created_at timestamptz not null default now(),
  edited_at timestamptz,
  deleted_at timestamptz,
  -- un message texte a un corps, un message média a une pièce jointe
  constraint messages_content_check check (
    (kind = 'text' and body is not null and char_length(trim(body)) > 0)
    or (kind = 'media' and media_asset_id is not null)
  )
);
create index messages_conversation_idx
  on public.messages (conversation_id, created_at desc);

create table public.message_reactions (
  message_id uuid not null references public.messages(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  emoji text not null check (char_length(emoji) between 1 and 8),
  created_at timestamptz not null default now(),
  primary key (message_id, user_id, emoji)
);

-- ---------- Helpers (security definer : évite la récursion RLS) ----------

create or replace function public.is_conversation_member(
  p_conversation_id uuid, p_user_id uuid
) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.conversation_members cm
    where cm.conversation_id = p_conversation_id
      and cm.user_id = p_user_id
  );
$$;

-- Lecture d'un média : propriétaire, ou membre d'une conversation
-- contenant un message qui référence ce média.
create or replace function public.can_read_media_asset(
  p_media_id uuid, p_user_id uuid
) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.media_assets ma
    where ma.id = p_media_id
      and (ma.owner_id = p_user_id
           or exists (
             select 1 from public.messages m
             join public.conversation_members cm
               on cm.conversation_id = m.conversation_id
             where m.media_asset_id = ma.id
               and cm.user_id = p_user_id))
  );
$$;

-- ---------- RLS ----------

alter table public.conversations enable row level security;
alter table public.conversation_members enable row level security;
alter table public.messages enable row level security;
alter table public.message_reactions enable row level security;
alter table public.media_assets enable row level security;

create policy conversations_select on public.conversations
  for select to authenticated
  using (public.is_conversation_member(id, auth.uid()));

create policy conversation_members_select on public.conversation_members
  for select to authenticated
  using (public.is_conversation_member(conversation_id, auth.uid()));

create policy messages_select on public.messages
  for select to authenticated
  using (
    deleted_at is null
    and public.is_conversation_member(conversation_id, auth.uid())
  );

create policy messages_insert on public.messages
  for insert to authenticated
  with check (
    author_id = auth.uid()
    and public.is_conversation_member(conversation_id, auth.uid())
  );

-- Modification : uniquement l'auteur (édition du corps, suppression douce).
create policy messages_update on public.messages
  for update to authenticated
  using (
    author_id = auth.uid()
    and public.is_conversation_member(conversation_id, auth.uid())
  )
  with check (author_id = auth.uid());

-- Pas de DELETE : la suppression est douce (deleted_at).

create policy reactions_select on public.message_reactions
  for select to authenticated
  using (exists (
    select 1 from public.messages m
    where m.id = message_reactions.message_id
      and public.is_conversation_member(m.conversation_id, auth.uid())));

create policy reactions_insert on public.message_reactions
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.messages m
      where m.id = message_reactions.message_id
        and public.is_conversation_member(m.conversation_id, auth.uid())));

create policy reactions_delete on public.message_reactions
  for delete to authenticated
  using (user_id = auth.uid());

create policy media_select on public.media_assets
  for select to authenticated
  using (public.can_read_media_asset(id, auth.uid()));

create policy media_insert on public.media_assets
  for insert to authenticated
  with check (owner_id = auth.uid());

-- ---------- Synchronisation salon de cercle ----------

-- Quand un membre rejoint un cercle, il rejoint aussi son salon
-- de discussion (s'il existe déjà).
create or replace function public.sync_circle_chat_membership()
returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.conversation_members (conversation_id, user_id)
  select c.id, new.user_id
  from public.conversations c
  where c.kind = 'circle' and c.circle_id = new.circle_id
  on conflict do nothing;
  return new;
end;
$$;

create trigger circle_members_sync_chat
  after insert on public.circle_members
  for each row execute function public.sync_circle_chat_membership();

-- Quand le salon d'un cercle est créé, tous les membres actuels
-- du cercle y sont ajoutés.
create or replace function public.populate_circle_chat()
returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.kind = 'circle' and new.circle_id is not null then
    insert into public.conversation_members (conversation_id, user_id)
    select new.id, cm.user_id
    from public.circle_members cm
    where cm.circle_id = new.circle_id
    on conflict do nothing;
  end if;
  return new;
end;
$$;

create trigger conversations_populate_chat
  after insert on public.conversations
  for each row execute function public.populate_circle_chat();

-- ---------- Notification à l'envoi d'un message ----------

create or replace function public.notify_new_message()
returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_author_name text;
  v_conversation_kind text;
  v_circle_name text;
begin
  if new.kind <> 'text' or new.body is null then
    -- les messages média notifient aussi, avec un libellé générique
    null;
  end if;

  select display_name into v_author_name
  from public.profiles where id = new.author_id;

  select c.kind, ci.name into v_conversation_kind, v_circle_name
  from public.conversations c
  left join public.circles ci on ci.id = c.circle_id
  where c.id = new.conversation_id;

  insert into public.notifications (user_id, type, title, body, payload)
  select cm.user_id, 'message',
         coalesce(v_author_name, 'Un membre'),
         left(coalesce(new.body, 'A partagé un média'), 140),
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

create trigger messages_notify
  after insert on public.messages
  for each row execute function public.notify_new_message();

-- ---------- RPC : liste des discussions de l'utilisateur ----------

create or replace function public.my_conversations()
returns table (
  id uuid,
  kind text,
  title text,
  peer_id uuid,
  peer_name text,
  last_message_at timestamptz,
  last_message_body text,
  last_message_author text,
  last_message_kind text,
  unread_count bigint
)
language sql stable security definer set search_path = public as $$
  select
    c.id,
    c.kind,
    coalesce(ci.name, c.title) as title,
    -- pour un direct : l'autre participant
    case when c.kind = 'direct' then (
      select cm2.user_id from public.conversation_members cm2
      where cm2.conversation_id = c.id and cm2.user_id <> auth.uid()
      limit 1) end as peer_id,
    case when c.kind = 'direct' then (
      select p.display_name from public.conversation_members cm2
      join public.profiles p on p.id = cm2.user_id
      where cm2.conversation_id = c.id and cm2.user_id <> auth.uid()
      limit 1) end as peer_name,
    c.last_message_at,
    lm.body as last_message_body,
    lp.display_name as last_message_author,
    lm.kind as last_message_kind,
    (select count(*) from public.messages m2
     where m2.conversation_id = c.id
       and m2.deleted_at is null
       and m2.author_id <> auth.uid()
       and (my_read.last_read_at is null
            or m2.created_at > my_read.last_read_at)) as unread_count
  from public.conversations c
  join public.conversation_members my_read
    on my_read.conversation_id = c.id and my_read.user_id = auth.uid()
  left join public.circles ci on ci.id = c.circle_id
  left join lateral (
    select m.body, m.kind, m.author_id, m.created_at
    from public.messages m
    where m.conversation_id = c.id and m.deleted_at is null
    order by m.created_at desc limit 1
  ) lm on true
  left join public.profiles lp on lp.id = lm.author_id
  order by c.last_message_at desc nulls last, c.created_at desc;
$$;

revoke all on function public.my_conversations() from public;
grant execute on function public.my_conversations() to authenticated;

-- ---------- RPC : salon de cercle (get-or-create) ----------

create or replace function public.get_or_create_circle_conversation(
  p_circle_id uuid
) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_conv_id uuid;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;
  if not public.is_circle_member(p_circle_id, auth.uid()) then
    raise exception 'Vous n''êtes pas membre de ce cercle';
  end if;

  select id into v_conv_id from public.conversations
  where kind = 'circle' and circle_id = p_circle_id;

  if v_conv_id is null then
    insert into public.conversations (kind, circle_id, created_by)
    values ('circle', p_circle_id, auth.uid())
    returning id into v_conv_id;
    -- populate_circle_chat ajoute les membres actuels
    -- sync_circle_chat_membership gère les futurs membres
  end if;

  -- S'assurer que l'appelant est bien membre de la conversation
  -- (utile si le cercle a été rejoint après la création du salon).
  insert into public.conversation_members (conversation_id, user_id)
  values (v_conv_id, auth.uid())
  on conflict do nothing;

  return v_conv_id;
end;
$$;

revoke all on function public.get_or_create_circle_conversation(uuid) from public;
grant execute on function public.get_or_create_circle_conversation(uuid) to authenticated;

-- ---------- RPC : conversation directe (get-or-create) ----------

create or replace function public.get_or_create_direct_conversation(
  p_user_id uuid
) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_conv_id uuid;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;
  if p_user_id = auth.uid() then
    raise exception 'Conversation avec soi-même impossible';
  end if;
  -- Les messages privés supposent un cercle commun (CDC §3 :
  -- les droits sont contrôlés individuellement, pas d'accès général).
  if not public.shares_circle_with(auth.uid(), p_user_id) then
    raise exception 'Aucun cercle commun avec cet utilisateur';
  end if;

  -- Conversation directe existante entre les deux ?
  select c.id into v_conv_id
  from public.conversations c
  where c.kind = 'direct'
    and exists (select 1 from public.conversation_members cm
                where cm.conversation_id = c.id and cm.user_id = auth.uid())
    and exists (select 1 from public.conversation_members cm
                where cm.conversation_id = c.id and cm.user_id = p_user_id)
    and (select count(*) from public.conversation_members cm2
         where cm2.conversation_id = c.id) = 2
  limit 1;

  if v_conv_id is null then
    insert into public.conversations (kind, created_by)
    values ('direct', auth.uid())
    returning id into v_conv_id;

    insert into public.conversation_members (conversation_id, user_id)
    values (v_conv_id, auth.uid()), (v_conv_id, p_user_id);
  end if;

  return v_conv_id;
end;
$$;

revoke all on function public.get_or_create_direct_conversation(uuid) from public;
grant execute on function public.get_or_create_direct_conversation(uuid) to authenticated;

-- ---------- RPC : marquer comme lu ----------

create or replace function public.mark_conversation_read(p_conversation_id uuid)
returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_conversation_member(p_conversation_id, auth.uid()) then
    raise exception 'Conversation inconnue';
  end if;
  update public.conversation_members
  set last_read_at = now()
  where conversation_id = p_conversation_id and user_id = auth.uid();
end;
$$;

revoke all on function public.mark_conversation_read(uuid) from public;
grant execute on function public.mark_conversation_read(uuid) to authenticated;
