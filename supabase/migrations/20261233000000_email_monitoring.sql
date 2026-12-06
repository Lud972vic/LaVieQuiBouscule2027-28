-- =====================================================================
-- Surveillance Resend (D-68) et audit des consultations d'actes (D-69)
-- =====================================================================

create table if not exists public.email_delivery_events (
  id bigint generated always as identity primary key,
  provider text not null default 'resend',
  event_type text not null,
  email_id text,
  recipient text,
  subject text,
  occurred_at timestamptz,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists email_delivery_events_created_idx
  on public.email_delivery_events(created_at desc);
create index if not exists email_delivery_events_type_idx
  on public.email_delivery_events(event_type, created_at desc);

alter table public.email_delivery_events enable row level security;

create or replace function public.admin_email_events(p_limit int default 100)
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

  select jsonb_build_object(
    'summary', jsonb_build_object(
      'total', count(*),
      'delivered', count(*) filter (where event_type = 'email.delivered'),
      'bounced', count(*) filter (
        where event_type in ('email.bounced', 'email.failed')
      ),
      'complained', count(*) filter (where event_type = 'email.complained')
    ),
    'events', coalesce(jsonb_agg(jsonb_build_object(
      'id', id,
      'event_type', event_type,
      'email_id', email_id,
      'recipient', recipient,
      'subject', subject,
      'occurred_at', occurred_at,
      'created_at', created_at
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

create or replace function public.log_legacy_certificate_view(p_case_id uuid)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_is_admin boolean;
  v_case public.legacy_cases%rowtype;
begin
  select coalesce(is_admin, false) into v_is_admin
  from public.profiles where id = auth.uid();

  if not coalesce(v_is_admin, false) then
    raise exception 'Accès réservé aux administrateurs';
  end if;

  select * into v_case
  from public.legacy_cases
  where id = p_case_id;

  if not found then
    raise exception 'Dossier introuvable';
  end if;

  insert into public.audit_logs (
    actor_id, action, entity_type, entity_id, metadata
  ) values (
    auth.uid(), 'legacy_certificate.view', 'legacy_case', p_case_id,
    jsonb_build_object(
      'message_id', v_case.message_id,
      'certificate_path', v_case.death_certificate_path
    )
  );
end;
$$;

revoke all on function public.admin_email_events(int) from public;
grant execute on function public.admin_email_events(int) to authenticated;
revoke all on function public.log_legacy_certificate_view(uuid) from public;
grant execute on function public.log_legacy_certificate_view(uuid) to authenticated;
