-- =====================================================================
-- Libération au décès (D-53)
--
-- * un contact de confiance accepté dépose un acte officiel ;
-- * un dossier « grace » de 14 jours est créé pour chaque message
--   `delivery_mode = 'on_death'` ;
-- * le propriétaire peut annuler avec « Je suis en vie » ;
-- * à l'échéance, les messages sont libérés et les destinataires notifiés.
-- =====================================================================

-- Les messages « au décès » ne doivent jamais partir à leur date prévisionnelle.
create or replace function public.release_due_legacy_messages()
returns int
language plpgsql security definer set search_path = public
as $$
declare
  v_msg record;
  v_case uuid;
  v_count int := 0;
begin
  for v_msg in
    select * from public.legacy_messages
    where status in ('sealed', 'scheduled')
      and coalesce(delivery_mode, 'scheduled') <> 'on_death'
      and delivery_date <= current_date
    for update
  loop
    update public.legacy_messages
    set status = 'released', released_at = now()
    where id = v_msg.id;

    select id into v_case
    from public.legacy_cases
    where message_id = v_msg.id and case_type = 'scheduled'
    limit 1;

    if v_case is null then
      insert into public.legacy_cases (message_id, case_type, status, resolved_at)
      values (v_msg.id, 'scheduled', 'delivered', now())
      returning id into v_case;
    else
      update public.legacy_cases
      set status = 'delivered', resolved_at = now()
      where id = v_case;
    end if;

    update public.legacy_recipients
    set delivery_status = 'notified', notified_at = now()
    where message_id = v_msg.id;

    insert into public.legacy_delivery_logs (case_id, recipient_id)
    select v_case, id from public.legacy_recipients
    where message_id = v_msg.id
    on conflict do nothing;

    insert into public.notifications (user_id, type, title, body, payload)
    select r.user_id,
           'legacy_message',
           'Un message pour vous',
           'Un message de ' ||
             coalesce(p.display_name, 'un proche') ||
             ' vient d''être libéré.',
           jsonb_build_object('message_id', v_msg.id)
    from public.legacy_recipients r
    join public.profiles p on p.id = v_msg.author_id
    where r.message_id = v_msg.id and r.user_id is not null;

    v_count := v_count + 1;
  end loop;

  return v_count;
end;
$$;

insert into storage.buckets (id, name, public)
values ('legacy-certificates', 'legacy-certificates', false)
on conflict (id) do nothing;

drop policy if exists legacy_certificates_insert on storage.objects;
create policy legacy_certificates_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'legacy-certificates'
    and exists (
      select 1
      from public.trusted_contacts tc
      where tc.owner_id = ((storage.foldername(name))[1])::uuid
        and tc.contact_user_id = auth.uid()
        and tc.status = 'accepted'
        and tc.active
        and tc.can_signal_death
    )
  );

drop policy if exists legacy_certificates_select on storage.objects;
create policy legacy_certificates_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'legacy-certificates'
    and (
      ((storage.foldername(name))[1])::uuid = auth.uid()
      or exists (
        select 1
        from public.trusted_contacts tc
        where tc.owner_id = ((storage.foldername(name))[1])::uuid
          and tc.contact_user_id = auth.uid()
          and tc.status = 'accepted'
          and tc.active
      )
    )
  );

create or replace function public.report_legacy_death(
  p_owner_id uuid,
  p_certificate_path text
)
returns int
language plpgsql security definer set search_path = public
as $$
declare
  v_contact public.trusted_contacts%rowtype;
  v_msg record;
  v_case uuid;
  v_count int := 0;
  v_case_ids uuid[] := '{}';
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
      death_certificate_path, reported_at, grace_ends_at
    ) values (
      v_msg.id, 'death', 'grace', v_contact.id,
      p_certificate_path, now(), now() + interval '14 days'
    )
    returning id into v_case;

    v_case_ids := array_append(v_case_ids, v_case);
    v_count := v_count + 1;
  end loop;

  if v_count = 0 then
    raise exception 'Aucun message au décès à libérer';
  end if;

  insert into public.notifications (user_id, type, title, body, payload)
  values (
    p_owner_id,
    'legacy_death_report',
    'Un décès a été signalé',
    'Si vous êtes en vie, confirmez-le sans attendre. '
      'Vos messages seront libérés après 14 jours.',
    jsonb_build_object('owner_id', p_owner_id, 'case_ids', v_case_ids)
  );

  return v_count;
end;
$$;

