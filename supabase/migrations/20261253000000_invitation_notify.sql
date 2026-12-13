-- =====================================================================
-- Notification et e-mail d'invitation (D-85)
--
-- Une invitation adressée à une personne déjà inscrite crée une
-- notification in-app de type `invitation` ; l'e-mail part par le
-- circuit existant (Mailpit en local, Resend en production).
-- Sans compte existant, seul l'e-mail d'invitation est envoyé, avec
-- un lien vers l'inscription. Le token reste dans l'application.
-- =====================================================================

create or replace function public.notify_invitation()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid;
  v_circle text;
  v_inviter text;
  v_base text;
  v_enabled text;
  v_title text;
  v_body text;
begin
  select p.id into v_user
  from auth.users u
  join public.profiles p on p.id = u.id
  where lower(u.email) = lower(new.email);

  select name into v_circle
  from public.circles
  where id = new.circle_id;

  select coalesce(display_name, 'Un proche') into v_inviter
  from public.profiles
  where id = new.invited_by;

  v_title := 'Invitation à rejoindre « ' || coalesce(v_circle, 'un cercle') || ' »';
  v_body := coalesce(v_inviter, 'Un proche') ||
    ' vous invite à rejoindre ce cercle. Ouvrez « Invitations » pour accepter ou refuser.';

  if v_user is not null then
    insert into public.notifications (user_id, type, title, body, payload)
    values (
      v_user,
      'invitation',
      v_title,
      v_body,
      jsonb_build_object('invitation_id', new.id, 'circle_id', new.circle_id)
    );
    return new;
  end if;

  select value into v_enabled
  from public.app_settings
  where key = 'legacy_email_enabled';

  if coalesce(v_enabled, 'false') <> 'true' then
    return new;
  end if;

  select value into v_base
  from public.app_settings
  where key = 'app_base_url';

  perform public.send_legacy_email(
    new.email,
    v_title,
    v_body || E'\n\nCréez votre compte avec cette adresse : ' ||
      coalesce(v_base, '') || '/#/signup'
  );

  return new;
end;
$$;

drop trigger if exists invitations_notify on public.invitations;
create trigger invitations_notify
  after insert on public.invitations
  for each row execute function public.notify_invitation();

revoke all on function public.notify_invitation() from public;

-- E-mail : ajoute les invitations au circuit existant.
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
    'legacy_message', 'legacy_death_report', 'legacy_alive', 'invitation'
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
