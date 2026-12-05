-- =====================================================================
-- Revue humaine de l'acte de décès (D-57)
--
-- Le signalement crée des dossiers `pending`. Un administrateur consulte
-- l'acte, puis valide (grâce 14 j) ou refuse (motif). La grâce ne commence
-- qu'après validation.
-- =====================================================================

alter table public.profiles
  add column if not exists is_admin boolean not null default false;

alter table public.legacy_cases
  add column if not exists certificate_authority text,
  add column if not exists certificate_reference text,
  add column if not exists certificate_issued_on date;

drop policy if exists legacy_cases_select_admin on public.legacy_cases;
create policy legacy_cases_select_admin on public.legacy_cases
  for select to authenticated
  using (exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.is_admin
  ));

drop policy if exists legacy_certificates_select_admin on storage.objects;
create policy legacy_certificates_select_admin on storage.objects
  for select to authenticated
  using (
    bucket_id = 'legacy-certificates'
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.is_admin
    )
  );

drop function if exists public.report_legacy_death(uuid, text);

create or replace function public.report_legacy_death(
  p_owner_id uuid,
  p_certificate_path text,
  p_authority text default null,
  p_reference text default null,
  p_issued_on date default null
)
returns int
language plpgsql security definer set search_path = public
as $$
declare
  v_contact public.trusted_contacts%rowtype;
  v_msg record;
  v_count int := 0;
begin
  select * into v_contact
  from public.trusted_contacts
  where owner_id = p_owner_id
    and contact_user_id = auth.uid()
    and status = 'accepted'
    and active
    and can_signal_death
  limit 1;

  if not found then
    raise exception 'Vous n''êtes pas autorisé à signaler ce décès';
  end if;

  if p_certificate_path is null
     or p_certificate_path not like p_owner_id::text || '/%' then
    raise exception 'Acte officiel invalide';
  end if;

  if p_authority is null or length(trim(p_authority)) < 2 then
    raise exception 'L''autorité émettrice de l''acte est obligatoire';
  end if;

  if exists (
    select 1
    from public.legacy_cases c
    join public.legacy_messages m on m.id = c.message_id
    where m.author_id = p_owner_id
      and c.case_type = 'death'
      and c.status in ('pending', 'grace')
  ) then
    raise exception 'Un signalement est déjà en cours';
  end if;

  for v_msg in
    select *
    from public.legacy_messages
    where author_id = p_owner_id
      and delivery_mode = 'on_death'
      and status in ('sealed', 'scheduled')
    for update
  loop
    insert into public.legacy_cases (
      message_id, case_type, status, reported_by,
      death_certificate_path, certificate_authority,
      certificate_reference, certificate_issued_on, reported_at
    ) values (
      v_msg.id, 'death', 'pending', v_contact.id,
      p_certificate_path, trim(p_authority),
      nullif(trim(coalesce(p_reference, '')), ''), p_issued_on, now()
    );
    v_count := v_count + 1;
  end loop;

  if v_count = 0 then
    raise exception 'Aucun message au décès à libérer';
  end if;

  insert into public.notifications (user_id, type, title, body, payload)
  values (
    p_owner_id,
    'legacy_death_pending',
    'Un acte de décès a été déposé',
    'L’acte est en cours de vérification. Aucune libération n’a été '
      'déclenchée. Vous serez notifié après la revue.',
    jsonb_build_object('owner_id', p_owner_id)
  );

  return v_count;
end;
$$;

create or replace function public.pending_legacy_deaths()
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_is_admin boolean;
  v_result jsonb;
begin
  select coalesce(is_admin, false) into v_is_admin
  from public.profiles where id = auth.uid();

  if not coalesce(v_is_admin, false) then
    raise exception 'Accès réservé aux administrateurs';
  end if;

  select coalesce(jsonb_agg(jsonb_build_object(
    'case_id', c.id,
    'owner_id', m.author_id,
    'owner_name', p.display_name,
    'reporter_name', tc.display_name,
    'certificate_path', c.death_certificate_path,
    'authority', c.certificate_authority,
    'reference', c.certificate_reference,
    'issued_on', c.certificate_issued_on,
    'reported_at', c.reported_at
  ) order by c.reported_at), '[]'::jsonb)
  into v_result
  from public.legacy_cases c
  join public.legacy_messages m on m.id = c.message_id
  join public.profiles p on p.id = m.author_id
  left join public.trusted_contacts tc on tc.id = c.reported_by
  where c.case_type = 'death' and c.status = 'pending';

  return v_result;
