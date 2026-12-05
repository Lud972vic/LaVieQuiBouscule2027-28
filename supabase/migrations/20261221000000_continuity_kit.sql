-- =====================================================================
-- Kit de continuité 2-de-2 (D-38 / D-54)
--
-- Les parts elles-mêmes ne sont jamais stockées côté plateforme : seules
-- les métadonnées de version et les contacts destinataires le sont.
-- =====================================================================

create table if not exists public.continuity_kits (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  version int not null,
  status text not null default 'active'
    check (status in ('active', 'revoked')),
  contact_a_id uuid references public.trusted_contacts(id) on delete set null,
  contact_b_id uuid references public.trusted_contacts(id) on delete set null,
  created_at timestamptz not null default now(),
  revoked_at timestamptz,
  unique (owner_id, version)
);

create unique index if not exists continuity_kits_one_active
  on public.continuity_kits(owner_id)
  where status = 'active';

alter table public.continuity_kits enable row level security;

drop policy if exists continuity_kits_select on public.continuity_kits;
create policy continuity_kits_select on public.continuity_kits
  for select to authenticated
  using (owner_id = auth.uid());

create or replace function public.create_continuity_kit(
  p_contact_a uuid,
  p_contact_b uuid
)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_owner uuid := auth.uid();
  v_a public.trusted_contacts%rowtype;
  v_b public.trusted_contacts%rowtype;
  v_version int;
  v_id uuid;
begin
  if v_owner is null then
    raise exception 'Non authentifié';
  end if;

  select * into v_a
  from public.trusted_contacts
  where id = p_contact_a
    and owner_id = v_owner
    and kit_share = 'a'
    and status = 'accepted'
    and active;

  if not found then
    raise exception 'La part A doit être un contact de confiance accepté';
  end if;

  select * into v_b
  from public.trusted_contacts
  where id = p_contact_b
    and owner_id = v_owner
    and kit_share = 'b'
    and status = 'accepted'
    and active;

  if not found then
    raise exception 'La part B doit être un contact de confiance accepté';
  end if;

  update public.continuity_kits
  set status = 'revoked', revoked_at = now()
  where owner_id = v_owner and status = 'active';

  select coalesce(max(version), 0) + 1 into v_version
  from public.continuity_kits
  where owner_id = v_owner;

  insert into public.continuity_kits (
    owner_id, version, status, contact_a_id, contact_b_id
  ) values (
    v_owner, v_version, 'active', v_a.id, v_b.id
  )
  returning id into v_id;

  return jsonb_build_object(
    'id', v_id,
    'version', v_version,
    'created_at', now(),
    'contact_a_name', v_a.display_name,
    'contact_b_name', v_b.display_name
  );
end;
$$;

revoke all on function public.create_continuity_kit(uuid, uuid) from public;
grant execute on function public.create_continuity_kit(uuid, uuid) to authenticated;
