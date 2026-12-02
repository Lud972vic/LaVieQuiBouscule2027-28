-- =====================================================================
-- Correctif : conversations.last_message_at n'était jamais mis à jour.
-- Le trigger d'envoi de message le renseigne désormais.
-- =====================================================================

create or replace function public.notify_new_message()
returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_author_name text;
  v_conversation_kind text;
  v_circle_name text;
begin
  select display_name into v_author_name
  from public.profiles where id = new.author_id;

  select c.kind, ci.name into v_conversation_kind, v_circle_name
  from public.conversations c
  left join public.circles ci on ci.id = c.circle_id
  where c.id = new.conversation_id;

  -- Horodatage du dernier message (tri de la liste des discussions).
  update public.conversations
  set last_message_at = new.created_at
  where id = new.conversation_id;

  insert into public.notifications (user_id, type, title, body, payload)
  select cm.user_id, 'message',
         coalesce(v_author_name, 'Un membre'),
         left(coalesce(new.body, 'A partagé un média'), 140),
         jsonb_build_object(
           'conversation_id', new.conversation_id,
           'message_id', new.id,
           'circle_name', v_circle_name)
  from public.conversation_members cm
  where cm.conversation_id = new.conversation_id
    and cm.user_id <> new.author_id;

  return new;
end;
$$;
