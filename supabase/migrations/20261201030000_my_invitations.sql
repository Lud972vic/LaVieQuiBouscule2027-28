-- =====================================================================
-- Phase 2 — Invitations reçues : la RLS masque le cercle à l'invité
-- (pas encore membre). Cette RPC security definer renvoie les
-- invitations en attente de l'utilisateur courant, avec le nom du
-- cercle et de l'invitant — sans ouvrir d'accès au cercle.
-- =====================================================================

create or replace function public.my_pending_invitations()
returns table (
  token text,
  circle_name text,
  role text,
  invited_by_name text,
  expires_at timestamptz
)
language sql
stable
security definer
set search_path = public
as $$
  select
    i.token,
    c.name,
    i.role,
    coalesce(p.display_name, 'Un membre'),
    i.expires_at
  from public.invitations i
  join public.circles c on c.id = i.circle_id
  left join public.profiles p on p.id = i.invited_by
  where i.email = lower(auth.jwt() ->> 'email')
    and i.status = 'pending'
    and i.expires_at > now()
  order by i.created_at desc;
$$;

revoke all on function public.my_pending_invitations() from public;
grant execute on function public.my_pending_invitations() to authenticated;
