-- =====================================================================
-- Visites guidées (D-63) : préférence et pages déjà vues.
-- =====================================================================

alter table public.profiles
  add column if not exists tours_enabled boolean not null default true,
  add column if not exists tour_seen_pages text[] not null default '{}';

create or replace function public.mark_tour_seen(p_page text)
returns void
language plpgsql security definer set search_path = public
as $$
begin
  update public.profiles
  set tour_seen_pages = case
    when p_page = any(tour_seen_pages) then tour_seen_pages
    else array_append(tour_seen_pages, p_page)
  end
  where id = auth.uid();
end;
$$;

create or replace function public.set_tours_enabled(p_enabled boolean)
returns void
language plpgsql security definer set search_path = public
as $$
begin
  update public.profiles
  set tours_enabled = p_enabled
  where id = auth.uid();
end;
$$;

revoke all on function public.mark_tour_seen(text) from public;
grant execute on function public.mark_tour_seen(text) to authenticated;
revoke all on function public.set_tours_enabled(boolean) from public;
grant execute on function public.set_tours_enabled(boolean) to authenticated;
