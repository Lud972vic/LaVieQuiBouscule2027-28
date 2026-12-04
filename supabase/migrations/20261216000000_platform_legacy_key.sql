-- =====================================================================
-- Clé de chiffrement des messages différés gérée par la plateforme (D-50)
--
-- La clé est conservée dans Supabase Vault, chiffrée au repos, et
-- récupérable par l'utilisateur sur n'importe quel appareil. La
-- plateforme peut techniquement la déchiffrer : la protection repose
-- sur la politique d'accès (aucun écran de lecture, engagement de
-- non-accès), pas sur un chiffrement de bout en bout.
-- =====================================================================

create or replace function public.get_legacy_key()
returns text
language plpgsql
security definer
set search_path = public, vault, extensions
as $$
declare
  v_uid uuid := auth.uid();
  v_name text;
  v_key text;
begin
  if v_uid is null then
    raise exception 'Authentification requise';
  end if;

  v_name := 'legacy_key_' || v_uid::text;

  select decrypted_secret into v_key
  from vault.decrypted_secrets
  where name = v_name
  limit 1;

  if v_key is null then
    v_key := encode(gen_random_bytes(32), 'base64');
    perform vault.create_secret(
      v_key,
      v_name,
      'Clé de chiffrement des messages différés'
    );
  end if;

  return v_key;
end;
$$;

revoke all on function public.get_legacy_key() from public;
grant execute on function public.get_legacy_key() to authenticated;
