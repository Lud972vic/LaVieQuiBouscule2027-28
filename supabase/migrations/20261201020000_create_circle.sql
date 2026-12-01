-- =====================================================================
-- Phase 2 — Création de cercle atomique
-- Le client ne peut pas insérer un cercle avec RETURNING : la policy
-- SELECT exige déjà une appartenance. La RPC insère cercle + owner
-- dans une seule transaction, puis journalise.
-- =====================================================================

create or replace function public.create_circle(p_name text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_circle_id uuid;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;
  if p_name is null or char_length(trim(p_name)) = 0
     or char_length(trim(p_name)) > 120 then
    raise exception 'Nom de cercle invalide';
  end if;

  insert into public.circles (name, created_by)
  values (trim(p_name), auth.uid())
  returning id into v_circle_id;

  insert into public.circle_members (circle_id, user_id, role)
  values (v_circle_id, auth.uid(), 'owner');

  insert into public.audit_logs (actor_id, action, entity_type, entity_id, metadata)
  values (auth.uid(), 'circle.create', 'circle', v_circle_id,
          jsonb_build_object('name', trim(p_name)));

  return v_circle_id;
end;
$$;

revoke all on function public.create_circle(text) from public;
grant execute on function public.create_circle(text) to authenticated;
