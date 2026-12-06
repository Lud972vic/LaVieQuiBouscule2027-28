-- =====================================================================
-- Alerte admin sur rebond/plainte/échec e-mail (D-68)
-- =====================================================================

create or replace function public.notify_admin_email_issue()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  if new.event_type in ('email.bounced', 'email.complained', 'email.failed') then
    insert into public.notifications (user_id, type, title, body, payload)
    select p.id,
           'email_delivery_issue',
           'Problème de délivrabilité e-mail',
           new.event_type || ' pour ' || coalesce(new.recipient, 'un destinataire'),
           jsonb_build_object(
             'event_id', new.id,
             'event_type', new.event_type,
             'recipient', new.recipient
           )
    from public.profiles p
    where p.is_admin;
  end if;
  return new;
end;
$$;

drop trigger if exists email_delivery_admin_alert on public.email_delivery_events;
create trigger email_delivery_admin_alert
  after insert on public.email_delivery_events
  for each row execute function public.notify_admin_email_issue();
