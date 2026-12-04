-- =====================================================================
-- Réaction unique par utilisateur et par message — RPC atomique (D-43)
--
-- Objectif : quand un utilisateur choisit un autre emoji, l'ancien est
-- remplacé dans la même transaction. On évite le duo « DELETE puis INSERT »
-- côté client, qui pouvait laisser un état intermédiaire ou échouer si la
-- base n'avait pas encore la bonne clé primaire.
-- =====================================================================

-- ---------- Filet de sécurité : clé primaire (message_id, user_id) ----------
-- Idempotent : si la migration 009 est déjà passée, on ne fait rien.

delete from public.message_reactions a
using public.message_reactions b
where a.message_id = b.message_id
  and a.user_id = b.user_id
  and (a.created_at, a.ctid) < (b.created_at, b.ctid);

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'message_reactions_pkey'
      and conrelid = 'public.message_reactions'::regclass
      and pg_get_constraintdef(oid) = 'PRIMARY KEY (message_id, user_id)'
  ) then
    alter table public.message_reactions
      drop constraint if exists message_reactions_pkey;
    alter table public.message_reactions
      add primary key (message_id, user_id);
  end if;
end;
$$;

-- ---------- RPC : poser / remplacer / retirer sa réaction ----------

create or replace function public.set_message_reaction(
  p_message_id uuid,
  p_emoji text
) returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_existing text;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;

  if p_emoji is null or char_length(p_emoji) not between 1 and 8 then
    raise exception 'Réaction invalide';
  end if;

  if not exists (
    select 1
    from public.messages m
    where m.id = p_message_id
      and public.is_conversation_member(m.conversation_id, auth.uid())
  ) then
    raise exception 'Message introuvable';
  end if;

  select emoji into v_existing
  from public.message_reactions
  where message_id = p_message_id
    and user_id = auth.uid();

  if v_existing = p_emoji then
    -- Même emoji : l'utilisateur retire sa réaction.
    delete from public.message_reactions
    where message_id = p_message_id
      and user_id = auth.uid();
  else
    -- Nouveau choix : remplace l'ancien s'il existe, sinon insère.
    insert into public.message_reactions (message_id, user_id, emoji)
    values (p_message_id, auth.uid(), p_emoji)
    on conflict (message_id, user_id)
    do update set emoji = excluded.emoji, created_at = now();
  end if;
end;
$$;

revoke all on function public.set_message_reaction(uuid, text) from public;
grant execute on function public.set_message_reaction(uuid, text)
  to authenticated;
