-- =====================================================================
-- Socle IA locale (D-73) : configuration, quota, usage.
-- =====================================================================

insert into public.app_settings (key, value) values
  ('ai_enabled', 'false'),
  ('ollama_url', 'http://host.docker.internal:11434'),
  ('ollama_chat_model', 'llama3.1'),
  ('ollama_embedding_model', 'nomic-embed-text'),
  ('whisper_url', 'http://host.docker.internal:8000/v1/audio/transcriptions'),
  ('ai_daily_limit', '50')
on conflict (key) do nothing;

create table if not exists public.ai_usage (
  user_id uuid not null references public.profiles(id) on delete cascade,
  day date not null default current_date,
  count int not null default 0,
  primary key (user_id, day)
);

alter table public.ai_usage enable row level security;

drop policy if exists ai_usage_select_own on public.ai_usage;
create policy ai_usage_select_own on public.ai_usage
  for select to authenticated
  using (user_id = auth.uid());

create or replace function public.consume_ai_quota()
returns int
language plpgsql security definer set search_path = public
as $$
declare
  v_enabled text;
  v_limit int;
  v_count int;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;

  select value into v_enabled
  from public.app_settings where key = 'ai_enabled';
  if coalesce(v_enabled, 'false') <> 'true' then
    raise exception 'L''IA locale est désactivée';
  end if;

  select coalesce(value::int, 50) into v_limit
  from public.app_settings where key = 'ai_daily_limit';

  insert into public.ai_usage (user_id, day, count)
  values (auth.uid(), current_date, 1)
  on conflict (user_id, day) do update
    set count = ai_usage.count + 1
    where ai_usage.count < v_limit
  returning count into v_count;

  if v_count is null then
    raise exception 'Quota IA quotidien atteint';
  end if;

  return v_count;
end;
$$;

revoke all on function public.consume_ai_quota() from public;
grant execute on function public.consume_ai_quota() to authenticated;
