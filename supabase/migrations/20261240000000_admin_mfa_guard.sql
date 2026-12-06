-- =====================================================================
-- MFA obligatoire pour les décisions admin (D-74)
-- =====================================================================

create or replace function public.guard_self_death_review()
returns trigger
language plpgsql security definer set search_path = public
as $$
declare
  v_owner uuid;
  v_aal text;
begin
  if old.status = 'pending' and new.status in ('grace', 'cancelled') then
    v_aal := coalesce(auth.jwt() ->> 'aal', 'aal1');
    if v_aal <> 'aal2' then
      raise exception 'Double authentification admin requise (TOTP)';
    end if;

    select m.author_id into v_owner
    from public.legacy_messages m
    where m.id = new.message_id;

    if v_owner is not null and v_owner = auth.uid() then
      raise exception 'Un administrateur ne peut pas traiter son propre dossier';
    end if;
  end if;
  return new;
end;
$$;
