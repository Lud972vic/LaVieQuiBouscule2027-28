-- =====================================================================
-- Finitions messagerie : temps réel + renvoi d'invitation
--
-- * publie messages / réactions / notifications dans Supabase Realtime ;
-- * `replica identity full` pour que les filtres (conversation_id)
--   fonctionnent aussi sur les mises à jour et suppressions ;
-- * ajoute `invitations.last_sent_at` et la RPC `resend_invitation`
--   (prolonge l'expiration de 14 jours, owner/admin uniquement).
-- =====================================================================

-- ---------- Temps réel ----------

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'messages'
  ) then
    execute 'alter publication supabase_realtime add table public.messages';
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'message_reactions'
  ) then
    execute 'alter publication supabase_realtime add table public.message_reactions';
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'notifications'
  ) then
    execute 'alter publication supabase_realtime add table public.notifications';
  end if;
end;
$$;

alter table public.messages replica identity full;
alter table public.message_reactions replica identity full;

-- ---------- Renvoi d'invitation ----------

alter table public.invitations
  add column if not exists last_sent_at timestamptz;

create or replace function public.resend_invitation(p_invitation_id uuid)
returns timestamptz
language plpgsql
security definer
set search_path = public
as $$
declare
  v_circle_id uuid;
  v_expires_at timestamptz;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;

  select circle_id into v_circle_id
  from public.invitations
  where id = p_invitation_id
    and status = 'pending';

  if v_circle_id is null then
    raise exception 'Invitation introuvable ou déjà traitée';
  end if;

  if public.circle_role(v_circle_id, auth.uid()) not in ('owner', 'admin') then
    raise exception 'Seul le propriétaire ou un administrateur peut relancer une invitation';
  end if;

  update public.invitations
  set expires_at = now() + interval '14 days',
      last_sent_at = now()
  where id = p_invitation_id
  returning expires_at into v_expires_at;

  return v_expires_at;
end;
$$;

revoke all on function public.resend_invitation(uuid) from public;
grant execute on function public.resend_invitation(uuid) to authenticated;
