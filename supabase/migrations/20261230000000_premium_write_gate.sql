-- =====================================================================
-- Droits Premium sur les écritures (D-65)
--
-- Gratuit = lire, profil, accepter une invitation, quitter un cercle.
-- Premium = créer/modifier le contenu et la transmission.
-- =====================================================================

create or replace function public.is_premium(p_user uuid default auth.uid())
returns boolean
language sql security definer stable set search_path = public
as $$
  select exists (
    select 1
    from public.subscriptions s
    where s.user_id = p_user
      and s.status in ('active', 'trialing')
      and (s.current_period_end is null or s.current_period_end > now())
  );
$$;

create or replace function public.enforce_premium_write()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  -- Seeds, service role et démo locale ne sont pas des utilisateurs finaux.
  if auth.uid() is null then
    return new;
  end if;
  if auth.role() = 'service_role' then
    return new;
  end if;
  if current_setting('app.bypass_premium', true) = 'on' then
    return new;
  end if;
  if not public.is_premium(auth.uid()) then
    raise exception 'Un abonnement Premium est requis pour cette action.'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

do $$
declare
  v_table text;
begin
  foreach v_table in array array[
    'circles', 'invitations', 'messages', 'media_assets', 'documents',
    'albums', 'album_items', 'album_comments', 'album_favorites',
    'memories', 'memory_comments', 'memory_favorites', 'message_reactions',
    'legacy_messages', 'legacy_message_attachments', 'legacy_recipients'
  ]
  loop
    execute format(
      'drop trigger if exists premium_write_gate on public.%I',
      v_table
    );
    execute format(
      'create trigger premium_write_gate before insert or update on public.%I '
      'for each row execute function public.enforce_premium_write()',
      v_table
    );
  end loop;

  -- Ces deux tables n'ont besoin que de l'insertion.
  foreach v_table in array array['trusted_contacts', 'continuity_kits']
  loop
    execute format(
      'drop trigger if exists premium_write_gate on public.%I',
      v_table
    );
    execute format(
      'create trigger premium_write_gate before insert on public.%I '
      'for each row execute function public.enforce_premium_write()',
      v_table
    );
  end loop;
end;
$$;

revoke all on function public.is_premium(uuid) from public;
grant execute on function public.is_premium(uuid) to authenticated;
