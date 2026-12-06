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

rollback;
\echo 'SMOKE TESTS OK'
