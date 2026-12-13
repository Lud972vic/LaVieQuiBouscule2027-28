-- =====================================================================
-- Accepter ou refuser une invitation reste gratuit (D-65)
--
-- Le verrou Premium s'applique aux UPDATE sur `invitations` : il
-- bloquait l'invité qui n'a pas d'abonnement. Les RPC d'acceptation et
-- de refus activent l'échappatoire prévue par `enforce_premium_write`
-- (`app.bypass_premium`) le temps de leur transaction.
-- =====================================================================

create or replace function public.accept_invitation(p_token text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_inv public.invitations%rowtype;
  v_email text := lower(auth.jwt() ->> 'email');
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;

  perform set_config('app.bypass_premium', 'on', true);

  select * into v_inv
  from public.invitations
  where token = p_token
    and status = 'pending'
    and expires_at > now()
  for update;

  if not found then
    raise exception 'Invitation invalide ou expirée';
  end if;

  if lower(v_inv.email) <> v_email then
    raise exception 'Cette invitation ne vous est pas destinée';
  end if;

  if not exists (
    select 1 from public.circle_members
    where circle_id = v_inv.circle_id and user_id = auth.uid()
  ) then
    insert into public.circle_members (circle_id, user_id, role)
    values (v_inv.circle_id, auth.uid(), v_inv.role);
  end if;

  update public.invitations
  set status = 'accepted'
  where id = v_inv.id;

  insert into public.audit_logs (actor_id, action, entity_type, entity_id, metadata)
  values (
    auth.uid(),
    'circle.join',
    'circle',
    v_inv.circle_id,
    jsonb_build_object('via', 'invitation', 'invitation_id', v_inv.id)
  );

  return v_inv.circle_id;
end;
$$;

create or replace function public.decline_invitation(p_token text)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_inv public.invitations%rowtype;
  v_email text := lower(auth.jwt() ->> 'email');
begin
  perform set_config('app.bypass_premium', 'on', true);

  select * into v_inv
  from public.invitations
  where token = p_token
    and status = 'pending'
  for update;

  if not found then
    raise exception 'Invitation invalide';
  end if;

  if lower(v_inv.email) <> v_email then
    raise exception 'Cette invitation ne vous est pas destinée';
  end if;

  update public.invitations
  set status = 'revoked'
  where id = v_inv.id;
end;
$$;

revoke all on function public.accept_invitation(text) from public;
grant execute on function public.accept_invitation(text) to authenticated;
revoke all on function public.decline_invitation(text) from public;
grant execute on function public.decline_invitation(text) to authenticated;
