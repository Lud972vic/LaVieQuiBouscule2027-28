-- =====================================================================
-- Contacts de confiance : désignation et acceptation (D-49)
--
-- * deux parts A/B par utilisateur ;
-- * le contact rattaché à un compte reçoit une notification et doit
--   accepter ou refuser ;
-- * les contacts externes restent en attente (nom + e-mail).
-- =====================================================================

alter table public.trusted_contacts
  add column if not exists status text not null default 'pending'
    check (status in ('pending', 'accepted', 'declined'));

alter table public.trusted_contacts
  add column if not exists accepted_at timestamptz;

create or replace function public.designate_trusted_contact(
  p_slot text,
  p_name text,
  p_email text,
  p_relationship text default null
) returns uuid
language plpgsql security definer set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_contact_id uuid;
  v_other_id uuid;
  v_id uuid;
  v_owner_name text;
begin
  if v_uid is null then
    raise exception 'Authentification requise';
  end if;
  if p_slot not in ('a', 'b') then
    raise exception 'Part de contact invalide';
  end if;
  if char_length(trim(p_name)) = 0
     or char_length(trim(p_name)) > 120
     or p_email is null
     or p_email not like '%@%' then
    raise exception 'Nom ou e-mail invalide';
  end if;

  select id into v_contact_id
  from auth.users
  where lower(email) = lower(trim(p_email))
  limit 1;

  if v_contact_id = v_uid then
    raise exception 'Vous ne pouvez pas vous désigner vous-même';
  end if;

  if v_contact_id is not null then
    select id into v_other_id
    from public.trusted_contacts
    where owner_id = v_uid
      and contact_user_id = v_contact_id
      and kit_share <> p_slot;
    if v_other_id is not null then
      raise exception 'Ce contact est déjà désigné pour l''autre part';
    end if;
  end if;

  insert into public.trusted_contacts (
    owner_id, contact_user_id, display_name, email, relationship,
    kit_share, status, active
  ) values (
    v_uid, v_contact_id, trim(p_name), lower(trim(p_email)),
    nullif(trim(p_relationship), ''), p_slot, 'pending', true
  )
  on conflict (owner_id, kit_share) do update set
    contact_user_id = excluded.contact_user_id,
    display_name = excluded.display_name,
    email = excluded.email,
    relationship = excluded.relationship,
    status = 'pending',
    active = true,
    accepted_at = null
  returning id into v_id;

  if v_contact_id is not null then
    select display_name into v_owner_name
    from public.profiles where id = v_uid;

    insert into public.notifications (user_id, type, title, body, payload)
    values (
      v_contact_id,
      'trusted_contact',
      'Contact de confiance',
      coalesce(v_owner_name, 'Un proche') ||
        ' vous a désigné comme contact de confiance.',
      jsonb_build_object(
        'trusted_contact_id', v_id,
        'owner_id', v_uid
      )
    );
  end if;

  return v_id;
end;
$$;

create or replace function public.respond_trusted_contact(
  p_id uuid,
  p_accept boolean
) returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_row public.trusted_contacts%rowtype;
  v_name text;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;

  select * into v_row
  from public.trusted_contacts
  where id = p_id
    and contact_user_id = auth.uid()
  for update;

  if not found then
    raise exception 'Désignation introuvable';
  end if;

  update public.trusted_contacts
  set status = case when p_accept then 'accepted' else 'declined' end,
      active = p_accept,
      accepted_at = case when p_accept then now() else null end
  where id = p_id;

  select display_name into v_name from public.profiles where id = auth.uid();

  insert into public.notifications (user_id, type, title, body, payload)
  values (
    v_row.owner_id,
    'trusted_contact',
    'Contact de confiance',
    coalesce(v_name, 'Votre contact') ||
      case when p_accept
        then ' a accepté d''être votre contact de confiance.'
        else ' a refusé d''être votre contact de confiance.'
      end,
    jsonb_build_object('trusted_contact_id', p_id, 'accepted', p_accept)
  );
end;
$$;

revoke all on function public.designate_trusted_contact(text, text, text, text)
  from public;
grant execute on function public.designate_trusted_contact(text, text, text, text)
  to authenticated;

revoke all on function public.respond_trusted_contact(uuid, boolean) from public;
grant execute on function public.respond_trusted_contact(uuid, boolean)
  to authenticated;
