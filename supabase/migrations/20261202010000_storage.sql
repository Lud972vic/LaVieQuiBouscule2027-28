-- =====================================================================
-- Phase 3 — Bucket Storage « media » (privé) pour photos/vidéos/audios
-- Convention de chemin : {user_id}/{uuid}-{nom_fichier}
-- Le premier segment du chemin est toujours l'uid du propriétaire.
-- =====================================================================

insert into storage.buckets (id, name, public)
values ('media', 'media', false)
on conflict (id) do nothing;

-- Upload : tout utilisateur authentifié, dans son propre dossier.
create policy media_storage_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'media'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- Lecture : propriétaire du fichier (même dossier) OU média référencé
-- par une conversation accessible (via media_assets + can_read_media_asset).
create policy media_storage_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'media'
    and (
      (storage.foldername(name))[1] = auth.uid()::text
      or exists (
        select 1 from public.media_assets ma
        where ma.storage_path = name
          and public.can_read_media_asset(ma.id, auth.uid()))
    )
  );

-- Écriture / suppression : propriétaire du fichier uniquement.
create policy media_storage_update on storage.objects
  for update to authenticated
  using (
    bucket_id = 'media'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'media'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy media_storage_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'media'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
