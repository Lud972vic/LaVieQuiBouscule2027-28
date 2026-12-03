-- Ajoute circle_id à my_conversations() pour permettre à l'écran
-- « Cercles » de lier chaque cercle à sa discussion (badge non lus,
-- accès direct au salon).
-- Le type de retour change : DROP + CREATE obligatoires.

drop function if exists public.my_conversations();

create function public.my_conversations()
returns table (
  id uuid,
  kind text,
  title text,
  circle_id uuid,
  peer_id uuid,
  peer_name text,
  last_message_at timestamptz,
  last_message_body text,
  last_message_author text,
  last_message_kind text,
  unread_count bigint
)
language sql stable security definer set search_path = public as $$
  select
    c.id,
    c.kind,
    coalesce(ci.name, c.title) as title,
    c.circle_id,
    -- pour un direct : l'autre participant
    case when c.kind = 'direct' then (
      select cm2.user_id from public.conversation_members cm2
      where cm2.conversation_id = c.id and cm2.user_id <> auth.uid()
      limit 1) end as peer_id,
    case when c.kind = 'direct' then (
      select p.display_name from public.conversation_members cm2
      join public.profiles p on p.id = cm2.user_id
      where cm2.conversation_id = c.id and cm2.user_id <> auth.uid()
      limit 1) end as peer_name,
    c.last_message_at,
    lm.body as last_message_body,
    lp.display_name as last_message_author,
    lm.kind as last_message_kind,
    (select count(*) from public.messages m2
     where m2.conversation_id = c.id
       and m2.deleted_at is null
       and m2.author_id <> auth.uid()
       and (my_read.last_read_at is null
            or m2.created_at > my_read.last_read_at)) as unread_count
  from public.conversations c
  join public.conversation_members my_read
    on my_read.conversation_id = c.id and my_read.user_id = auth.uid()
  left join public.circles ci on ci.id = c.circle_id
  left join lateral (
    select m.body, m.kind, m.author_id, m.created_at
    from public.messages m
    where m.conversation_id = c.id and m.deleted_at is null
    order by m.created_at desc limit 1
  ) lm on true
  left join public.profiles lp on lp.id = lm.author_id
  order by c.last_message_at desc nulls last, c.created_at desc;
$$;

revoke all on function public.my_conversations() from public;
grant execute on function public.my_conversations() to authenticated;
