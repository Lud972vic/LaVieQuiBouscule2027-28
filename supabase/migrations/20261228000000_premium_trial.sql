-- Essai de 15 jours puis engagement de 12 mois (D-62).
alter table public.subscriptions
  add column if not exists trial_end timestamptz;

create or replace function public.my_premium_status()
returns jsonb
language sql security definer stable set search_path = public
as $$
  select jsonb_build_object(
    'is_premium', coalesce((
      s.status in ('active', 'trialing')
      and (s.current_period_end is null or s.current_period_end > now())
    ), false),
    'status', coalesce(s.status, 'none'),
    'plan', coalesce(s.plan, 'free'),
    'trial_end', s.trial_end,
    'current_period_end', s.current_period_end,
    'commitment_end', s.commitment_end,
    'cancel_at_period_end', coalesce(s.cancel_at_period_end, false)
  )
  from (select auth.uid() as uid) u
  left join public.subscriptions s on s.user_id = u.uid;
$$;
