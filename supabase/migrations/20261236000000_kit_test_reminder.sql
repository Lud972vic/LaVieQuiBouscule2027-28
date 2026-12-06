-- =====================================================================
-- Rappel annuel du test du kit (D-72)
-- =====================================================================

alter table public.continuity_kits
  add column if not exists last_test_reminder_at timestamptz;

create or replace function public.check_continuity_kit_tests()
returns int
language plpgsql security definer set search_path = public
as $$
declare
  v_kit record;
  v_count int := 0;
begin
  for v_kit in
    select * from public.continuity_kits
    where status = 'active'
      and (last_tested_at is null or last_tested_at < now() - interval '1 year')
      and (last_test_reminder_at is null
           or last_test_reminder_at < now() - interval '30 days')
    for update
  loop
    insert into public.notifications (user_id, type, title, body, payload)
    values (
      v_kit.owner_id,
      'legacy_kit_test_due',
      'Il est temps de tester votre kit',
      'Cela fait plus d’un an (ou jamais) que les deux parts du kit n’ont '
        'pas été vérifiées. Testez-les depuis votre profil.',
      jsonb_build_object('kit_id', v_kit.id, 'version', v_kit.version)
    );
    update public.continuity_kits
    set last_test_reminder_at = now()
    where id = v_kit.id;
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

create or replace function public.notify_legacy_email()
returns trigger
language plpgsql security definer set search_path = public
as $$
declare
  v_email text;
  v_base text;
  v_path text;
  v_enabled text;
begin
  if new.type not in (
    'legacy_message', 'legacy_death_report', 'legacy_alive',
    'legacy_activity_30', 'legacy_activity_60', 'legacy_contact_check',
    'legacy_death_pending', 'legacy_death_rejected', 'legacy_death_reviewed',
    'legacy_kit_test_due'
  ) then
    return new;
  end if;

  select value into v_enabled
  from public.app_settings where key = 'legacy_email_enabled';
  if coalesce(v_enabled, 'false') <> 'true' then return new; end if;

  select email into v_email from auth.users where id = new.user_id;
  if v_email is null or v_email = '' then return new; end if;

  select value into v_base
  from public.app_settings where key = 'app_base_url';

  v_path := case new.type
    when 'legacy_message' then '/transmission/mots/recus'
    when 'legacy_death_report' then '/transmission/mots'
    when 'legacy_death_pending' then '/transmission/mots'
    when 'legacy_death_rejected' then '/transmission/mots'
    when 'legacy_death_reviewed' then '/profile'
    when 'legacy_activity_30' then '/transmission/mots'
    when 'legacy_activity_60' then '/transmission/mots'
    when 'legacy_contact_check' then '/profile'
    else '/profile'
  end;

  perform public.send_legacy_email(
    v_email, new.title,
    coalesce(new.body, '') || E'\n\n' || coalesce(v_base, '') || v_path
  );
  return new;
end;
$$;

do $$
begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    begin
      perform cron.unschedule('legacy-release-daily');
    exception when others then
      null;
    end;
    perform cron.schedule(
      'legacy-release-daily',
      '15 3 * * *',
      'select public.release_due_legacy_messages() + '
        'public.release_death_legacy_messages() + '
        'public.check_legacy_activity() + '
        'public.check_continuity_kit_tests();'
    );
  end if;
end;
$$;
