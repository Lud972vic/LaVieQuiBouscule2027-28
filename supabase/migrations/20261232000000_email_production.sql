-- =====================================================================
-- E-mails de production (D-67) : Mailpit en local, Resend en production.
-- La clé Resend vit dans Supabase Vault, jamais dans app_settings.
-- =====================================================================

insert into public.app_settings (key, value) values
  ('legacy_email_provider', 'mailpit'),
  ('legacy_email_from', 'La vie qui bouscule <noreply@laviequibouscule.test>'),
  ('legacy_email_api_key_secret', 'resend_api_key')
on conflict (key) do nothing;

create or replace function public.send_legacy_email(
  p_to text,
  p_subject text,
  p_text text
)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_provider text;
  v_from text;
  v_secret_name text;
  v_api_key text;
  v_mailpit_url text;
begin
  if p_to is null or p_to = '' then
    return;
  end if;

  select value into v_provider
  from public.app_settings where key = 'legacy_email_provider';

  select value into v_from
  from public.app_settings where key = 'legacy_email_from';

  select value into v_secret_name
  from public.app_settings where key = 'legacy_email_api_key_secret';

  if coalesce(v_provider, 'mailpit') = 'resend' then
    select decrypted_secret into v_api_key
    from vault.decrypted_secrets
    where name = coalesce(v_secret_name, 'resend_api_key')
    limit 1;

    if v_api_key is null or v_api_key = '' then
      return;
    end if;

    perform net.http_post(
      url := 'https://api.resend.com/emails',
      body := jsonb_build_object(
        'from', coalesce(v_from, 'La vie qui bouscule <noreply@laviequibouscule.test>'),
        'to', jsonb_build_array(p_to),
        'subject', p_subject,
        'text', p_text
      ),
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'Authorization', 'Bearer ' || v_api_key
      )
    );
    return;
  end if;

  select value into v_mailpit_url
  from public.app_settings where key = 'legacy_mail_endpoint';

  if v_mailpit_url is null or v_mailpit_url = '' then
    return;
  end if;

  perform net.http_post(
    url := v_mailpit_url,
    body := jsonb_build_object(
      'From', jsonb_build_object(
        'Email', 'noreply@laviequibouscule.test',
        'Name', 'La vie qui bouscule'
      ),
      'To', jsonb_build_array(jsonb_build_object('Email', p_to)),
      'Subject', p_subject,
      'Text', p_text
    ),
    headers := '{"Content-Type":"application/json"}'::jsonb
  );
exception when others then
  null;
end;
$$;
