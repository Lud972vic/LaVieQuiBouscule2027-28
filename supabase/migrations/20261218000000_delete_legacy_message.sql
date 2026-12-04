-- Suppression définitive d'un message différé par son auteur (D-51).
-- Les pièces jointes sont supprimées en cascade ; les fichiers Storage
-- sont retirés côté application avant l'appel.

create or replace function public.delete_legacy_message(p_id uuid)
returns void
language plpgsql security definer set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;

  delete from public.legacy_messages
  where id = p_id and author_id = auth.uid();

  if not found then
    raise exception 'Message introuvable';
  end if;
end;
$$;

revoke all on function public.delete_legacy_message(uuid) from public;
grant execute on function public.delete_legacy_message(uuid) to authenticated;
