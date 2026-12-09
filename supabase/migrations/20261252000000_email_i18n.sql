-- E-mails de transmission : objet et corps bilingues selon profiles.locale.
create or replace function public.notify_legacy_email()
returns trigger
language plpgsql security definer set search_path = public
as $$
declare
  v_email text;
  v_base text;
  v_path text;
  v_enabled text;
  v_locale text;
  v_is_en boolean;
  v_subject text;
  v_body text;
begin
  if new.type not in (
    'legacy_message', 'legacy_death_report', 'legacy_alive'
  ) then
    return new;
  end if;

  select value into v_enabled
  from public.app_settings where key = 'legacy_email_enabled';
  if coalesce(v_enabled, 'false') <> 'true' then
    return new;
  end if;

  select email into v_email from auth.users where id = new.user_id;
  if v_email is null or v_email = '' then
    return new;
  end if;

  select coalesce(locale, 'fr') into v_locale
  from public.profiles where id = new.user_id;
  v_is_en := lower(coalesce(v_locale, 'fr')) like 'en%';

  select value into v_base
  from public.app_settings where key = 'app_base_url';

  v_path := case new.type
    when 'legacy_message' then '/transmission/mots/recus'
    when 'legacy_death_report' then '/transmission/mots'
    else '/profile'
  end;

  if v_is_en then
    v_subject := case new.type
      when 'legacy_message' then 'A message has been delivered'
      when 'legacy_death_report' then 'A death report needs attention'
      else '“I am alive” confirmation received'
    end;
    v_body := 'Hello,' || E'\n\n' || case new.type
      when 'legacy_message' then
        'A message intended for you has been delivered in La vie qui bouscule.'
      when 'legacy_death_report' then
        'A death report has been submitted. It will be reviewed before any release.'
      else
        'Your “I am alive” confirmation has been recorded. No message will be released.'
    end || E'\n\n' || coalesce(v_base, '') || v_path;
  else
    v_subject := new.title;
    v_body := coalesce(new.body, '') || E'\n\n' ||
      coalesce(v_base, '') || v_path;
  end if;

  perform public.send_legacy_email(v_email, v_subject, v_body);
  return new;
end;
$$;
