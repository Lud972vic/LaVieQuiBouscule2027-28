-- =====================================================================
-- Un admin ne peut pas valider/refuser son propre dossier (D-70)
-- =====================================================================

create or replace function public.guard_self_death_review()
returns trigger
language plpgsql security definer set search_path = public
as $$
declare
  v_owner uuid;
begin
  if old.status = 'pending' and new.status in ('grace', 'cancelled') then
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

drop trigger if exists legacy_case_self_review_guard on public.legacy_cases;
create trigger legacy_case_self_review_guard
  before update on public.legacy_cases
  for each row execute function public.guard_self_death_review();
