-- Smoke tests locaux (transaction annulée à la fin).
-- Exécution : scripts/run-demo-tests.ps1
\set ON_ERROR_STOP on

begin;

do $$
declare
  v_msg uuid;
  v_case uuid;
  v_status text;
begin
  if public.is_premium('a0756936-c1de-46fa-819e-123a86a64164') is not true then
    raise exception 'Bob devrait être Premium';
  end if;
  if public.is_premium('6c124e65-dae0-492b-94d8-f8b4c4e5d8ee') then
    raise exception 'Alice devrait être gratuite';
  end if;

  -- Écriture gratuite bloquée.
  perform set_config(
    'request.jwt.claims',
    '{"sub":"6c124e65-dae0-492b-94d8-f8b4c4e5d8ee","role":"authenticated"}',
    true
  );
  begin
    insert into public.circles (name, created_by)
    values ('AUTO TEST FREE', '6c124e65-dae0-492b-94d8-f8b4c4e5d8ee');
    raise exception 'Le gate Premium aurait dû bloquer';
  exception when sqlstate '42501' then
    null;
  end;

  -- Quota 250 Go bloqué.
  perform set_config(
    'request.jwt.claims',
    '{"sub":"a0756936-c1de-46fa-819e-123a86a64164","role":"authenticated"}',
    true
  );
  begin
    insert into public.media_assets (
      owner_id, storage_path, kind, mime_type, size_bytes, file_name
    ) values (
      'a0756936-c1de-46fa-819e-123a86a64164',
      'auto/quota.bin', 'file', 'application/octet-stream',
      268435456001, 'quota.bin'
    );
    raise exception 'Le quota aurait dû bloquer';
  exception when sqlstate '54000' then
    null;
  end;

  -- Libération à date fixe.
  insert into public.legacy_messages (
    author_id, title, content_envelope, delivery_mode, delivery_date, status, sealed_at
  ) values (
    '6c124e65-dae0-492b-94d8-f8b4c4e5d8ee', 'AUTO TEST RELEASE',
    '{}'::jsonb, 'scheduled', current_date - 1, 'sealed', now()
  ) returning id into v_msg;

  perform public.release_due_legacy_messages();

  select status into v_status from public.legacy_messages where id = v_msg;
  if v_status <> 'released' then
    raise exception 'La libération à date fixe a échoué (statut %)', v_status;
  end if;

  -- Auto-review admin refusée.
  insert into public.legacy_messages (
    author_id, title, content_envelope, delivery_mode, delivery_date, status, sealed_at
  ) values (
    '6c124e65-dae0-492b-94d8-f8b4c4e5d8ee', 'AUTO TEST SELF REVIEW',
    '{}'::jsonb, 'on_death', current_date + 1, 'sealed', now()
  ) returning id into v_msg;

  insert into public.legacy_cases (
    message_id, case_type, status, death_certificate_path
  ) values (
    v_msg, 'death', 'pending', '6c124e65-dae0-492b-94d8-f8b4c4e5d8ee/auto.pdf'
  ) returning id into v_case;

  perform set_config(
    'request.jwt.claims',
    '{"sub":"6c124e65-dae0-492b-94d8-f8b4c4e5d8ee","role":"authenticated","aal":"aal2"}',
    true
  );
  begin
    update public.legacy_cases
    set status = 'grace', grace_ends_at = now() + interval '14 days'
    where id = v_case;
    raise exception 'L''auto-review aurait dû être bloquée';
  exception when others then
    if sqlerrm not like '%propre dossier%' then
      raise;
    end if;
  end;
end $$;


-- Back-office admin : RPC, suspension, abonnements, modération, audit.
do $$
declare
  v_camille uuid := 'd0000000-0000-4000-8000-000000000002';
  v_nina uuid := 'd0000000-0000-4000-8000-000000000010';
  v_msg uuid;
  v_report uuid;
  v_stats jsonb;
  v_result jsonb;
begin
  perform set_config(
    'request.jwt.claims',
    '{"role":"service_role","sub":"a0000000-0000-4000-8000-000000000001"}',
    true
  );

  v_stats := public.admin_dashboard_stats();
  if (v_stats ->> 'profiles')::int < 1 then
    raise exception 'Stats admin invalides';
  end if;

  v_result := public.admin_search_users('demo.camille', 10);
  if jsonb_array_length(v_result) <> 1 then
    raise exception 'Recherche admin attendue sur Camille';
  end if;

  perform public.admin_set_user_suspension(v_camille, true, 'smoke test');
  if not exists (
    select 1 from public.profiles
    where id = v_camille and suspended_at is not null
  ) then
    raise exception 'Suspension non enregistrée';
  end if;
  perform public.admin_set_user_suspension(v_camille, false, null);

  perform public.admin_reset_user_mfa(v_camille);
  perform public.admin_set_user_admin(v_camille, true);
  perform public.admin_set_user_admin(v_camille, false);

  v_result := public.admin_grant_premium(v_nina, 7, 'smoke test', true);
  if v_result ->> 'status' <> 'trialing' then
    raise exception 'Essai admin non accordé';
  end if;
  if jsonb_array_length(public.admin_subscription_history(v_nina)) < 1 then
    raise exception 'Historique abonnement vide';
  end if;

  select m.id into v_msg
  from public.messages m
  join public.conversation_members cm on cm.conversation_id = m.conversation_id
  where cm.user_id = v_nina and m.deleted_at is null
  limit 1;

  perform set_config(
    'request.jwt.claims',
    '{"sub":"d0000000-0000-4000-8000-000000000010","role":"authenticated"}',
    true
  );
  v_result := public.report_content('message', v_msg, 'smoke test', 'signalement');
  v_report := (v_result ->> 'report_id')::uuid;

  perform set_config(
    'request.jwt.claims',
    '{"role":"service_role","sub":"a0000000-0000-4000-8000-000000000001"}',
    true
  );
  v_result := public.admin_reports('pending');
  if jsonb_array_length(v_result) < 1 then
    raise exception 'Signalement admin absent';
  end if;
  perform public.admin_moderate_content(v_report, 'dismiss', 'smoke test');

  v_result := public.admin_alerts();
  if not (v_result ? 'backup_stale') then
    raise exception 'Alertes admin incomplètes';
  end if;

  v_result := public.admin_audit_export(50);
  if (v_result ->> 'count')::int < 1 then
    raise exception 'Export audit vide';
  end if;
end;
$$;

-- Sécurité admin : AAL2, session courte et rate limit.
do $$
declare
  v_blocked boolean := false;
  v_i int;
begin
  perform set_config('request.jwt.claims', jsonb_build_object(
    'sub','a0000000-0000-4000-8000-000000000001',
    'role','authenticated','aal','aal2',
    'iat', extract(epoch from now())::bigint
  )::text, true);
  for v_i in 1..121 loop
    begin
      perform public.admin_alerts();
    exception when sqlstate '42900' then
      v_blocked := true;
    end;
  end loop;
  if not v_blocked then raise exception 'Rate limit admin non déclenché'; end if;

  perform set_config('request.jwt.claims', jsonb_build_object(
    'sub','a0000000-0000-4000-8000-000000000001',
    'role','authenticated','aal','aal2',
    'iat', extract(epoch from now())::bigint - 1900
  )::text, true);
  begin
    perform public.admin_alerts();
    raise exception 'Session admin expirée non bloquée';
  exception when sqlstate '42501' then null;
  end;
end;
$$;

rollback;
\echo 'SMOKE TESTS OK'
