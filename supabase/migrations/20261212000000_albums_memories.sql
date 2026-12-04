-- =====================================================================
-- Phase 4 — Souvenirs de cercle : albums, « Notre histoire », stockage
--
-- * albums + album_items : photos/vidéos avec légende, rattachés au cercle ;
-- * memories : souvenirs datés (titre, récit, média facultatif) ;
-- * can_read_media_asset étendu pour que les médias d'album/souvenir
--   restent lisibles par les membres du cercle (URL signées) ;
-- * RPC circle_storage_usage pour afficher l'espace utilisé.
-- =====================================================================

create table if not exists public.albums (
  id uuid primary key default gen_random_uuid(),
  circle_id uuid not null references public.circles(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 120),
  description text check (description is null or char_length(description) <= 2000),
  cover_media_id uuid references public.media_assets(id) on delete set null,
  created_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists albums_circle_idx
  on public.albums(circle_id, created_at desc);

create table if not exists public.album_items (
  album_id uuid not null references public.albums(id) on delete cascade,
  media_asset_id uuid not null references public.media_assets(id) on delete cascade,
  caption text check (caption is null or char_length(caption) <= 500),
  added_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  primary key (album_id, media_asset_id)
);

create table if not exists public.memories (
  id uuid primary key default gen_random_uuid(),
  circle_id uuid not null references public.circles(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 160),
  story text check (story is null or char_length(story) <= 8000),
  memory_date date,
  media_asset_id uuid references public.media_assets(id) on delete set null,
  created_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists memories_circle_date_idx
  on public.memories(circle_id, memory_date desc nulls last, created_at desc);

alter table public.albums enable row level security;
alter table public.album_items enable row level security;
alter table public.memories enable row level security;

-- Albums : lecture et écriture par les membres du cercle.
create policy albums_select on public.albums
  for select to authenticated
  using (public.is_circle_member(circle_id, auth.uid()));

create policy albums_insert on public.albums
  for insert to authenticated
  with check (
    created_by = auth.uid()
    and public.is_circle_member(circle_id, auth.uid())
  );

create policy albums_update on public.albums
  for update to authenticated
  using (public.is_circle_member(circle_id, auth.uid()))
  with check (public.is_circle_member(circle_id, auth.uid()));

create policy albums_delete on public.albums
  for delete to authenticated
  using (public.is_circle_member(circle_id, auth.uid()));

-- Éléments d'album : membres du cercle de l'album.
create policy album_items_select on public.album_items
  for select to authenticated
  using (exists (
    select 1 from public.albums a
    where a.id = album_items.album_id
      and public.is_circle_member(a.circle_id, auth.uid())
  ));

create policy album_items_insert on public.album_items
  for insert to authenticated
  with check (
    added_by = auth.uid()
    and exists (
      select 1 from public.albums a
      where a.id = album_items.album_id
        and public.is_circle_member(a.circle_id, auth.uid())
    )
  );

create policy album_items_delete on public.album_items
  for delete to authenticated
  using (exists (
    select 1 from public.albums a
    where a.id = album_items.album_id
      and public.is_circle_member(a.circle_id, auth.uid())
  ));

-- Souvenirs : lecture et écriture par les membres du cercle.
create policy memories_select on public.memories
  for select to authenticated
  using (public.is_circle_member(circle_id, auth.uid()));

create policy memories_insert on public.memories
  for insert to authenticated
  with check (
    created_by = auth.uid()
    and public.is_circle_member(circle_id, auth.uid())
  );

create policy memories_update on public.memories
  for update to authenticated
  using (public.is_circle_member(circle_id, auth.uid()))
  with check (public.is_circle_member(circle_id, auth.uid()));

create policy memories_delete on public.memories
  for delete to authenticated
  using (public.is_circle_member(circle_id, auth.uid()));

-- updated_at automatique.
drop trigger if exists albums_touch on public.albums;
create trigger albums_touch
  before update on public.albums
  for each row execute function public.set_updated_at();

drop trigger if exists memories_touch on public.memories;
create trigger memories_touch
  before update on public.memories
  for each row execute function public.set_updated_at();

-- Lecture des médias : ajouter albums et souvenirs.
create or replace function public.can_read_media_asset(
  p_media_id uuid, p_user_id uuid
) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.media_assets ma
    where ma.id = p_media_id
      and (
        ma.owner_id = p_user_id
        or exists (
          select 1 from public.messages m
          join public.conversation_members cm
            on cm.conversation_id = m.conversation_id
          where m.media_asset_id = ma.id
            and cm.user_id = p_user_id
        )
        or exists (
          select 1
          from public.album_items ai
          join public.albums a on a.id = ai.album_id
          where ai.media_asset_id = ma.id
            and public.is_circle_member(a.circle_id, p_user_id)
        )
        or exists (
          select 1 from public.memories me
          where me.media_asset_id = ma.id
            and public.is_circle_member(me.circle_id, p_user_id)
        )
      )
  );
$$;

-- Stockage utilisé par un cercle (médias distincts des messages, albums
-- et souvenirs).
create or replace function public.circle_storage_usage(p_circle_id uuid)
returns bigint
language sql stable security definer set search_path = public as $$
  select coalesce(sum(size_bytes), 0)::bigint
  from (
    select distinct ma.id, ma.size_bytes
    from public.media_assets ma
    where exists (
      select 1
      from public.messages m
      join public.conversations c on c.id = m.conversation_id
      where m.media_asset_id = ma.id
        and c.kind = 'circle'
        and c.circle_id = p_circle_id
    )
    or exists (
      select 1
      from public.album_items ai
      join public.albums a on a.id = ai.album_id
      where ai.media_asset_id = ma.id
        and a.circle_id = p_circle_id
    )
    or exists (
      select 1 from public.memories me
      where me.media_asset_id = ma.id
        and me.circle_id = p_circle_id
    )
  ) used;
$$;

revoke all on function public.circle_storage_usage(uuid) from public;
grant execute on function public.circle_storage_usage(uuid) to authenticated;
