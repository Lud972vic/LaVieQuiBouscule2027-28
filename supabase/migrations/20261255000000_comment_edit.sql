-- =====================================================================
-- Modification des commentaires (CRUD complet)
--
-- L'auteur peut corriger son commentaire d'album ou de souvenir.
-- La suppression reste réservée à l'auteur (policies existantes).
-- =====================================================================

drop policy if exists album_comments_update on public.album_comments;
create policy album_comments_update on public.album_comments
  for update to authenticated
  using (author_id = auth.uid())
  with check (author_id = auth.uid());

drop policy if exists memory_comments_update on public.memory_comments;
create policy memory_comments_update on public.memory_comments
  for update to authenticated
  using (author_id = auth.uid())
  with check (author_id = auth.uid());
