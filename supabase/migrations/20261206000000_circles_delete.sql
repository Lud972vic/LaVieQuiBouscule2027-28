-- Suppression d'un cercle : réservée au propriétaire (role = 'owner').
-- Les tables liées cascadent déjà : circle_members, conversations
-- (puis messages/réactions), invitations. legacy_messages passe à NULL.

create policy circles_delete on public.circles
  for delete to authenticated
  using (public.circle_role(id, auth.uid()) = 'owner');
