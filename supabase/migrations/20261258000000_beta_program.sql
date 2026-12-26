-- Phase 1 — beta privée.
--
-- - `beta_feedback` : retours des testeurs, visibles par leur auteur et
--   par les admins via RPC (AAL2).
-- - `admin_beta_metrics()` : compteurs agrégés, sans contenu personnel.
-- - `admin_beta_feedback()` : file de retours pour le back-office.
--
-- Le code d'accès beta n'est PAS stocké ici : il est conservé dans
-- `app_settings` sous `beta_access_code_hash` (SHA-256 hexadécimal) et
-- vérifié par l'Edge Function `beta-signup`. Voir la documentation
-- `Docs/OPS/BETA_PHASE_1.md`.

create table if not exists public.beta_feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  category text not null default 'other'
    check (category in ('bug', 'idea', 'other')),
  message text not null check (char_length(message) between 1 and 4000),
  page text check (page is null or char_length(page) <= 200),
  status text not null default 'new'
    check (status in ('new', 'read', 'done')),
  created_at timestamptz not null default now(),
  handled_by uuid references public.profiles (id) on delete set null,
  handled_at timestamptz
);

create index if not exists beta_feedback_created_idx
  on public.beta_feedback (created_at desc);
create index if not exists beta_feedback_status_idx
  on public.beta_feedback (status);

alter table public.beta_feedback enable row level security;

drop policy if exists beta_feedback_insert_own on public.beta_feedback;
create policy beta_feedback_insert_own
  on public.beta_feedback for insert
  to authenticated
  with check (user_id = auth.uid());

drop policy if exists beta_feedback_select_own on public.beta_feedback;
create policy beta_feedback_select_own
  on public.beta_feedback for select
  to authenticated
  using (user_id = auth.uid());

create or replace function public.admin_beta_metrics()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_beta_users int;
  v_feedback_new int;
  v_active_7d int;
begin
  perform public.admin_require_aal2();

  select count(*) into v_beta_users
  from public.subscriptions
  where status = 'active'
    and grant_reason = 'beta'
    and (current_period_end is null or current_period_end > now());

  select count(*) into v_feedback_new
  from public.beta_feedback
  where status = 'new';

  select count(*) into v_active_7d
  from auth.users
  where last_sign_in_at > now() - interval '7 days';

  return jsonb_build_object(
    'accounts', (select count(*) from public.profiles),
    'beta_accounts', v_beta_users,
    'circles', (select count(*) from public.circles),
    'messages', (select count(*) from public.messages),
    'memories', (select count(*) from public.memories),
    'media', (select count(*) from public.media_assets),
    'active_7d', v_active_7d,
    'feedback_new', v_feedback_new
  );
end;
$$;

create or replace function public.admin_beta_feedback(p_limit int default 100)
returns table (
  id uuid,
  user_id uuid,
  display_name text,
  email text,
  category text,
  message text,
  page text,
  status text,
  created_at timestamptz
)
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.admin_require_aal2();
  return query
    select f.id, f.user_id, p.display_name, u.email,
           f.category, f.message, f.page, f.status, f.created_at
    from public.beta_feedback f
    join public.profiles p on p.id = f.user_id
    join auth.users u on u.id = f.user_id
    order by f.created_at desc
    limit greatest(1, least(coalesce(p_limit, 100), 500));
end;
$$;

create or replace function public.admin_beta_feedback_set_status(
  p_id uuid,
  p_status text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.admin_require_aal2();
  if p_status not in ('new', 'read', 'done') then
    raise exception 'Statut invalide.' using errcode = '22023';
  end if;
  update public.beta_feedback
  set status = p_status,
      handled_by = auth.uid(),
      handled_at = now()
  where id = p_id;
end;
$$;

revoke all on function public.admin_beta_metrics() from public, anon;
revoke all on function public.admin_beta_feedback(int) from public, anon;
revoke all on function public.admin_beta_feedback_set_status(uuid, text) from public, anon;
grant execute on function public.admin_beta_metrics() to authenticated;
grant execute on function public.admin_beta_feedback(int) to authenticated;
grant execute on function public.admin_beta_feedback_set_status(uuid, text) to authenticated;
