-- =====================================================================
-- Premium / Stripe (D-61)
--
-- Le webhook Edge Function écrit avec le service role ; l'app ne lit que
-- son propre statut via my_premium_status().
-- =====================================================================

create table if not exists public.stripe_customers (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  customer_id text not null unique,
  created_at timestamptz not null default now()
);

alter table public.stripe_customers enable row level security;

create table if not exists public.subscriptions (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  stripe_customer_id text,
  stripe_subscription_id text unique,
  plan text not null default 'premium',
  status text not null default 'incomplete',
  price_id text,
  current_period_start timestamptz,
  current_period_end timestamptz,
  commitment_start timestamptz,
  commitment_end timestamptz,
  cancel_at_period_end boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.subscriptions enable row level security;

drop policy if exists subscriptions_select_own on public.subscriptions;
create policy subscriptions_select_own on public.subscriptions
  for select to authenticated
  using (user_id = auth.uid());

create or replace function public.my_premium_status()
returns jsonb
language sql security definer stable set search_path = public
as $$
  select jsonb_build_object(
    'is_premium', (
      s.status in ('active', 'trialing')
      and (s.current_period_end is null or s.current_period_end > now())
    ),
    'status', coalesce(s.status, 'none'),
    'plan', coalesce(s.plan, 'free'),
    'current_period_end', s.current_period_end,
    'commitment_end', s.commitment_end,
    'cancel_at_period_end', coalesce(s.cancel_at_period_end, false)
  )
  from (select auth.uid() as uid) u
  left join public.subscriptions s on s.user_id = u.uid;
$$;

revoke all on function public.my_premium_status() from public;
grant execute on function public.my_premium_status() to authenticated;
