-- Active le planificateur quotidien du moteur de libération.
create extension if not exists pg_cron;

do $$
begin
  begin
    perform cron.unschedule('legacy-release-daily');
  exception when others then
    null;
  end;
  perform cron.schedule(
    'legacy-release-daily',
    '15 3 * * *',
    'select public.release_due_legacy_messages();'
  );
end;
$$;
