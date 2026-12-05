-- =====================================================================
-- Moteur de libération à date fixe (D-36 / D-50 / D-51)
--
-- * libère les messages scellés dont la date est atteinte ;
-- * crée le dossier de livraison, notifie les destinataires ;
-- * autorise les destinataires à lire le message et ses pièces jointes ;
-- * leur donne accès à la clé Vault de l'auteur (plateforme, pas E2E).
-- =====================================================================

create policy legacy_messages_select_recipient on public.legacy_messages
  for select to authenticated
  using (
    status = 'released'
    and public.is_released_message_recipient(id)
  );

create policy legacy_attachments_select_recipient
  on public.legacy_message_attachments
  for select to authenticated
  using (exists (
    select 1 from public.legacy_messages m
    where m.id = legacy_message_attachments.message_id
      and m.status = 'released'
      and public.is_released_message_recipient(m.id)
  ));

create policy legacy_media_select_recipient on storage.objects
  for select to authenticated
  using (
    bucket_id = 'legacy-media'
    and exists (
      select 1
      from public.legacy_message_attachments a
      join public.legacy_messages m on m.id = a.message_id
      where a.storage_path = name
        and m.status = 'released'
        and public.is_released_message_recipient(m.id)
    )
  );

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

create or replace function public.get_released_legacy_message(p_id uuid)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_result jsonb;
begin
  if not public.is_released_message_recipient(p_id) then
    raise exception 'Message non accessible';
  end if;

  select jsonb_build_object(
    'id', m.id,
    'title', m.title,
    'content_envelope', m.content_envelope,
    'author_name', p.display_name,
    'attachments', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', a.id,
        'file_name', a.file_name,
        'mime_type', a.mime_type,
        'kind', a.kind,
        'storage_path', a.storage_path,
        'envelope', a.envelope
      ))
      from public.legacy_message_attachments a
      where a.message_id = m.id
    ), '[]'::jsonb)
  ) into v_result
  from public.legacy_messages m
  join public.profiles p on p.id = m.author_id
  where m.id = p_id and m.status = 'released';

  return v_result;
end;
$$;

create or replace function public.get_released_legacy_key(p_id uuid)
returns text
language plpgsql security definer set search_path = public, vault
as $$
declare
  v_author uuid;
  v_key text;
begin
  if not public.is_released_message_recipient(p_id) then
    raise exception 'Message non accessible';
  end if;

  select author_id into v_author
  from public.legacy_messages
  where id = p_id and status = 'released';

  select decrypted_secret into v_key
  from vault.decrypted_secrets
  where name = 'legacy_key_' || v_author::text
  limit 1;

  return v_key;
end;
$$;

revoke all on function public.release_due_legacy_messages() from public;
grant execute on function public.release_due_legacy_messages() to authenticated;
revoke all on function public.get_released_legacy_message(uuid) from public;
grant execute on function public.get_released_legacy_message(uuid) to authenticated;
revoke all on function public.get_released_legacy_key(uuid) from public;
grant execute on function public.get_released_legacy_key(uuid) to authenticated;

-- Job quotidien si pg_cron est disponible.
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
      'select public.release_due_legacy_messages();'
    );
  end if;
end;
$$;
