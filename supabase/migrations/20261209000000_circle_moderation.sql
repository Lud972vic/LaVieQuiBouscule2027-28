-- =====================================================================
-- Modération des cercles (D-42) + une seule réaction par message (D-43)
--
-- * quitter un cercle (tout membre non propriétaire) ;
-- * retirer un membre (owner : tout le monde sauf lui-même et le
--   propriétaire ; admin : membres et invités uniquement) ;
-- * en quittant / étant retiré, on perd l'accès au salon de discussion
--   du cercle (ligne conversation_members supprimée) ;
-- * message_reactions : clé primaire (message_id, user_id), donc un
--   seul emoji par personne et par message.
-- =====================================================================

-- ---------- Réactions : une par utilisateur et par message ----------

-- Purge des doublons éventuels (garde la réaction la plus récente).
delete from public.message_reactions a
using public.message_reactions b
where a.message_id = b.message_id
  and a.user_id = b.user_id
  and (a.created_at, a.ctid) < (b.created_at, b.ctid);

alter table public.message_reactions
  drop constraint if exists message_reactions_pkey;

alter table public.message_reactions
  add primary key (message_id, user_id);

-- ---------- RLS : empêcher les suppressions directes dangereuses ----------
-- Le propriétaire ne peut plus être supprimé par un DELETE direct, et
-- personne ne peut se retirer soi-même par DELETE : le départ passe par
-- la RPC leave_circle (qui contrôle le rôle). Les RPC sont
-- `security definer` et ne dépendent donc pas de cette policy.

drop policy if exists circle_members_delete on public.circle_members;
create policy circle_members_delete on public.circle_members
  for delete to authenticated
  using (
    user_id <> auth.uid()
    and public.circle_role(circle_id, auth.uid()) in ('owner', 'admin')
    and public.circle_role(circle_id, user_id) <> 'owner'
    and (
      public.circle_role(circle_id, auth.uid()) = 'owner'
      or public.circle_role(circle_id, user_id) in ('member', 'guest')
    )
  );

-- ---------- Quitter le salon quand on quitte le cercle ----------

create or replace function public.remove_circle_chat_membership()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  delete from public.conversation_members cm
  using public.conversations c
  where cm.conversation_id = c.id
    and c.kind = 'circle'
    and c.circle_id = old.circle_id
    and cm.user_id = old.user_id;
  return old;
end;
$$;

drop trigger if exists circle_members_remove_chat on public.circle_members;
create trigger circle_members_remove_chat
  after delete on public.circle_members
  for each row execute function public.remove_circle_chat_membership();

-- ---------- RPC : quitter un cercle ----------

create or replace function public.leave_circle(p_circle_id uuid)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_role text;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;

  select role into v_role
  from public.circle_members
  where circle_id = p_circle_id and user_id = auth.uid();

  if v_role is null then
    raise exception 'Vous n''êtes pas membre de ce cercle';
  end if;

  if v_role = 'owner' then
    raise exception
      'Le propriétaire ne peut pas quitter le cercle : supprimez-le ou transférez-le';
  end if;

  delete from public.circle_members
  where circle_id = p_circle_id and user_id = auth.uid();

  insert into public.audit_logs (actor_id, action, entity_type, entity_id, metadata)
  values (
    auth.uid(),
    'circle.leave',
    'circle',
    p_circle_id,
    jsonb_build_object('role', v_role)
  );
end;
$$;

revoke all on function public.leave_circle(uuid) from public;
grant execute on function public.leave_circle(uuid) to authenticated;

-- ---------- RPC : retirer un membre ----------

create or replace function public.remove_circle_member(
  p_circle_id uuid,
  p_user_id uuid
) returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_caller_role text;
  v_target_role text;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;

  if p_user_id = auth.uid() then
    raise exception 'Utilisez « Quitter le cercle » pour vous retirer vous-même';
  end if;

  select role into v_caller_role
  from public.circle_members
  where circle_id = p_circle_id and user_id = auth.uid();

  if v_caller_role is null or v_caller_role not in ('owner', 'admin') then
    raise exception 'Seul le propriétaire ou un administrateur peut retirer un membre';
  end if;

  select role into v_target_role
  from public.circle_members
  where circle_id = p_circle_id and user_id = p_user_id;

  if v_target_role is null then
    raise exception 'Ce membre n''appartient pas au cercle';
  end if;

  if v_target_role = 'owner' then
    raise exception 'Le propriétaire ne peut pas être retiré du cercle';
  end if;

  if v_caller_role = 'admin' and v_target_role = 'admin' then
    raise exception 'Un administrateur ne peut pas retirer un autre administrateur';
  end if;

  delete from public.circle_members
  where circle_id = p_circle_id and user_id = p_user_id;

  insert into public.audit_logs (actor_id, action, entity_type, entity_id, metadata)
  values (
    auth.uid(),
    'circle.member_remove',
    'circle',
    p_circle_id,
    jsonb_build_object('removed_user_id', p_user_id, 'removed_role', v_target_role)
  );
end;
$$;

revoke all on function public.remove_circle_member(uuid, uuid) from public;
grant execute on function public.remove_circle_member(uuid, uuid) to authenticated;
