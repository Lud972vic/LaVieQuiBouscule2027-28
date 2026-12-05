-- =====================================================================
-- Vérification d'activité (D-02 / D-56)
--
-- 30 j : rappel au propriétaire ; 60 j : second rappel ;
-- 90 j : prise de nouvelles auprès des contacts de confiance.
-- Aucun décès n'est déduit.
-- =====================================================================

create table if not exists public.legacy_activity (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  last_active_at timestamptz not null default now(),
  last_stage int not null default 0
    check (last_stage in (0, 30, 60, 90)),
  updated_at timestamptz not null default now()
);

alter table public.legacy_activity enable row level security;

drop policy if exists legacy_activity_select on public.legacy_activity;
create policy legacy_activity_select on public.legacy_activity
  for select to authenticated
  using (user_id = auth.uid());

insert into public.legacy_activity (user_id, last_active_at, last_stage)
select m.author_id,
       coalesce(max(u.last_sign_in_at), now()),
       0
from public.legacy_messages m
join auth.users u on u.id = m.author_id
group by m.author_id
on conflict (user_id) do nothing;

create or replace function public.touch_legacy_activity()
returns void
language plpgsql security definer set search_path = public
as $$
begin
  if auth.uid() is null then
    return;
  end if;

  insert into public.legacy_activity (user_id, last_active_at, last_stage)
  values (auth.uid(), now(), 0)
  on conflict (user_id) do update
    set last_active_at = now(),
        last_stage = 0,
        updated_at = now();
end;
$$;

create or replace function public.check_legacy_activity()
returns int
language plpgsql security definer set search_path = public
as $$
declare
  v_row record;
  v_contact record;
  v_owner_name text;
  v_count int := 0;
begin
  for v_row in
    select a.*
    from public.legacy_activity a
    where a.last_stage = 0
      and a.last_active_at <= now() - interval '30 days'
      and exists (
        select 1 from public.legacy_messages m
        where m.author_id = a.user_id
          and m.status in ('sealed', 'scheduled')
      )
    for update
  loop
    insert into public.notifications (user_id, type, title, body, payload)
    values (
      v_row.user_id,
      'legacy_activity_30',
      'Comment allez-vous ?',
      'Cela fait 30 jours que vous ne vous êtes pas connecté. '
        'Vos messages sont conservés, rien n’a été libéré.',
      jsonb_build_object('stage', 30)
    );
    update public.legacy_activity
    set last_stage = 30, updated_at = now()
    where user_id = v_row.user_id;
    v_count := v_count + 1;
  end loop;

  for v_row in
    select a.*
    from public.legacy_activity a
    where a.last_stage = 30
      and a.last_active_at <= now() - interval '60 days'
    for update
  loop
    insert into public.notifications (user_id, type, title, body, payload)
    values (
      v_row.user_id,
      'legacy_activity_60',
      'Toujours là ?',
      'Cela fait 60 jours sans connexion. Vos messages restent scellés. '
        'Si vous êtes en vie, ouvrez simplement l’application.',
      jsonb_build_object('stage', 60)
    );
    update public.legacy_activity
    set last_stage = 60, updated_at = now()
    where user_id = v_row.user_id;
    v_count := v_count + 1;
  end loop;

  for v_row in
    select a.*
    from public.legacy_activity a
    where a.last_stage = 60
      and a.last_active_at <= now() - interval '90 days'
    for update
  loop
    select coalesce(display_name, 'Un proche') into v_owner_name
    from public.profiles
    where id = v_row.user_id;

    for v_contact in
      select tc.contact_user_id, tc.display_name
      from public.trusted_contacts tc
      where tc.owner_id = v_row.user_id
        and tc.contact_user_id is not null
        and tc.status = 'accepted'
        and tc.active
    loop
      insert into public.notifications (user_id, type, title, body, payload)
      values (
        v_contact.contact_user_id,
        'legacy_contact_check',
        'Prenez des nouvelles de ' || v_owner_name,
        'Cela fait 90 jours que ' || v_owner_name || ' ne s’est pas '
          'connecté. Aucun décès n’est déduit : prenez simplement de ses '
          'nouvelles. Le kit de continuité reste inactif.',
        jsonb_build_object('owner_id', v_row.user_id, 'stage', 90)
      );
    end loop;

    update public.legacy_activity
    set last_stage = 90, updated_at = now()
    where user_id = v_row.user_id;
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
    'legacy_activity_30', 'legacy_activity_60', 'legacy_contact_check'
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

revoke all on function public.touch_legacy_activity() from public;
grant execute on function public.touch_legacy_activity() to authenticated;
revoke all on function public.check_legacy_activity() from public;
grant execute on function public.check_legacy_activity() to authenticated;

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
        'public.check_legacy_activity();'
    );
  end if;
end;
$$;
