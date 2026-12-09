-- =====================================================================
-- Back-office administrateur complet (D-80)
--
-- Toutes les RPC admin exigent : is_admin, AAL2 (TOTP), session < 30 min
-- et rate limit. Aucune clé service_role n'est utilisée côté Flutter.
-- =====================================================================

alter table public.profiles
  add column if not exists suspended_at timestamptz,
  add column if not exists suspended_reason text;

alter table public.messages
  add column if not exists hidden_at timestamptz,
  add column if not exists hidden_by uuid references public.profiles(id);

alter table public.documents
  add column if not exists hidden_at timestamptz,
  add column if not exists hidden_by uuid references public.profiles(id),
  add column if not exists deleted_at timestamptz;

alter table public.subscriptions
  add column if not exists granted_by uuid references public.profiles(id),
  add column if not exists grant_reason text,
  add column if not exists granted_at timestamptz;

create table if not exists public.content_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  entity_type text not null check (entity_type in ('message', 'document')),
  entity_id uuid not null,
  reason text not null check (char_length(reason) between 3 and 120),
  details text check (details is null or char_length(details) <= 2000),
  status text not null default 'pending'
    check (status in ('pending', 'resolved', 'dismissed')),
  resolved_by uuid references public.profiles(id),
  resolution text check (resolution is null or char_length(resolution) <= 500),
  created_at timestamptz not null default now(),
  resolved_at timestamptz
);

create unique index if not exists content_reports_one_pending_idx
  on public.content_reports (reporter_id, entity_type, entity_id)
  where status = 'pending';

alter table public.content_reports enable row level security;

drop policy if exists content_reports_insert_own on public.content_reports;
create policy content_reports_insert_own on public.content_reports
  for insert to authenticated
  with check (reporter_id = auth.uid());

drop policy if exists content_reports_select_own on public.content_reports;
create policy content_reports_select_own on public.content_reports
  for select to authenticated
  using (reporter_id = auth.uid());

create table if not exists public.subscription_events (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  action text not null,
  status text,
  plan text,
  current_period_end timestamptz,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

alter table public.subscription_events enable row level security;

create table if not exists public.admin_action_limits (
  actor_id uuid not null,
  action text not null,
  window_start timestamptz not null,
  hits int not null default 0,
  primary key (actor_id, action, window_start)
);

alter table public.admin_action_limits enable row level security;

create table if not exists public.backup_runs (
  id bigint generated always as identity primary key,
  status text not null check (status in ('success', 'failed')),
  archive_path text,
  size_bytes bigint,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  error text
);

alter table public.backup_runs enable row level security;

-- ---------- Garde-fous ----------

create or replace function public.is_current_admin()
returns boolean
language sql stable security definer set search_path = public
as $$
  select coalesce((
    select p.is_admin from public.profiles p where p.id = auth.uid()
  ), false);
$$;

create or replace function public.admin_rate_limit(
  p_action text,
  p_max int default 120
)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_window timestamptz := date_trunc('minute', now());
  v_hits int;
begin
  if coalesce(auth.jwt() ->> 'role', '') = 'service_role' then
    return;
  end if;
  if v_uid is null then
    raise exception 'Authentification requise' using errcode = '42501';
  end if;

  insert into public.admin_action_limits (actor_id, action, window_start, hits)
  values (v_uid, p_action, v_window, 1)
  on conflict (actor_id, action, window_start)
  do update set hits = public.admin_action_limits.hits + 1
  returning hits into v_hits;

  if v_hits > greatest(1, p_max) then
    raise exception 'Trop d’actions administrateur. Réessayez dans une minute.'
      using errcode = '42900';
  end if;
end;
$$;

create or replace function public.admin_require_aal2()
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_iat bigint;
begin
  if coalesce(auth.jwt() ->> 'role', '') = 'service_role' then
    return;
  end if;
  if not public.is_current_admin() then
    raise exception 'Accès réservé aux administrateurs' using errcode = '42501';
  end if;
  if coalesce(auth.jwt() ->> 'aal', 'aal1') <> 'aal2' then
    raise exception 'Double authentification admin requise (TOTP)'
      using errcode = '42501';
  end if;

  v_iat := nullif(auth.jwt() ->> 'iat', '')::bigint;
  if v_iat is null or extract(epoch from now()) - v_iat > 1800 then
    raise exception 'Session admin expirée. Reconnectez-vous avec TOTP.'
      using errcode = '42501';
  end if;

  perform public.admin_rate_limit('admin', 120);
end;
$$;

create or replace function public.admin_log(
  p_action text,
  p_entity_type text,
  p_entity_id uuid,
  p_metadata jsonb default '{}'::jsonb
)
returns void
language plpgsql security definer set search_path = public
as $$
begin
  insert into public.audit_logs (actor_id, action, entity_type, entity_id, metadata)
  values (auth.uid(), p_action, p_entity_type, p_entity_id, coalesce(p_metadata, '{}'));
end;
$$;

-- Bloque les écritures d'un compte suspendu même avec un JWT déjà émis.
create or replace function public.reject_suspended_write()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  if auth.uid() is not null and exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.suspended_at is not null
  ) then
    raise exception 'Compte suspendu. Contactez un administrateur.'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

