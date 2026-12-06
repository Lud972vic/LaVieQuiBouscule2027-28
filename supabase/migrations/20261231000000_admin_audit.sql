-- =====================================================================
-- Journal d'audit des décisions admin (D-66)
-- =====================================================================

create or replace function public.audit_legacy_case_review()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  if old.status = 'pending' and new.status = 'grace' then
    insert into public.audit_logs (
      actor_id, action, entity_type, entity_id, metadata
    ) values (
      auth.uid(), 'legacy_death.approve', 'legacy_case', new.id,
      jsonb_build_object(
        'message_id', new.message_id,
        'reported_by', new.reported_by,
        'grace_ends_at', new.grace_ends_at
      )
    );
  elsif old.status = 'pending' and new.status = 'cancelled' then
    insert into public.audit_logs (
      actor_id, action, entity_type, entity_id, metadata
    ) values (
      auth.uid(), 'legacy_death.reject', 'legacy_case', new.id,
      jsonb_build_object(
        'message_id', new.message_id,
        'reported_by', new.reported_by,
        'resolution', new.resolution
      )
    );
  end if;
  return new;
end;
$$;

drop trigger if exists legacy_case_review_audit on public.legacy_cases;
create trigger legacy_case_review_audit
  after update on public.legacy_cases
  for each row execute function public.audit_legacy_case_review();

create or replace function public.admin_audit_logs(p_limit int default 100)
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
    'id', l.id,
    'action', l.action,
    'entity_type', l.entity_type,
    'entity_id', l.entity_id,
    'metadata', l.metadata,
    'created_at', l.created_at,
    'actor_name', p.display_name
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

revoke all on function public.admin_audit_logs(int) from public;
grant execute on function public.admin_audit_logs(int) to authenticated;
