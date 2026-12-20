-- =====================================================================
-- Correctif : la migration d'invitation (20261253) avait réduit la liste
-- des types d'e-mails envoyés par notify_legacy_email, supprimant les
-- e-mails de décès (pending, refusé, revue), d'activité et de kit.
-- On rétablit la liste complète, invitation comprise.
-- =====================================================================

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
    'legacy_message',
    'legacy_death_report',
    'legacy_death_pending',
    'legacy_death_rejected',
    'legacy_death_reviewed',
    'legacy_alive',
    'legacy_activity_30',
    'legacy_activity_60',
    'legacy_contact_check',
    'legacy_kit_test_due',
    'invitation'
  ) then
    return new;
  end if;

  select value into v_enabled
  from public.app_settings
  where key = 'legacy_email_enabled';

  if coalesce(v_enabled, 'false') <> 'true' then
    return new;
  end if;

  select email into v_email
  from auth.users
  where id = new.user_id;

  if v_email is null or v_email = '' then
    return new;
  end if;

  select value into v_base
  from public.app_settings
  where key = 'app_base_url';

  v_path := case new.type
    when 'legacy_message' then '/transmission/mots/recus'
    when 'legacy_death_report' then '/transmission/mots'
    when 'legacy_death_pending' then '/transmission/mots'
    when 'legacy_death_rejected' then '/transmission/mots'
    when 'legacy_death_reviewed' then '/profile'
    when 'legacy_alive' then '/transmission/mots'
    when 'legacy_kit_test_due' then '/profile'
    when 'invitation' then '/invitations'
    else '/profile'
  end;

  perform public.send_legacy_email(
    v_email,
    new.title,
    coalesce(new.body, '') || E'\n\n' ||
      coalesce(v_base, '') || v_path
  );

  return new;
end;
$$;
