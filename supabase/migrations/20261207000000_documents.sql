-- Documents familiaux : textes riches (Delta Quill) rattachés à un cercle.
-- Tout membre du cercle peut lire, créer, modifier et supprimer les
-- documents du cercle (choix produit : « par cercle, tous membres »).

create table if not exists public.documents (
  id uuid primary key default gen_random_uuid(),
  circle_id uuid not null references public.circles(id) on delete cascade,
  title text not null default 'Sans titre',
  -- Contenu = JSON Delta de flutter_quill (ops + métadonnées).
  content jsonb not null default '{"ops":[{"insert":"\\n"}]}'::jsonb,
  created_by uuid not null references public.profiles(id),
  updated_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists documents_circle_id_idx
  on public.documents(circle_id, updated_at desc);

alter table public.documents enable row level security;

-- Lecture : membres du cercle uniquement.
create policy documents_select on public.documents
  for select to authenticated
  using (public.is_circle_member(circle_id, auth.uid()));

-- Création : membre du cercle, et created_by = soi-même.
create policy documents_insert on public.documents
  for insert to authenticated
  with check (
    created_by = auth.uid()
    and public.is_circle_member(circle_id, auth.uid())
  );

-- Modification : membre du cercle, auteur uniquement pour updated_by
-- (la policy suffit : tout membre peut éditer, updated_by est indicatif).
create policy documents_update on public.documents
  for update to authenticated
  using (public.is_circle_member(circle_id, auth.uid()))
  with check (public.is_circle_member(circle_id, auth.uid()));

-- Suppression : membre du cercle (cohérent avec « tous membres éditent »).
create policy documents_delete on public.documents
  for delete to authenticated
  using (public.is_circle_member(circle_id, auth.uid()));

-- updated_at automatique.
create or replace function public.documents_touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  new.updated_by = auth.uid();
  return new;
end;
$$;

drop trigger if exists documents_touch on public.documents;
create trigger documents_touch
  before update on public.documents
  for each row execute function public.documents_touch_updated_at();
