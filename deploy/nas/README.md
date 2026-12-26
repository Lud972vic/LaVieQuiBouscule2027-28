# Déploiement NAS Synology — kit

La procédure complète est dans
[`Docs/OPS/NAS_SYNOLOGY.md`](../../Docs/OPS/NAS_SYNOLOGY.md). Ce dossier
contient uniquement les fichiers à copier sur le NAS.

Pour recréer le bundle `lvqb-nas` (dossier + ZIP prêt à déposer), voir
[`Docs/OPS/CREER_BUNDLE_LVQB_NAS.md`](../../Docs/OPS/CREER_BUNDLE_LVQB_NAS.md).

| Fichier | Rôle |
|---|---|
| `docker-compose.app.yml` | Ajoute le conteneur nginx `lvqb-web` et les secrets des Edge Functions |
| `nginx/default.conf` | Sert Flutter, proxifie Supabase sous `/sb` et les webhooks |
| `env.production.example` | Valeurs à reporter dans `supabase/.env` (jamais les secrets générés) |
| `sql/production_settings.sql` | Réglages `app_settings` après migrations |
| `scripts/build-web.ps1` | Build Flutter web avec `--dart-define` |
| `scripts/deploy-nas.ps1` | Envoie le build + nginx + fonctions sur le NAS |
| `scripts/fetch-supabase-docker.ps1` | Récupère le dossier Docker officiel à une version figée |
| `scripts/backup-nas.sh` | Sauvegarde quotidienne (base + storage + `.env`) |

## Ordre rapide

```powershell
# 1. Récupérer Supabase (une fois)
powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/fetch-supabase-docker.ps1
scp -P 922 -r deploy/nas/supabase Lud972vic@IP-DU-NAS:/volume1/docker/laviequibouscule/

# 2. Construire l'app
powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/build-web.ps1 `
  -SupabaseUrl "https://laviequibouscule.i234.me/sb" `
  -SupabaseAnonKey "sb_publishable_..."

# 3. Envoyer
powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/deploy-nas.ps1 -NasHost IP-DU-NAS -NasUser Lud972vic -SshPort 922
```

Puis, sur le NAS : générer `.env`, démarrer la stack, appliquer les
migrations, redémarrer `lvqb-web`. Voir le runbook pour les commandes
exactes et les vérifications.

> Ne jamais envoyer `supabase/.env` ni `supabase/functions/.env` : ils
> contiennent les secrets de production.
