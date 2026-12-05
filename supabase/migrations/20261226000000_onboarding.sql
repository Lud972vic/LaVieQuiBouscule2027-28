-- =====================================================================
-- Onboarding : introduction affichée une seule fois par utilisateur.
-- =====================================================================

alter table public.profiles
  add column if not exists onboarding_completed_at timestamptz;

create or replace function public.complete_onboarding()
returns void
language plpgsql security definer set search_path = public
as $$
begin
  update public.profiles
  set onboarding_completed_at = now()
  where id = auth.uid();
end;
$$;

revoke all on function public.complete_onboarding() from public;
grant execute on function public.complete_onboarding() to authenticated;
