-- =====================================================================
-- Test annuel du kit de continuité (D-59)
-- =====================================================================

alter table public.continuity_kits
  add column if not exists last_tested_at timestamptz,
  add column if not exists test_count int not null default 0;

create or replace function public.record_continuity_kit_test(p_kit_id uuid)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_kit public.continuity_kits%rowtype;
begin
  select * into v_kit
  from public.continuity_kits
  where id = p_kit_id
    and owner_id = auth.uid()
    and status = 'active'
  for update;

  if not found then
    raise exception 'Kit introuvable ou inactif';
  end if;

  update public.continuity_kits
  set last_tested_at = now(),
      test_count = test_count + 1
  where id = p_kit_id
  returning * into v_kit;

  return jsonb_build_object(
    'last_tested_at', v_kit.last_tested_at,
    'test_count', v_kit.test_count
  );
end;
$$;

revoke all on function public.record_continuity_kit_test(uuid) from public;
grant execute on function public.record_continuity_kit_test(uuid) to authenticated;
