-- Évite de caster en uuid le premier dossier de tous les objets Storage :
-- une policy sur storage.objects s'applique à tous les buckets, et un
-- dossier non-UUID ferait échouer les requêtes média.
drop policy if exists legacy_certificates_insert on storage.objects;
create policy legacy_certificates_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'legacy-certificates'
    and exists (
      select 1
      from public.trusted_contacts tc
      where tc.owner_id::text = (storage.foldername(name))[1]
        and tc.contact_user_id = auth.uid()
        and tc.status = 'accepted'
        and tc.active
        and tc.can_signal_death
    )
  );

drop policy if exists legacy_certificates_select on storage.objects;
create policy legacy_certificates_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'legacy-certificates'
    and (
      (storage.foldername(name))[1] = auth.uid()::text
      or exists (
        select 1
        from public.trusted_contacts tc
        where tc.owner_id::text = (storage.foldername(name))[1]
          and tc.contact_user_id = auth.uid()
          and tc.status = 'accepted'
          and tc.active
      )
    )
  );