end;
$$;

create or replace function public.review_legacy_death(
  p_case_id uuid,
  p_approve boolean,
  p_reason text default null
)
returns int
language plpgsql security definer set search_path = public
as $$
declare
  v_is_admin boolean;
  v_case public.legacy_cases%rowtype;
  v_owner uuid;
  v_reporter_user uuid;
  v_count int := 0;
  v_status text;
begin
  select coalesce(is_admin, false) into v_is_admin
  from public.profiles where id = auth.uid();

  if not coalesce(v_is_admin, false) then
    raise exception 'Accès réservé aux administrateurs';
  end if;

  select * into v_case
  from public.legacy_cases
  where id = p_case_id and case_type = 'death' and status = 'pending'
  for update;

  if not found then
    raise exception 'Dossier introuvable ou déjà traité';
  end if;

  select m.author_id into v_owner
  from public.legacy_messages m where m.id = v_case.message_id;

  select tc.contact_user_id into v_reporter_user
  from public.trusted_contacts tc where tc.id = v_case.reported_by;

  v_status := case when p_approve then 'grace' else 'cancelled' end;

  update public.legacy_cases
  set status = v_status,
      grace_ends_at = case
        when p_approve then now() + interval '14 days'
        else null
      end,
      resolved_at = case when p_approve then null else now() end,
      resolution = case
        when p_approve then null
        else left(coalesce(nullif(trim(p_reason), ''), 'Acte non valide'), 500)
      end
  where case_type = 'death'
    and status = 'pending'
    and death_certificate_path = v_case.death_certificate_path
    and reported_by = v_case.reported_by;

  get diagnostics v_count = row_count;

  if p_approve then
    insert into public.notifications (user_id, type, title, body, payload)
    values (
      v_owner,
      'legacy_death_report',
      'Un décès a été confirmé',
      'L’acte a été vérifié. Vos messages seront libérés après 14 jours '
        'de grâce. Si vous êtes en vie, confirmez-le sans attendre.',
      jsonb_build_object('owner_id', v_owner)
    );
  else
    insert into public.notifications (user_id, type, title, body, payload)
    values (
      v_owner,
      'legacy_death_rejected',
      'Signalement de décès refusé',
      'L’acte déposé n’a pas été validé. Aucun message ne sera libéré.',
      jsonb_build_object('owner_id', v_owner)
    );
  end if;

  if v_reporter_user is not null then
    insert into public.notifications (user_id, type, title, body, payload)
    values (
      v_reporter_user,
      'legacy_death_reviewed',
      'Revue de l’acte de décès',
      case
        when p_approve then 'L’acte a été validé. La grâce de 14 jours commence.'
        else 'L’acte a été refusé. Aucun message ne sera libéré.'
      end,
      jsonb_build_object('owner_id', v_owner, 'approved', p_approve)
    );
  end if;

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
    'legacy_death_pending', 'legacy_death_rejected', 'legacy_death_reviewed'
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
    when 'legacy_activity_30' then '/transmission/mots'
    when 'legacy_activity_60' then '/transmission/mots'
    when 'legacy_contact_check' then '/profile'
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

revoke all on function public.report_legacy_death(uuid, text, text, text, date)
  from public;
grant execute on function public.report_legacy_death(uuid, text, text, text, date)
  to authenticated;
revoke all on function public.pending_legacy_deaths() from public;
grant execute on function public.pending_legacy_deaths() to authenticated;
revoke all on function public.review_legacy_death(uuid, boolean, text) from public;
grant execute on function public.review_legacy_death(uuid, boolean, text)
  to authenticated;

-- Compte d'administration local pour tester la revue.
update public.profiles p
set is_admin = true
from auth.users u
where u.id = p.id and u.email = 'alice@local.fr';
