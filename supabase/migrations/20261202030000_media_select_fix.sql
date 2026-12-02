-- Correctif : INSERT ... RETURNING sur media_assets échouait car la
-- policy SELECT ne voyait pas la ligne fraîchement insérée via la
-- fonction security definer. Le check propriétaire est désormais
-- évalué directement dans la policy.
drop policy if exists media_select on public.media_assets;
create policy media_select on public.media_assets
  for select to authenticated
  using (
    owner_id = auth.uid()
    or public.can_read_media_asset(id, auth.uid())
  );
