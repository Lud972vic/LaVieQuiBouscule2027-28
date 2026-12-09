-- Durcissement : les helpers internes ne doivent pas être appelables
-- directement par les clients.

revoke all on function public.admin_rate_limit(text, int) from public;
revoke all on function public.admin_log(text, text, uuid, jsonb) from public;
revoke all on function public.reject_suspended_write() from public;
revoke all on function public.log_subscription_change() from public;
revoke all on function public.admin_record_backup(text, text, bigint, text) from public;
