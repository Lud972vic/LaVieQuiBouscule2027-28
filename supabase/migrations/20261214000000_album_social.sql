-- =====================================================================
-- Favoris et commentaires sur les albums (D-48)
--
-- * un favori par utilisateur et par album ;
-- * commentaires visibles par les membres du cercle, supprimables par
--   leur auteur uniquement.
-- =====================================================================

create table if not exists public.album_favorites (
  album_id uuid not null references public.albums(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (album_id, user_id)
);

create table if not exists public.album_comments (
  id uuid primary key default gen_random_uuid(),
  album_id uuid not null references public.albums(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 1000),
  created_at timestamptz not null default now()
);

create index if not exists album_comments_album_idx
  on public.album_comments(album_id, created_at);

alter table public.album_favorites enable row level security;
alter table public.album_comments enable row level security;

create policy album_favorites_select on public.album_favorites
  for select to authenticated
  using (exists (
    select 1 from public.albums a
    where a.id = album_favorites.album_id
      and public.is_circle_member(a.circle_id, auth.uid())
  ));

create policy album_favorites_insert on public.album_favorites
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.albums a
      where a.id = album_favorites.album_id
        and public.is_circle_member(a.circle_id, auth.uid())
    )
  );

create policy album_favorites_delete on public.album_favorites
  for delete to authenticated
  using (user_id = auth.uid());

create policy album_comments_select on public.album_comments
  for select to authenticated
  using (exists (
    select 1 from public.albums a
    where a.id = album_comments.album_id
      and public.is_circle_member(a.circle_id, auth.uid())
  ));

create policy album_comments_insert on public.album_comments
  for insert to authenticated
  with check (
    author_id = auth.uid()
    and exists (
      select 1 from public.albums a
      where a.id = album_comments.album_id
        and public.is_circle_member(a.circle_id, auth.uid())
    )
  );

create policy album_comments_delete on public.album_comments
  for delete to authenticated
  using (author_id = auth.uid());
