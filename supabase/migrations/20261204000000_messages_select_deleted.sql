-- Correctif suppression douce : PostgREST fait UPDATE ... RETURNING,
-- donc la nouvelle ligne (deleted_at rempli) doit aussi satisfaire la
-- policy SELECT. Sans cela, toute suppression douce était rejetée
-- par la RLS (« new row violates row-level security policy »).
-- L'auteur conserve la visibilité de ses propres messages supprimés ;
-- les autres membres ne voient toujours que les messages non supprimés.

drop policy if exists messages_select on public.messages;

create policy messages_select on public.messages
  for select to authenticated
  using (
    public.is_conversation_member(conversation_id, auth.uid())
    and (deleted_at is null or author_id = auth.uid())
  );