drop trigger if exists messages_reject_suspended on public.messages;
create trigger messages_reject_suspended
  before insert or update on public.messages
  for each row execute function public.reject_suspended_write();

drop trigger if exists documents_reject_suspended on public.documents;
create trigger documents_reject_suspended
  before insert or update on public.documents
  for each row execute function public.reject_suspended_write();

-- Le contenu masqué/supprimé par modération disparaît des lectures normales.
drop policy if exists messages_select on public.messages;
create policy messages_select on public.messages
  for select to authenticated
  using (
    deleted_at is null
    and hidden_at is null
    and public.is_conversation_member(conversation_id, auth.uid())
  );

drop policy if exists documents_select on public.documents;
create policy documents_select on public.documents
  for select to authenticated
  using (
    deleted_at is null
    and hidden_at is null
    and public.is_circle_member(circle_id, auth.uid())
  );

-- ---------- Utilisateurs ----------

create or replace function public.admin_search_users(
  p_query text default '',
  p_limit int default 50
)
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_result jsonb;
begin
  perform public.admin_require_aal2();

  select coalesce(jsonb_agg(row_to_json(x) order by x.created_at desc), '[]'::jsonb)
  into v_result
  from (
    select
      p.id,
      u.email,
      p.display_name,
      p.is_admin,
      p.suspended_at,
      p.suspended_reason,
      p.created_at,
      coalesce(s.status, 'none') as subscription_status,
      coalesce(s.plan, 'free') as subscription_plan,
      s.current_period_end,
      (
        select count(*) from auth.mfa_factors f
        where f.user_id = p.id and f.status = 'verified'
      ) as mfa_factors
    from public.profiles p
    join auth.users u on u.id = p.id
    left join public.subscriptions s on s.user_id = p.id
    where coalesce(trim(p_query), '') = ''
       or u.email ilike '%' || trim(p_query) || '%'
       or p.display_name ilike '%' || trim(p_query) || '%'
    order by p.created_at desc
    limit greatest(1, least(p_limit, 200))
  ) x;

  return v_result;
end;
$$;

create or replace function public.admin_set_user_suspension(
  p_user_id uuid,
  p_suspended boolean,
  p_reason text default null
)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_target public.profiles%rowtype;
begin
  perform public.admin_require_aal2();
  if p_user_id = auth.uid() then
    raise exception 'Un administrateur ne peut pas se suspendre lui-même.';
  end if;

  select * into v_target from public.profiles where id = p_user_id;
  if not found then raise exception 'Utilisateur introuvable.'; end if;
  if v_target.is_admin and p_suspended then
    raise exception 'Retirez d’abord le rôle admin avant de suspendre ce compte.';
  end if;

  update public.profiles
  set suspended_at = case when p_suspended then now() else null end,
      suspended_reason = case when p_suspended then nullif(trim(p_reason), '') else null end
  where id = p_user_id;

  update auth.users
  set banned_until = case when p_suspended then now() + interval '100 years' else null end
  where id = p_user_id;

  perform public.admin_log(
    case when p_suspended then 'user.suspend' else 'user.reactivate' end,
    'profile', p_user_id,
    jsonb_build_object('reason', nullif(trim(p_reason), ''))
  );

  return jsonb_build_object('ok', true, 'suspended', p_suspended);
