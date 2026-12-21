-- La policy `profiles_insert` autorise un utilisateur à créer sa propre
-- ligne : sans contrôle, il pouvait y mettre `is_admin = true` ou un
-- `suspended_at` nul. Le garde-fou couvre désormais INSERT et UPDATE.

create or replace function public.guard_profile_privileges()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if current_user in ('postgres', 'supabase_admin', 'service_role') then
    return new;
  end if;

  if tg_op = 'INSERT' then
    if coalesce(new.is_admin, false)
       or new.suspended_at is not null
       or new.suspended_reason is not null then
      raise exception 'Colonnes réservées aux administrateurs.'
        using errcode = '42501';
    end if;
    return new;
  end if;

  if new.is_admin is distinct from old.is_admin
     and not public.is_current_admin() then
    raise exception 'Seul un administrateur peut modifier le rôle admin.'
      using errcode = '42501';
  end if;

  if (new.suspended_at is distinct from old.suspended_at
      or new.suspended_reason is distinct from old.suspended_reason)
     and not public.is_current_admin() then
    raise exception 'Seul un administrateur peut suspendre un compte.'
      using errcode = '42501';
  end if;

  return new;
end;
$$;

drop trigger if exists profiles_privileges_guard on public.profiles;
create trigger profiles_privileges_guard
before insert or update on public.profiles
for each row execute function public.guard_profile_privileges();
