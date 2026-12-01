-- =====================================================================
-- La vie qui bouscule — Schéma initial v1
-- Décisions couvertes : D-01 (cercles privés), D-04..D-07 (précisées par
-- D-36), D-09/D-37 (conservation), D-22/D-38 (kit de continuité 2-de-2),
-- D-39 (pas de fonds), RGPD minimal.
-- =====================================================================

-- ---------- Extensions ----------
create extension if not exists "pgcrypto";

-- Trigger updated_at générique (utilisé par les triggers ci-dessous).
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------- Profils ----------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 80),
  birth_date date,
  avatar_url text,
  locale text not null default 'fr-FR',
  is_minor boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- Création automatique du profil à l'inscription.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', split_part(new.email, '@', 1)));
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------- Cercles familiaux ----------

create table public.circles (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 120),
  created_by uuid not null references public.profiles (id) on delete restrict,
  created_at timestamptz not null default now(),
  archived_at timestamptz
);

create table public.circle_members (
  circle_id uuid not null references public.circles (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null default 'member'
    check (role in ('owner', 'admin', 'member', 'guest')),
  joined_at timestamptz not null default now(),
  primary key (circle_id, user_id)
);

create index circle_members_user_idx on public.circle_members (user_id);

create table public.invitations (
  id uuid primary key default gen_random_uuid(),
  circle_id uuid not null references public.circles (id) on delete cascade,
  email text not null,
  role text not null default 'member'
    check (role in ('admin', 'member', 'guest')),
  token text not null unique default encode(gen_random_bytes(24), 'hex'),
  invited_by uuid not null references public.profiles (id),
  status text not null default 'pending'
    check (status in ('pending', 'accepted', 'revoked', 'expired')),
  expires_at timestamptz not null default (now() + interval '14 days'),
  created_at timestamptz not null default now()
);

create index invitations_circle_idx on public.invitations (circle_id);
create index invitations_token_idx on public.invitations (token);

-- ---------- Contacts de confiance & kit de continuité (D-38) ----------

create table public.trusted_contacts (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  -- Lien vers un compte si le contact a rejoint la plateforme ;
  -- NULL pour un contact externe (nom + e-mail suffisent pour le kit).
  contact_user_id uuid references public.profiles (id) on delete set null,
  display_name text not null check (char_length(display_name) between 1 and 120),
  email text,
  phone text,
  relationship text check (char_length(relationship) <= 120),
  can_signal_death boolean not null default true,
  -- Part du kit de continuité : exactement 2 contacts, parts 'a' et 'b' (2-de-2).
  kit_share text check (kit_share in ('a', 'b')),
  kit_share_issued_at timestamptz,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (owner_id, contact_user_id),
  -- Un seul détenteur par part du kit.
  unique (owner_id, kit_share)
);

create trigger trusted_contacts_set_updated_at
  before update on public.trusted_contacts
  for each row execute function public.set_updated_at();

create index trusted_contacts_owner_idx on public.trusted_contacts (owner_id);
create index trusted_contacts_user_idx on public.trusted_contacts (contact_user_id);

-- ---------- Messages différés (D-36) ----------

create table public.legacy_messages (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles (id) on delete restrict,
  -- NULL = message strictement personnel (hors cercle).
  circle_id uuid references public.circles (id) on delete set null,
  title text check (char_length(title) <= 200),
  -- Contenu chiffré côté client (enveloppe crypto) : la plateforme
  -- ne voit jamais le clair. NULL tant que le brouillon n'est pas scellé.
  content_envelope jsonb,
  delivery_mode text not null default 'scheduled'
    check (delivery_mode in ('scheduled', 'on_death')),
  -- Date de remise obligatoire (garde-fou, D-36).
  delivery_date date not null,
  status text not null default 'draft'
    check (status in ('draft', 'sealed', 'scheduled', 'released', 'cancelled', 'disputed')),
  sealed_at timestamptz,
  released_at timestamptz,
  -- Suspension via le bouton « En vie » (D-36 §6.1).
  suspended_at timestamptz,
  suspension_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (delivery_mode = 'scheduled' or delivery_date is not null)
);

create trigger legacy_messages_set_updated_at
  before update on public.legacy_messages
  for each row execute function public.set_updated_at();

create index legacy_messages_author_idx on public.legacy_messages (author_id);
create index legacy_messages_delivery_idx
  on public.legacy_messages (delivery_date) where status in ('sealed', 'scheduled');

create table public.legacy_recipients (
  id uuid primary key default gen_random_uuid(),
  message_id uuid not null references public.legacy_messages (id) on delete cascade,
  -- Destinataire plateforme ; NULL pour un destinataire externe
  -- (e-mail seul, vérifié à la libération).
  user_id uuid references public.profiles (id) on delete set null,
  external_email text,
  external_name text,
  release_order smallint not null default 1,
  notified_at timestamptz,
  delivered_at timestamptz,
  delivery_status text not null default 'pending'
    check (delivery_status in ('pending', 'notified', 'delivered', 'failed')),
  created_at timestamptz not null default now(),
  check (user_id is not null or external_email is not null)
);

create index legacy_recipients_message_idx on public.legacy_recipients (message_id);
create index legacy_recipients_user_idx on public.legacy_recipients (user_id);

-- ---------- Procédures de transmission (D-36) ----------

create table public.legacy_cases (
  id uuid primary key default gen_random_uuid(),
  message_id uuid not null references public.legacy_messages (id) on delete cascade,
  -- 'scheduled' : libération à la date de remise.
  -- 'death'     : livraison anticipée « au décès » (D-36 §5.2).
  case_type text not null check (case_type in ('scheduled', 'death')),
  status text not null default 'pending'
    check (status in ('pending', 'grace', 'delivered', 'cancelled', 'disputed', 'expired')),
  -- Signalement « au décès ».
  reported_by uuid references public.trusted_contacts (id) on delete set null,
  death_certificate_path text,
  reported_at timestamptz,
  -- Grâce de 14 jours (D-36).
  grace_ends_at timestamptz,
  -- Bouton « En vie ».
  alive_reported_at timestamptz,
  alive_reported_by uuid references public.profiles (id) on delete set null,
  resolved_at timestamptz,
  resolution text check (char_length(resolution) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger legacy_cases_set_updated_at
  before update on public.legacy_cases
  for each row execute function public.set_updated_at();

create index legacy_cases_message_idx on public.legacy_cases (message_id);
create index legacy_cases_status_idx on public.legacy_cases (status)
  where status in ('pending', 'grace');

-- Journal de livraison par destinataire (anti double transmission).
create table public.legacy_delivery_logs (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.legacy_cases (id) on delete cascade,
  recipient_id uuid not null references public.legacy_recipients (id) on delete cascade,
  delivered_at timestamptz not null default now(),
  channel text not null default 'link'
    check (channel in ('link', 'email', 'push')),
  -- Empêche toute double livraison du même destinataire pour un même cas.
  unique (case_id, recipient_id)
);

-- ---------- Notifications ----------

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  type text not null,
  title text not null,
  body text,
  payload jsonb not null default '{}',
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index notifications_user_idx
  on public.notifications (user_id, created_at desc) where read_at is null;

-- ---------- Journal d'audit (append-only) ----------

create table public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references public.profiles (id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  metadata jsonb not null default '{}',
  created_at timestamptz not null default now()
);

create index audit_logs_entity_idx on public.audit_logs (entity_type, entity_id);
create index audit_logs_actor_idx on public.audit_logs (actor_id, created_at desc);

-- Append-only : aucune modification ni suppression.
create or replace function public.audit_logs_immutable()
returns trigger
language plpgsql
as $$
begin
  raise exception 'audit_logs est append-only';
end;
$$;

create trigger audit_logs_no_update
  before update or delete on public.audit_logs
  for each row execute function public.audit_logs_immutable();

-- ---------- Helpers (après création des tables) ----------

-- Renvoie le rôle d'un utilisateur dans un cercle (NULL si absent).
create or replace function public.circle_role(p_circle_id uuid, p_user_id uuid)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role from public.circle_members
  where circle_id = p_circle_id and user_id = p_user_id;
$$;

-- Vrai si l'utilisateur est membre du cercle (quel que soit le rôle).
create or replace function public.is_circle_member(p_circle_id uuid, p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.circle_members
    where circle_id = p_circle_id and user_id = p_user_id
  );
$$;

-- Vrai si deux utilisateurs partagent au moins un cercle.
create or replace function public.shares_circle_with(p_user_a uuid, p_user_b uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.circle_members ma
    join public.circle_members mb on mb.circle_id = ma.circle_id
    where ma.user_id = p_user_a and mb.user_id = p_user_b
  );
$$;

-- Vrai si l'utilisateur est l'auteur du message.
create or replace function public.is_legacy_message_author(p_message_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.legacy_messages
    where id = p_message_id and author_id = auth.uid()
  );
$$;

-- Vrai si l'utilisateur est destinataire d'un message déjà libéré.
create or replace function public.is_released_message_recipient(p_message_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.legacy_messages m
    join public.legacy_recipients r on r.message_id = m.id
    where m.id = p_message_id
      and m.status = 'released'
      and r.user_id = auth.uid()
  );
$$;

-- ---------- Row Level Security ----------

alter table public.profiles enable row level security;
alter table public.circles enable row level security;
alter table public.circle_members enable row level security;
alter table public.invitations enable row level security;
alter table public.trusted_contacts enable row level security;
alter table public.legacy_messages enable row level security;
alter table public.legacy_recipients enable row level security;
alter table public.legacy_cases enable row level security;
alter table public.legacy_delivery_logs enable row level security;
alter table public.notifications enable row level security;
alter table public.audit_logs enable row level security;

-- Profils : chacun gère le sien ; lecture élargie aux membres de cercles communs.
create policy profiles_select on public.profiles
  for select to authenticated
  using (id = auth.uid() or public.shares_circle_with(auth.uid(), id));

create policy profiles_insert on public.profiles
  for insert to authenticated
  with check (id = auth.uid());

create policy profiles_update on public.profiles
  for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

-- Cercles : les membres lisent ; le créateur insère ; owner/admin gèrent.
create policy circles_select on public.circles
  for select to authenticated
  using (public.is_circle_member(id, auth.uid()));

create policy circles_insert on public.circles
  for insert to authenticated
  with check (created_by = auth.uid());

create policy circles_update on public.circles
  for update to authenticated
  using (public.circle_role(id, auth.uid()) in ('owner', 'admin'));

-- Membres du cercle : lecture pour les membres ; gestion par owner/admin.
create policy circle_members_select on public.circle_members
  for select to authenticated
  using (public.is_circle_member(circle_id, auth.uid()));

create policy circle_members_insert on public.circle_members
  for insert to authenticated
  with check (public.circle_role(circle_id, auth.uid()) in ('owner', 'admin'));

create policy circle_members_delete on public.circle_members
  for delete to authenticated
  using (public.circle_role(circle_id, auth.uid()) in ('owner', 'admin'));

-- Invitations : owner/admin du cercle gèrent ; le destinataire lit par token
-- (accès via Edge Function, pas de politique directe sur le token).
create policy invitations_select on public.invitations
  for select to authenticated
  using (public.circle_role(circle_id, auth.uid()) in ('owner', 'admin'));

create policy invitations_insert on public.invitations
  for insert to authenticated
  with check (public.circle_role(circle_id, auth.uid()) in ('owner', 'admin'));

create policy invitations_update on public.invitations
  for update to authenticated
  using (public.circle_role(circle_id, auth.uid()) in ('owner', 'admin'));

-- Contacts de confiance : le propriétaire gère les siens ;
-- le contact désigné peut lire sa propre fiche (pour accepter le kit).
create policy trusted_contacts_select on public.trusted_contacts
  for select to authenticated
  using (owner_id = auth.uid() or contact_user_id = auth.uid());

create policy trusted_contacts_insert on public.trusted_contacts
  for insert to authenticated
  with check (owner_id = auth.uid());

create policy trusted_contacts_update on public.trusted_contacts
  for update to authenticated
  using (owner_id = auth.uid())
  with check (owner_id = auth.uid());

create policy trusted_contacts_delete on public.trusted_contacts
  for delete to authenticated
  using (owner_id = auth.uid());

-- Messages différés : l'auteur garde le contrôle total tant que le
-- message n'est pas libéré. Les destinataires ne voient jamais le contenu
-- (content_envelope reste chiffré) ; la libération passe par Edge Function.
create policy legacy_messages_select_author on public.legacy_messages
  for select to authenticated
  using (author_id = auth.uid());

create policy legacy_messages_insert on public.legacy_messages
  for insert to authenticated
  with check (author_id = auth.uid() and status = 'draft');

create policy legacy_messages_update on public.legacy_messages
  for update to authenticated
  using (author_id = auth.uid() and status in ('draft', 'sealed', 'scheduled', 'disputed'))
  with check (author_id = auth.uid());

-- Destinataires : l'auteur gère la liste ; un destinataire plateforme
-- peut vérifier qu'il figure bien dans un message libéré (métadonnées seules).
create policy legacy_recipients_select on public.legacy_recipients
  for select to authenticated
  using (
    public.is_legacy_message_author(message_id)
    or public.is_released_message_recipient(message_id)
  );

create policy legacy_recipients_insert on public.legacy_recipients
  for insert to authenticated
  with check (exists (
    select 1 from public.legacy_messages m
    where m.id = message_id
      and m.author_id = auth.uid()
      and m.status in ('draft', 'sealed', 'scheduled', 'disputed')));

create policy legacy_recipients_update on public.legacy_recipients
  for update to authenticated
  using (exists (
    select 1 from public.legacy_messages m
    where m.id = message_id and m.author_id = auth.uid()));

create policy legacy_recipients_delete on public.legacy_recipients
  for delete to authenticated
  using (exists (
    select 1 from public.legacy_messages m
    where m.id = message_id and m.author_id = auth.uid()));

-- Cas de transmission : auteur + contact de confiance déclarant +
-- service role. Jamais les destinataires (leur notification suffit).
create policy legacy_cases_select on public.legacy_cases
  for select to authenticated
  using (
    exists (
      select 1 from public.legacy_messages m
      where m.id = message_id and m.author_id = auth.uid()
    )
    or exists (
      select 1 from public.trusted_contacts tc
      where tc.id = reported_by and tc.contact_user_id = auth.uid()
    )
  );

-- Journaux de livraison : lecture par l'auteur du message uniquement.
create policy legacy_delivery_logs_select on public.legacy_delivery_logs
  for select to authenticated
  using (exists (
    select 1
    from public.legacy_recipients r
    join public.legacy_messages m on m.id = r.message_id
    where r.id = recipient_id and m.author_id = auth.uid()));

-- Notifications : chacun les siennes.
create policy notifications_select on public.notifications
  for select to authenticated
  using (user_id = auth.uid());

create policy notifications_update on public.notifications
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- Audit : lecture de ses propres actions ; écriture via service role
-- (Edge Functions) ou trigger — pas d'insert client direct.
create policy audit_logs_select_own on public.audit_logs
  for select to authenticated
  using (actor_id = auth.uid());

-- ---------- Commentaires ----------

comment on table public.legacy_messages is
  'Messages différés (D-36) : date de remise obligatoire, mode scheduled|on_death, contenu chiffré côté client.';
comment on table public.trusted_contacts is
  'Contacts de confiance (D-01, D-38) : signalement de décès + parts du kit de continuité 2-de-2.';
comment on table public.audit_logs is
  'Journal d''audit append-only : qui a fait quoi, quand.';
