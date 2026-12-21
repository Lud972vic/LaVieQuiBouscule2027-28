-- Audit sécurité du 21/12/2026.
--
-- 1. Un utilisateur pouvait modifier `is_admin` (et `suspended_at`) sur sa
--    propre ligne `profiles` : la policy autorisait l'UPDATE de toute la
--    ligne. Le trigger ci-dessous réserve ces colonnes aux admins.
-- 2. Les helpers `circle_role`, `is_premium` et `can_read_media_asset`
--    acceptaient l'UUID d'un autre utilisateur et révélaient son rôle, son
--    statut Premium ou ses droits sur un média. Ils ne répondent plus que
--    pour l'appelant (ou un admin / service_role).
-- 3. Les fonctions de démo `demo_ensure_*` étaient exécutables par `anon`
--    et `authenticated` ; elles sont révoquées (le seed local les appelle
--    en tant que postgres).

create or replace function public.guard_profile_privileges()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  -- Les fonctions d'administration (security definer) et le seed local
  -- s'exécutent en postgres : leurs propres contrôles (AAL2, local) ont
  -- déjà eu lieu.
  if current_user in ('postgres', 'supabase_admin', 'service_role') then
    return new;
  end if;

  if new.is_admin is distinct from old.is_admin
     and not public.is_current_admin() then
    raise exception 'Seul un administrateur peut modifier le rôle admin.'
      using errcode = '42501';
  end if;

  if (new.suspended_at is distinct from old.suspended_at
      or new.suspended_reason is distinct from old.suspended_reason)
     and not public.is_current_admin() then
    raise exception 'Seul un administrateur peut suspendre un compte.'
      using errcode = '42501';
  end if;

  return new;
end;
$$;

drop trigger if exists profiles_privileges_guard on public.profiles;
create trigger profiles_privileges_guard
before update on public.profiles
for each row execute function public.guard_profile_privileges();

create or replace function public.circle_role(p_circle_id uuid, p_user_id uuid)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select case
    when p_user_id = auth.uid()
      or coalesce(auth.jwt() ->> 'role', '') = 'service_role'
      or exists (
        select 1 from public.circle_members me
        where me.circle_id = p_circle_id
          and me.user_id = auth.uid()
          and me.role in ('owner', 'admin')
      )
    then (
      select role from public.circle_members
      where circle_id = p_circle_id and user_id = p_user_id
    )
    else null
  end;
$$;

create or replace function public.is_premium(p_user uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select case
    when p_user = auth.uid()
      or public.is_current_admin()
      or coalesce(auth.jwt() ->> 'role', '') = 'service_role'
    then exists (
      select 1
      from public.subscriptions s
      where s.user_id = p_user
        and s.status in ('active', 'trialing')
        and (s.current_period_end is null or s.current_period_end > now())
    )
    else null
  end;
$$;

create or replace function public.can_read_media_asset(
  p_media_id uuid,
  p_user_id uuid
)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select case
    when p_user_id = auth.uid()
      or public.is_current_admin()
      or coalesce(auth.jwt() ->> 'role', '') = 'service_role'
    then exists (
      select 1 from public.media_assets ma
      where ma.id = p_media_id
        and (
          ma.owner_id = p_user_id
          or exists (
            select 1 from public.messages m
            join public.conversation_members cm
              on cm.conversation_id = m.conversation_id
            where m.media_asset_id = ma.id
              and cm.user_id = p_user_id
          )
          or exists (
            select 1
            from public.album_items ai
            join public.albums a on a.id = ai.album_id
            where ai.media_asset_id = ma.id
              and public.is_circle_member(a.circle_id, p_user_id)
          )
          or exists (
            select 1 from public.memories me
            where me.media_asset_id = ma.id
              and public.is_circle_member(me.circle_id, p_user_id)
          )
        )
    )
    else false
  end;
$$;

do $$
begin
  if to_regprocedure('public.demo_ensure_admin()') is not null then
    execute 'revoke all on function public.demo_ensure_admin() from anon, authenticated';
  end if;
  if to_regprocedure('public.demo_ensure_accounts()') is not null then
    execute 'revoke all on function public.demo_ensure_accounts() from anon, authenticated';
  end if;
  if to_regprocedure('public.demo_ensure_users()') is not null then
    execute 'revoke all on function public.demo_ensure_users() from anon, authenticated';
  end if;
end;
$$;
