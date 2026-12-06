-- =====================================================================
-- Quota Premium 250 Go (D-72)
-- =====================================================================

insert into public.app_settings (key, value) values
  ('premium_storage_bytes', '268435456000')
on conflict (key) do nothing;

create or replace function public.premium_storage_used(p_user uuid default auth.uid())
returns bigint
language sql security definer stable set search_path = public
as $$
  select coalesce((
    select sum(size_bytes) from public.media_assets where owner_id = p_user
  ), 0) + coalesce((
    select sum(a.size_bytes)
    from public.legacy_message_attachments a
    join public.legacy_messages m on m.id = a.message_id
    where m.author_id = p_user
  ), 0);
$$;

create or replace function public.enforce_storage_quota()
returns trigger
language plpgsql security definer set search_path = public
as $$
declare
  v_limit bigint;
  v_used bigint;
begin
  if auth.uid() is null or auth.role() = 'service_role' then
    return new;
  end if;
  if current_setting('app.bypass_premium', true) = 'on' then
    return new;
  end if;

  select value::bigint into v_limit
  from public.app_settings where key = 'premium_storage_bytes';
  if v_limit is null then
    return new;
  end if;

  v_used := public.premium_storage_used(auth.uid());
  if v_used + coalesce(new.size_bytes, 0) > v_limit then
    raise exception 'Quota de stockage Premium de 250 Go dépassé.'
      using errcode = '54000';
  end if;
  return new;
end;
$$;

do $$
declare
  v_table text;
begin
  foreach v_table in array array['media_assets', 'legacy_message_attachments']
  loop
    execute format(
      'drop trigger if exists storage_quota_gate on public.%I', v_table
    );
    execute format(
      'create trigger storage_quota_gate before insert on public.%I '
      'for each row execute function public.enforce_storage_quota()', v_table
    );
  end loop;
end;
$$;

revoke all on function public.premium_storage_used(uuid) from public;
grant execute on function public.premium_storage_used(uuid) to authenticated;