end;
$$;

create or replace function public.admin_reset_user_mfa(p_user_id uuid)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_count int;
begin
  perform public.admin_require_aal2();
  if p_user_id = auth.uid() then
    raise exception 'Utilisez un autre administrateur pour réinitialiser votre MFA.';
  end if;

  delete from auth.mfa_factors where user_id = p_user_id;
  get diagnostics v_count = row_count;

  perform public.admin_log(
    'user.mfa_reset', 'profile', p_user_id,
    jsonb_build_object('factors_removed', v_count)
  );
  return jsonb_build_object('ok', true, 'factors_removed', v_count);
end;
$$;

create or replace function public.admin_set_user_admin(
  p_user_id uuid,
  p_is_admin boolean
)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_admin_count int;
begin
  perform public.admin_require_aal2();
  if p_user_id = auth.uid() and not p_is_admin then
    raise exception 'Un administrateur ne peut pas retirer son propre rôle.';
  end if;
  if not p_is_admin then
    select count(*) into v_admin_count from public.profiles where is_admin;
    if v_admin_count <= 1 then
      raise exception 'Impossible de retirer le dernier administrateur.';
    end if;
  end if;

  update public.profiles set is_admin = p_is_admin where id = p_user_id;
  if not found then raise exception 'Utilisateur introuvable.'; end if;

  perform public.admin_log(
    case when p_is_admin then 'user.promote_admin' else 'user.demote_admin' end,
    'profile', p_user_id, '{}'::jsonb
  );
  return jsonb_build_object('ok', true, 'is_admin', p_is_admin);
end;
$$;

-- ---------- Abonnements ----------

create or replace function public.log_subscription_change()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  insert into public.subscription_events (
    user_id, action, status, plan, current_period_end, metadata
  ) values (
    new.user_id,
    lower(tg_op),
    new.status,
    new.plan,
    new.current_period_end,
    jsonb_build_object(
      'stripe_subscription_id', new.stripe_subscription_id,
      'granted_by', new.granted_by,
      'grant_reason', new.grant_reason
    )
  );
  return new;
end;
$$;

drop trigger if exists subscriptions_log_event on public.subscriptions;
create trigger subscriptions_log_event
  after insert or update on public.subscriptions
  for each row execute function public.log_subscription_change();

create or replace function public.admin_list_subscriptions(
  p_query text default '',
  p_limit int default 100
)
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_result jsonb;
begin
  perform public.admin_require_aal2();

  select coalesce(jsonb_agg(row_to_json(x) order by x.created_at desc), '[]'::jsonb)
  into v_result
  from (
    select
      s.user_id, u.email, p.display_name, s.plan, s.status,
      s.current_period_end, s.commitment_end, s.cancel_at_period_end,
      s.granted_by, s.grant_reason, s.granted_at, s.created_at
    from public.subscriptions s
    join public.profiles p on p.id = s.user_id
    join auth.users u on u.id = s.user_id
    where coalesce(trim(p_query), '') = ''
       or u.email ilike '%' || trim(p_query) || '%'
       or p.display_name ilike '%' || trim(p_query) || '%'
    order by s.created_at desc
    limit greatest(1, least(p_limit, 200))
  ) x;

  return v_result;
end;
$$;

create or replace function public.admin_grant_premium(
  p_user_id uuid,
  p_days int,
  p_reason text,
  p_trial boolean default false
)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_days int := greatest(1, least(coalesce(p_days, 30), 3650));
  v_status text := case when p_trial then 'trialing' else 'active' end;
  v_end timestamptz := now() + make_interval(days => v_days);
