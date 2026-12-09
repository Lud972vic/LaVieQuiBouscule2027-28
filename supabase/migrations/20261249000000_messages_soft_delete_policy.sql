-- Correction : la suppression douce doit rester possible pour l'auteur.
-- La policy SELECT doit accepter la nouvelle ligne (deleted_at rempli)
-- lorsque author_id = auth.uid(), sinon PostgreSQL refuse l'UPDATE.
-- Le contenu masqué par modération reste invisible, même pour l'auteur.

drop policy if exists messages_select on public.messages;
create policy messages_select on public.messages
  for select to authenticated
  using (
    (deleted_at is null or author_id = auth.uid())
    and hidden_at is null
    and public.is_conversation_member(conversation_id, auth.uid())
  );
