-- Le garde-fou `profiles_privileges_guard` doit voir l'utilisateur appelant.
-- En SECURITY DEFINER, `current_user` vaut le propriétaire (postgres) et le
-- contrôle était contourné : on repasse la fonction en mode invoker.

create or replace function public.guard_profile_privileges()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  -- Les fonctions d'administration (security definer) et le seed local
  -- s'exécutent en postgres : leurs propres contrôles (AAL2, local) ont
  -- déjà eu lieu.
  if current_user in ('postgres', 'supabase_admin', 'service_role') then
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