begin
  perform public.admin_require_aal2();
  if not exists (select 1 from public.profiles where id = p_user_id) then
    raise exception 'Utilisateur introuvable.';
  end if;

  insert into public.subscriptions (
    user_id, plan, status, current_period_start, current_period_end,
    granted_by, grant_reason, granted_at
  ) values (
    p_user_id, 'premium', v_status, now(), v_end,
    auth.uid(), nullif(trim(p_reason), ''), now()
  )
  on conflict (user_id) do update set
    plan = 'premium',
    status = v_status,
    current_period_start = now(),
    current_period_end = v_end,
    commitment_end = null,
    cancel_at_period_end = false,
    granted_by = auth.uid(),
    grant_reason = nullif(trim(p_reason), ''),
    granted_at = now(),
    updated_at = now();

  perform public.admin_log(
    case when p_trial then 'subscription.trial' else 'subscription.grant' end,
    'subscription', p_user_id,
    jsonb_build_object('days', v_days, 'reason', nullif(trim(p_reason), ''))
  );
  return jsonb_build_object('ok', true, 'status', v_status, 'ends_at', v_end);
end;
$$;

create or replace function public.admin_subscription_history(p_user_id uuid)
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_result jsonb;
begin
  perform public.admin_require_aal2();
  select coalesce(jsonb_agg(to_jsonb(e) order by e.created_at desc), '[]'::jsonb)
  into v_result
  from (
    select * from public.subscription_events
    where user_id = p_user_id
    order by created_at desc limit 100
  ) e;
  return v_result;
end;
$$;

-- ---------- Modération ----------

create or replace function public.report_content(
  p_entity_type text,
  p_entity_id uuid,
  p_reason text,
  p_details text default null
)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_id uuid;
  v_allowed boolean := false;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise' using errcode = '42501';
  end if;
  perform public.admin_rate_limit('report', 20);

  if p_entity_type = 'message' then
    select public.is_conversation_member(m.conversation_id, auth.uid())
    into v_allowed
    from public.messages m where m.id = p_entity_id and m.deleted_at is null;
  elsif p_entity_type = 'document' then
    select public.is_circle_member(d.circle_id, auth.uid())
    into v_allowed
    from public.documents d where d.id = p_entity_id and d.deleted_at is null;
  else
    raise exception 'Type de contenu invalide.';
  end if;

  if not coalesce(v_allowed, false) then
    raise exception 'Contenu introuvable ou accès refusé.' using errcode = '42501';
  end if;

  insert into public.content_reports (
    reporter_id, entity_type, entity_id, reason, details
  ) values (
    auth.uid(), p_entity_type, p_entity_id, trim(p_reason), nullif(trim(p_details), '')
  ) returning id into v_id;

  return jsonb_build_object('ok', true, 'report_id', v_id);
end;
$$;

create or replace function public.admin_reports(p_status text default 'pending')
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_result jsonb;
begin
  perform public.admin_require_aal2();
  select coalesce(jsonb_agg(row_to_json(x) order by x.created_at desc), '[]'::jsonb)
  into v_result
  from (
    select r.id, r.entity_type, r.entity_id, r.reason, r.details, r.status,
      r.created_at, r.resolved_at, r.resolution,
      p.display_name as reporter_name,
      case when r.entity_type = 'message' then m.body else d.title end as preview
    from public.content_reports r
    join public.profiles p on p.id = r.reporter_id
    left join public.messages m on r.entity_type = 'message' and m.id = r.entity_id
    left join public.documents d on r.entity_type = 'document' and d.id = r.entity_id
    where p_status is null or r.status = p_status
    order by r.created_at desc
    limit 200
  ) x;
  return v_result;
end;
$$;

