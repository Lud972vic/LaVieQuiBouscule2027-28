-- =====================================================================
-- Favoris et commentaires sur les souvenirs (D-47)
--
-- * un favori par utilisateur et par souvenir ;
-- * commentaires visibles par les membres du cercle, supprimables par
--   leur auteur uniquement.
-- =====================================================================

create table if not exists public.memory_favorites (
  memory_id uuid not null references public.memories(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (memory_id, user_id)
);

create table if not exists public.memory_comments (
  id uuid primary key default gen_random_uuid(),
  memory_id uuid not null references public.memories(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 1000),
  created_at timestamptz not null default now()
);

create index if not exists memory_comments_memory_idx
  on public.memory_comments(memory_id, created_at);

alter table public.memory_favorites enable row level security;
alter table public.memory_comments enable row level security;

create policy memory_favorites_select on public.memory_favorites
  for select to authenticated
  using (exists (
    select 1 from public.memories m
    where m.id = memory_favorites.memory_id
      and public.is_circle_member(m.circle_id, auth.uid())
  ));

create policy memory_favorites_insert on public.memory_favorites
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.memories m
      where m.id = memory_favorites.memory_id
        and public.is_circle_member(m.circle_id, auth.uid())
    )
  );

create policy memory_favorites_delete on public.memory_favorites
  for delete to authenticated
  using (user_id = auth.uid());

create policy memory_comments_select on public.memory_comments
  for select to authenticated
  using (exists (
    select 1 from public.memories m
    where m.id = memory_comments.memory_id
      and public.is_circle_member(m.circle_id, auth.uid())
  ));

create policy memory_comments_insert on public.memory_comments
  for insert to authenticated
  with check (
    author_id = auth.uid()
    and exists (
      select 1 from public.memories m
      where m.id = memory_comments.memory_id
        and public.is_circle_member(m.circle_id, auth.uid())
    )
  );

create policy memory_comments_delete on public.memory_comments
  for delete to authenticated
  using (author_id = auth.uid());
