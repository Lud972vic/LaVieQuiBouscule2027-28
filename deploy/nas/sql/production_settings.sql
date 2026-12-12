-- =====================================================================
-- Réglages de production à appliquer APRÈS les migrations.
--
--   psql "postgresql://postgres:MOT_DE_PASSE@127.0.0.1:5433/postgres" \
--        -v nas_host=NAS.synology.me \
--        -v mail_from='La vie qui bouscule <noreply@laviequibouscule.fr>' \
--        -f sql/production_settings.sql
--
-- La clé Resend n'est PAS ici : elle vit dans Vault (voir le runbook).
-- =====================================================================

\set ON_ERROR_STOP on

-- La stack auto-hébergée n'active pas Vault automatiquement (contrairement
-- à la CLI locale). Sans cette extension, get_legacy_key() et les e-mails
-- Resend échouent silencieusement.
create extension if not exists supabase_vault;

\if :{?mail_from}
\else
  \set mail_from 'La vie qui bouscule <noreply@laviequibouscule.fr>'
\endif

\if :{?nas_host}
\else
  \warn 'ERREUR: passer -v nas_host=NAS.synology.me'
  \q
\endif

update public.app_settings
set value = 'https://' || :'nas_host'
where key = 'app_base_url';

update public.app_settings
set value = 'resend'
where key = 'legacy_email_provider';

update public.app_settings
set value = :'mail_from'
where key = 'legacy_email_from';

update public.app_settings
set value = 'true'
where key = 'legacy_email_enabled';

-- Pas de LM Studio sur le NAS : l'IA reste désactivée tant qu'un
-- serveur local n'est pas joignable (voir Docs/OPS/NAS_SYNOLOGY.md).
update public.app_settings
set value = 'false'
where key = 'ai_enabled';

insert into public.app_settings (key, value)
values ('legacy_email_api_key_secret', 'resend_api_key')
on conflict (key) do update set value = excluded.value;

select key, value
from public.app_settings
order by key;
