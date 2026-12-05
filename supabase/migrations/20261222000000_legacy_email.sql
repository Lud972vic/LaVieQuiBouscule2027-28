-- =====================================================================
-- E-mails de transmission (D-55)
--
-- Les notifications in-app restent la source de vérité. Un trigger
-- envoie un e-mail via l'API HTTP de Mailpit (pg_net) pour les événements
-- de transmission. L'URL est configurable dans app_settings.
-- =====================================================================

create extension if not exists pg_net;

create table if not exists public.app_settings (
  key text primary key,
  value text not null
);

alter table public.app_settings enable row level security;

insert into public.app_settings (key, value) values
  ('legacy_mail_endpoint', 'http://host.docker.internal:55324/api/v1/send'),
  ('app_base_url', 'http://127.0.0.1:8092'),
  ('legacy_email_enabled', 'true')
on conflict (key) do nothing;

revoke all on table public.app_settings from anon, authenticated;

create or replace function public.send_legacy_email(
  p_to text,
  p_subject text,
  p_text text
)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_url text;
begin
  if p_to is null or p_to = '' then
    return;
  end if;

  select value into v_url
  from public.app_settings
  where key = 'legacy_mail_endpoint';

  if v_url is null or v_url = '' then
    return;
  end if;

  perform net.http_post(
    url := v_url,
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
  -- Une panne d'e-mail ne doit jamais bloquer une notification en base.
  null;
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
    'legacy_message', 'legacy_death_report', 'legacy_alive'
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

drop trigger if exists notifications_legacy_email on public.notifications;
create trigger notifications_legacy_email
  after insert on public.notifications
  for each row execute function public.notify_legacy_email();

revoke all on function public.send_legacy_email(text, text, text) from public;
grant execute on function public.send_legacy_email(text, text, text)
  to authenticated;
revoke all on function public.notify_legacy_email() from public;