create or replace function public.admin_moderate_content(
  p_report_id uuid,
  p_action text,
  p_resolution text default null
)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_report public.content_reports%rowtype;
begin
  perform public.admin_require_aal2();
  if p_action not in ('hide', 'delete', 'dismiss') then
    raise exception 'Action de modération invalide.';
  end if;

  select * into v_report from public.content_reports where id = p_report_id;
  if not found then raise exception 'Signalement introuvable.'; end if;

  if p_action in ('hide', 'delete') then
    if v_report.entity_type = 'message' then
      update public.messages
      set hidden_at = now(), hidden_by = auth.uid(),
          deleted_at = case when p_action = 'delete' then now() else deleted_at end
      where id = v_report.entity_id;
    elsif v_report.entity_type = 'document' then
      update public.documents
      set hidden_at = now(), hidden_by = auth.uid(),
          deleted_at = case when p_action = 'delete' then now() else deleted_at end
      where id = v_report.entity_id;
    end if;
  end if;

  update public.content_reports
  set status = case when p_action = 'dismiss' then 'dismissed' else 'resolved' end,
      resolved_by = auth.uid(),
      resolved_at = now(),
      resolution = nullif(trim(p_resolution), '')
  where id = p_report_id;

  perform public.admin_log(
    'moderation.' || p_action, v_report.entity_type, v_report.entity_id,
    jsonb_build_object('report_id', p_report_id, 'resolution', p_resolution)
  );
  return jsonb_build_object('ok', true);
end;
$$;

-- ---------- Audit, alertes, tableau de bord ----------

create or replace function public.admin_audit_logs(p_limit int default 100)
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_result jsonb;
begin
  perform public.admin_require_aal2();

  select coalesce(jsonb_agg(jsonb_build_object(
    'id', l.id, 'action', l.action, 'entity_type', l.entity_type,
    'entity_id', l.entity_id, 'metadata', l.metadata,
    'created_at', l.created_at, 'actor_name', p.display_name
  ) order by l.created_at desc), '[]'::jsonb)
  into v_result
  from (
    select * from public.audit_logs
    order by created_at desc
    limit greatest(1, least(p_limit, 500))
  ) l
  left join public.profiles p on p.id = l.actor_id;

  return v_result;
end;
$$;

create or replace function public.admin_audit_export(p_limit int default 1000)
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_result jsonb;
begin
  perform public.admin_require_aal2();
  select coalesce(jsonb_agg(row_to_json(x) order by x.created_at desc), '[]'::jsonb)
  into v_result
  from (
    select l.id, l.action, l.entity_type, l.entity_id, l.metadata,
      l.created_at, p.display_name as actor_name
    from public.audit_logs l
    left join public.profiles p on p.id = l.actor_id
    order by l.created_at desc
    limit greatest(1, least(p_limit, 5000))
  ) x;
  return jsonb_build_object(
    'exported_at', now(),
    'count', jsonb_array_length(v_result),
    'logs', v_result
  );
end;
$$;

create or replace function public.admin_email_events(p_limit int default 100)
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_result jsonb;
begin
  perform public.admin_require_aal2();
  select jsonb_build_object(
    'summary', jsonb_build_object(
      'total', count(*),
      'delivered', count(*) filter (where event_type = 'email.delivered'),
      'bounced', count(*) filter (where event_type in ('email.bounced', 'email.failed')),
      'complained', count(*) filter (where event_type = 'email.complained')
    ),
    'events', coalesce(jsonb_agg(jsonb_build_object(
      'id', id, 'event_type', event_type, 'email_id', email_id,
      'recipient', recipient, 'subject', subject,
      'occurred_at', occurred_at, 'created_at', created_at
    ) order by created_at desc), '[]'::jsonb)
  )
  into v_result
  from (
    select * from public.email_delivery_events
    order by created_at desc
    limit greatest(1, least(p_limit, 500))
  ) e;
  return v_result;
end;
$$;

create or replace function public.admin_alerts()
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_pending int;
  v_email int;
  v_reports int;
  v_suspended int;
  v_last_backup timestamptz;
begin
  perform public.admin_require_aal2();

  select count(*) into v_pending from public.legacy_cases
  where case_type = 'death' and status = 'pending';
  select count(*) into v_email from public.email_delivery_events
  where event_type in ('email.bounced', 'email.complained', 'email.failed');
  select count(*) into v_reports from public.content_reports
  where status = 'pending';
  select count(*) into v_suspended from public.profiles
  where suspended_at is not null;
  select max(finished_at) into v_last_backup from public.backup_runs
  where status = 'success';

  return jsonb_build_object(
    'pending_deaths', v_pending,
    'email_issues', v_email,
    'open_reports', v_reports,
    'suspended_users', v_suspended,
    'last_backup_at', v_last_backup,
    'backup_stale', v_last_backup is null or v_last_backup < now() - interval '2 days'
  );
