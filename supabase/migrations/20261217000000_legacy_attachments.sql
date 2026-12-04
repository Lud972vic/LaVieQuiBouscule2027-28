-- =====================================================================
-- Pièces jointes chiffrées des messages différés (D-51)
--
-- * bucket privé `legacy-media` ;
-- * chaque fichier a sa propre enveloppe XChaCha20-Poly1305 ;
-- * le propriétaire (auteur) peut lire/écrire ses fichiers ; les
--   destinataires seront autorisés à la libération (moteur à venir).
-- =====================================================================

insert into storage.buckets (id, name, public)
values ('legacy-media', 'legacy-media', false)
on conflict (id) do nothing;

create table if not exists public.legacy_message_attachments (
  id uuid primary key default gen_random_uuid(),
  message_id uuid not null references public.legacy_messages(id) on delete cascade,
  file_name text not null,
  mime_type text not null,
  kind text not null check (kind in ('image', 'video', 'audio', 'file', 'document')),
  size_bytes bigint not null check (size_bytes > 0),
  storage_path text not null unique,
  -- Enveloppe crypto du fichier (nonce, cipher, mac, alg).
  envelope jsonb not null,
  created_at timestamptz not null default now()
);

create index if not exists legacy_attachments_message_idx
  on public.legacy_message_attachments(message_id);

alter table public.legacy_message_attachments enable row level security;

create policy legacy_attachments_select on public.legacy_message_attachments
  for select to authenticated
  using (exists (
    select 1 from public.legacy_messages m
    where m.id = legacy_message_attachments.message_id
      and m.author_id = auth.uid()
  ));

create policy legacy_attachments_insert on public.legacy_message_attachments
  for insert to authenticated
  with check (exists (
    select 1 from public.legacy_messages m
    where m.id = legacy_message_attachments.message_id
      and m.author_id = auth.uid()
  ));

create policy legacy_attachments_delete on public.legacy_message_attachments
  for delete to authenticated
  using (exists (
    select 1 from public.legacy_messages m
    where m.id = legacy_message_attachments.message_id
      and m.author_id = auth.uid()
  ));

-- Storage : le premier segment du chemin est l'uid de l'auteur.
create policy legacy_media_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'legacy-media'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy legacy_media_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'legacy-media'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy legacy_media_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'legacy-media'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
