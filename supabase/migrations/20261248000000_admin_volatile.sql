-- Les RPC admin écrivent dans admin_action_limits (rate limit).
-- Une fonction STABLE s'exécute en lecture seule : on les repasse VOLATILE.

alter function public.admin_search_users(text, int) volatile;
alter function public.admin_list_subscriptions(text, int) volatile;
alter function public.admin_subscription_history(uuid) volatile;
alter function public.admin_reports(text) volatile;
alter function public.admin_audit_logs(int) volatile;
alter function public.admin_audit_export(int) volatile;
alter function public.admin_email_events(int) volatile;
alter function public.admin_alerts() volatile;
alter function public.admin_dashboard_stats() volatile;
alter function public.pending_legacy_deaths() volatile;