create or replace function public.confirm_legacy_alive(p_owner_id uuid)
returns int
language plpgsql security definer set search_path = public
as $$
declare
  v_reporters uuid[];
  v_reporter uuid;
  v_contact_user uuid;
  v_count int := 0;
begin
  if p_owner_id <> auth.uid() then
    raise exception 'Vous ne pouvez confirmer que votre propre statut';
  end if;

  select array_agg(distinct c.reported_by)
  into v_reporters
  from public.legacy_cases c
  join public.legacy_messages m on m.id = c.message_id
  where m.author_id = p_owner_id
    and c.case_type = 'death'
    and c.status = 'grace';

  update public.legacy_cases c
  set status = 'cancelled',
      alive_reported_at = now(),
      alive_reported_by = auth.uid(),
      resolved_at = now(),
      resolution = 'alive'
  from public.legacy_messages m
  where c.message_id = m.id
    and m.author_id = p_owner_id
    and c.case_type = 'death'
    and c.status = 'grace';

  get diagnostics v_count = row_count;

  if v_reporters is not null then
    foreach v_reporter in array v_reporters loop
      select contact_user_id into v_contact_user
      from public.trusted_contacts
      where id = v_reporter;

      if v_contact_user is not null then
        insert into public.notifications (user_id, type, title, body, payload)
        values (
          v_contact_user,
          'legacy_alive',
          'La personne est en vie',
          'Le signalement de décès a été annulé. Aucun message ne sera libéré.',
          jsonb_build_object('owner_id', p_owner_id)
        );
      end if;
    end loop;
  end if;

  return v_count;
end;
$$;

create or replace function public.my_legacy_death_case()
returns jsonb
language sql security definer stable set search_path = public
as $$
  select jsonb_build_object(
    'case_id', c.id,
    'message_id', c.message_id,
    'reported_at', c.reported_at,
    'grace_ends_at', c.grace_ends_at,
    'reporter_name', tc.display_name
  )
  from public.legacy_cases c
  join public.legacy_messages m on m.id = c.message_id
  left join public.trusted_contacts tc on tc.id = c.reported_by
  where m.author_id = auth.uid()
    and c.case_type = 'death'
    and c.status = 'grace'
  order by c.created_at desc
  limit 1;
$$;

create or replace function public.release_death_legacy_messages()
returns int
language plpgsql security definer set search_path = public
as $$
declare
  v_case record;
  v_count int := 0;
begin
  for v_case in
    select c.id, c.message_id
    from public.legacy_cases c
    join public.legacy_messages m on m.id = c.message_id
    where c.case_type = 'death'
      and c.status = 'grace'
      and c.grace_ends_at <= now()
      and m.status in ('sealed', 'scheduled')
    for update of c
  loop
    update public.legacy_messages
    set status = 'released', released_at = now()
    where id = v_case.message_id;

    update public.legacy_cases
    set status = 'delivered', resolved_at = now()
    where id = v_case.id;

    update public.legacy_recipients
    set delivery_status = 'notified', notified_at = now()
    where message_id = v_case.message_id;

    insert into public.legacy_delivery_logs (case_id, recipient_id)
    select v_case.id, id from public.legacy_recipients
    where message_id = v_case.message_id
    on conflict do nothing;

    insert into public.notifications (user_id, type, title, body, payload)
    select r.user_id,
           'legacy_message',
           'Un message pour vous',
           'Un message de ' ||
             coalesce(p.display_name, 'un proche') ||
             ' vous a été confié.',
           jsonb_build_object('message_id', v_case.message_id)
    from public.legacy_recipients r
    join public.legacy_messages m on m.id = r.message_id
    join public.profiles p on p.id = m.author_id
    where r.message_id = v_case.message_id and r.user_id is not null;

    v_count := v_count + 1;
  end loop;

  return v_count;
end;
$$;

revoke all on function public.report_legacy_death(uuid, text) from public;
grant execute on function public.report_legacy_death(uuid, text) to authenticated;
revoke all on function public.confirm_legacy_alive(uuid) from public;
grant execute on function public.confirm_legacy_alive(uuid) to authenticated;
revoke all on function public.my_legacy_death_case() from public;
grant execute on function public.my_legacy_death_case() to authenticated;
revoke all on function public.release_death_legacy_messages() from public;
grant execute on function public.release_death_legacy_messages() to authenticated;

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
      'select public.release_due_legacy_messages() + public.release_death_legacy_messages();'
    );
  end if;
end;
$$;
