-- `auth.users.email` est un varchar(255) : la fonction déclarait `text`.
-- Cast explicite pour que la RPC admin_beta_feedback fonctionne.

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
    select f.id, f.user_id, p.display_name, u.email::text,
           f.category, f.message, f.page, f.status, f.created_at
    from public.beta_feedback f
    join public.profiles p on p.id = f.user_id
    join auth.users u on u.id = f.user_id
    order by f.created_at desc
    limit greatest(1, least(coalesce(p_limit, 100), 500));
end;
$$;

revoke all on function public.admin_beta_feedback(int) from public, anon;
grant execute on function public.admin_beta_feedback(int) to authenticated;
