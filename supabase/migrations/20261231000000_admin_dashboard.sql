-- =====================================================================
-- Tableau de bord administrateur (D-79)
-- Agrège les compteurs opérationnels sans exposer les données sensibles.
-- =====================================================================

create or replace function public.admin_dashboard_stats()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_stats jsonb;
begin
  if not exists (
    select 1 from public.profiles
    where id = auth.uid() and is_admin
  ) then
    raise exception 'Réservé aux administrateurs'
      using errcode = '42501';
  end if;

  select jsonb_build_object(
    'profiles', (select count(*) from public.profiles),
    'circles', (select count(*) from public.circles),
    'messages', (select count(*) from public.messages),
    'pending_deaths', (
      select count(*) from public.legacy_cases
      where case_type = 'death' and status = 'pending'
    ),
    'email_issues', (
      select count(*) from public.email_delivery_events
      where event_type in ('email.bounced', 'email.complained', 'email.failed')
    ),
    'audit_events', (select count(*) from public.audit_logs),
    'premium_active', (
      select count(*) from public.subscriptions
      where status = 'active'
    )
  ) into v_stats;

  return v_stats;
end;
$$;

revoke all on function public.admin_dashboard_stats() from public;
grant execute on function public.admin_dashboard_stats() to authenticated;