end;
$$;

create or replace function public.admin_dashboard_stats()
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_stats jsonb;
begin
  perform public.admin_require_aal2();

  select jsonb_build_object(
    'profiles', (select count(*) from public.profiles),
    'circles', (select count(*) from public.circles),
    'messages', (select count(*) from public.messages where deleted_at is null),
    'pending_deaths', (
      select count(*) from public.legacy_cases
      where case_type = 'death' and status = 'pending'
    ),
    'email_issues', (
      select count(*) from public.email_delivery_events
      where event_type in ('email.bounced', 'email.complained', 'email.failed')
    ),
    'audit_events', (select count(*) from public.audit_logs),
    'premium_active', (
      select count(*) from public.subscriptions
      where status in ('active', 'trialing')
    ),
    'open_reports', (
      select count(*) from public.content_reports where status = 'pending'
    ),
    'suspended_users', (
      select count(*) from public.profiles where suspended_at is not null
    ),
    'last_backup_at', (
      select max(finished_at) from public.backup_runs where status = 'success'
    )
  ) into v_stats;

  return v_stats;
end;
$$;

create or replace function public.admin_record_backup(
  p_status text,
  p_archive_path text default null,
  p_size_bytes bigint default null,
  p_error text default null
)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_id bigint;
begin
  if coalesce(auth.jwt() ->> 'role', '') <> 'service_role' then
    perform public.admin_require_aal2();
  end if;
  insert into public.backup_runs (
    status, archive_path, size_bytes, finished_at, error
  ) values (
    p_status, p_archive_path, p_size_bytes, now(), p_error
  ) returning id into v_id;
  return jsonb_build_object('ok', true, 'id', v_id);
end;
$$;

-- ---------- Droits ----------

revoke all on function public.is_current_admin() from public;
grant execute on function public.is_current_admin() to authenticated;
revoke all on function public.admin_require_aal2() from public;
grant execute on function public.admin_require_aal2() to authenticated;
revoke all on function public.admin_search_users(text, int) from public;
grant execute on function public.admin_search_users(text, int) to authenticated;
revoke all on function public.admin_set_user_suspension(uuid, boolean, text) from public;
grant execute on function public.admin_set_user_suspension(uuid, boolean, text) to authenticated;
revoke all on function public.admin_reset_user_mfa(uuid) from public;
grant execute on function public.admin_reset_user_mfa(uuid) to authenticated;
revoke all on function public.admin_set_user_admin(uuid, boolean) from public;
grant execute on function public.admin_set_user_admin(uuid, boolean) to authenticated;
revoke all on function public.admin_list_subscriptions(text, int) from public;
grant execute on function public.admin_list_subscriptions(text, int) to authenticated;
revoke all on function public.admin_grant_premium(uuid, int, text, boolean) from public;
grant execute on function public.admin_grant_premium(uuid, int, text, boolean) to authenticated;
revoke all on function public.admin_subscription_history(uuid) from public;
grant execute on function public.admin_subscription_history(uuid) to authenticated;
revoke all on function public.report_content(text, uuid, text, text) from public;
grant execute on function public.report_content(text, uuid, text, text) to authenticated;
revoke all on function public.admin_reports(text) from public;
grant execute on function public.admin_reports(text) to authenticated;
revoke all on function public.admin_moderate_content(uuid, text, text) from public;
grant execute on function public.admin_moderate_content(uuid, text, text) to authenticated;
revoke all on function public.admin_audit_export(int) from public;
grant execute on function public.admin_audit_export(int) to authenticated;
revoke all on function public.admin_alerts() from public;
grant execute on function public.admin_alerts() to authenticated;
revoke all on function public.admin_record_backup(text, text, bigint, text) from public;
grant execute on function public.admin_record_backup(text, text, bigint, text) to service_role;
