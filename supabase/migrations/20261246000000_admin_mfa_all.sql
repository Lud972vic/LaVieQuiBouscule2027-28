-- MFA AAL2 obligatoire sur les dernières RPC admin (D-80).
-- Les fonctions de décision restent aussi protégées par le trigger
-- guard_self_death_review.

create or replace function public.pending_legacy_deaths()
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_result jsonb;
begin
  perform public.admin_require_aal2();

  select coalesce(jsonb_agg(jsonb_build_object(
    'case_id', c.id,
    'owner_id', m.author_id,
    'owner_name', p.display_name,
    'reporter_name', tc.display_name,
    'certificate_path', c.death_certificate_path,
    'authority', c.certificate_authority,
    'reference', c.certificate_reference,
    'issued_on', c.certificate_issued_on,
    'reported_at', c.reported_at
  ) order by c.reported_at), '[]'::jsonb)
  into v_result
  from public.legacy_cases c
  join public.legacy_messages m on m.id = c.message_id
  join public.profiles p on p.id = m.author_id
  left join public.trusted_contacts tc on tc.id = c.reported_by
  where c.case_type = 'death' and c.status = 'pending';

  return v_result;
end;
$$;

create or replace function public.log_legacy_certificate_view(p_case_id uuid)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_case public.legacy_cases%rowtype;
begin
  perform public.admin_require_aal2();

  select * into v_case from public.legacy_cases where id = p_case_id;
  if not found then
    raise exception 'Dossier introuvable';
  end if;

  insert into public.audit_logs (
    actor_id, action, entity_type, entity_id, metadata
  ) values (
    auth.uid(), 'legacy_certificate.view', 'legacy_case', p_case_id,
    jsonb_build_object(
      'message_id', v_case.message_id,
      'certificate_path', v_case.death_certificate_path
    )
  );
end;
$$;

revoke all on function public.pending_legacy_deaths() from public;
grant execute on function public.pending_legacy_deaths() to authenticated;
revoke all on function public.log_legacy_certificate_view(uuid) from public;
grant execute on function public.log_legacy_certificate_view(uuid) to authenticated;
