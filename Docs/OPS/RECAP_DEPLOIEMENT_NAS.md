# Récapitulatif — mise en ligne sur NAS Synology

**Date :** 12 décembre 2026
**Objectif :** héberger l'application « La vie qui bouscule » et son backend
Supabase sur le NAS Synology DS218+, avec accès HTTPS public.
**État :** l'application est en ligne sur
`https://laviequibouscule.i234.me`. L'inscription et la connexion
fonctionnent. Un point reste à corriger : l'acceptation d'une invitation par
un compte **gratuit** (voir §7).

> ⚠️ Ce document ne contient **aucun secret**. Les mots de passe, clés JWT et
> clés Vault sont uniquement dans `supabase/.env` sur le NAS. Ce fichier doit
> être sauvegardé hors du NAS.

---

## 1. Identifiants et adresses

| Élément | Valeur |
|---|---|
| NAS | Synology DS218+ (x86_64, 2 cœurs) |
| RAM | 10 Go |
| DSM | 7.2, Container Manager |
| Nom du serveur | `MacoMakrel` |
| IP locale | `192.168.1.6` (bail DHCP à réserver) |
| Passerelle | `192.168.1.254` (Freebox) |
| DDNS | `laviequibouscule.i234.me` (Synology DDNS) |
| SSH | port **922**, en LAN uniquement |
| Application | `https://laviequibouscule.i234.me` |
| API Supabase | `https://laviequibouscule.i234.me/sb` |
| Racine du déploiement | `/volume1/docker/laviequibouscule` |
| Projet Docker | `supabase` (réseau `supabase_default`) |
| Conteneur web | `lvqb-web` (nginx, `127.0.0.1:8080`) |
| Passerelle API | `supabase-envoy` (`127.0.0.1:8000`) |

### Règle d'adressage

| Usage | Adresse |
|---|---|
| SSH / SCP | **IP locale** `192.168.1.6` |
| Application / API | **DDNS** `laviequibouscule.i234.me` |
| Certificat / proxy inverse | **DDNS** |
| PostgreSQL (migrations) | via `docker exec`, pas de port exposé |

Le DDNS pointe vers l'IP publique de la Freebox. Le SSH ne doit **jamais**
être redirigé sur Internet : il reste en LAN, VPN ou tunnel SSH.

---

## 2. Architecture

```
Internet
   │  HTTPS 443 uniquement
   ▼
Freebox (192.168.1.254)
   │  443 → 192.168.1.6:443
   │  80  → 192.168.1.6:80 (Let's Encrypt)
   ▼
Synology DSM
   │  certificat Let's Encrypt
   │  proxy inverse 443 → 127.0.0.1:8080
   ▼
lvqb-web (nginx)
   ├── /                 → build Flutter (web/)
   ├── /sb/...           → supabase-envoy:8000 (Auth, REST, Storage, Realtime)
   └── /webhooks/...     → supabase-edge-functions:9000
                              │
                              ▼
                    Supabase auto-hébergé (Docker)
                    db · envoy · auth · rest · realtime
                    storage · functions · studio · meta
```

**Choix structurant :** l'app et l'API partagent la même origine
(`https://laviequibouscule.i234.me`). Nginx retire le préfixe `/sb` avant
d'atteindre Supabase. Aucun CORS, aucun port supplémentaire à ouvrir.

---

## 3. Ce qui a été installé

### 3.1 Dossier Supabase

- Dossier Docker officiel de Supabase, version figée au commit
  `d65dacdb74d173f73839c98c09d74ddcc88a6502` (30 novembre 2026).
- Emplacement : `/volume1/docker/laviequibouscule/supabase`.
- Secrets générés par `utils/generate-keys.sh` et
  `utils/add-new-auth-keys.sh` (clés symétriques + paire ES256 + clés
  opaques `sb_publishable_` / `sb_secret_`).

### 3.2 Services conservés

| Service | Rôle |
|---|---|
| `supabase-db` | PostgreSQL 17 |
| `supabase-envoy` | passerelle API (Envoy) |
| `supabase-auth` | GoTrue (inscription, connexion) |
| `supabase-rest` | PostgREST |
| `realtime-dev.supabase-realtime` | temps réel |
| `supabase-storage` | fichiers et buckets |
| `supabase-edge-functions` | Stripe, Resend, IA |
| `supabase-studio` | administration (non exposé) |
| `supabase-meta` | métadonnées Studio |
| `lvqb-web` | nginx : app + proxy `/sb` |

### 3.3 Services retirés

| Service | Raison |
|---|---|
| `imgproxy` | image `ghcr.io/imgproxy/imgproxy:v4.0.25` introuvable ; transformations d'images non utilisées |
| `supavisor` | conflit de port 5432 avec un service du NAS ; pooler non nécessaire à l'app |

### 3.4 Application web

- Build Flutter release :
  ```bash
  flutter build web --release \
    --base-href / \
    --dart-define=SUPABASE_URL=https://laviequibouscule.i234.me/sb \
    --dart-define=SUPABASE_ANON_KEY=<SUPABASE_PUBLISHABLE_KEY>
  ```
- Copié dans `/volume1/docker/laviequibouscule/web`.
- Servi par `lvqb-web` avec en-têtes de sécurité, CSP, cache des assets et
  fallback SPA.

### 3.5 Base de données

- 60 migrations appliquées en deux temps :
  1. `20261201000000` → `20261202000000` (arrêt sur `storage.buckets`
     manquant) ;
  2. reprise à `20261202010000_storage.sql` → `20261252000000_email_i18n.sql`
     : **`MIGRATIONS SUITE OK`**.
- Extension `supabase_vault` créée avant les migrations.
- Réglages de production appliqués (`app_settings`) :
  - `app_base_url = https://laviequibouscule.i234.me`
  - `legacy_email_provider = resend`
  - `legacy_email_from = La vie qui bouscule <noreply@laviequibouscule.fr>`
  - `legacy_email_enabled = true`
  - `ai_enabled = false`
  - `premium_storage_bytes = 268435456000` (250 Go)

---

## 4. Tâches DSM à conserver

Toutes les tâches sont dans **Panneau de configuration → Planificateur de
tâches**, exécutées en **root**, et lancées à la main (sauf la sauvegarde).

### 4.1 `LVQB compose up`

```sh
mkdir -p /volume1/docker/laviequibouscule/supabase/volumes/db/data
cd /volume1/docker/laviequibouscule/supabase
docker compose up -d --remove-orphans > /volume1/docker/laviequibouscule/compose-up.log 2>&1
```

### 4.2 `LVQB migrations suite`

```sh
cd /volume1/docker/laviequibouscule
{
  for f in $(ls migrations/*.sql | sed -n '/20261202010000_storage.sql/,$p'); do
    echo "→ $f"
    docker exec -i supabase-db psql -U postgres -d postgres -v ON_ERROR_STOP=1 < "$f" || exit 1
  done
  echo "MIGRATIONS SUITE OK"
} > migrations-suite.log 2>&1
```

### 4.3 `LVQB production settings`

```sh
cd /volume1/docker/laviequibouscule
docker exec -i supabase-db psql -U postgres -d postgres \
  -v nas_host=laviequibouscule.i234.me \
  -v mail_from='La vie qui bouscule <noreply@laviequibouscule.fr>' \
  -f /dev/stdin < sql/production_settings.sql > production-settings.log 2>&1
```

### 4.4 `LVQB premium simple` (grant de test)

```sh
docker exec -i supabase-db psql -U postgres -d postgres << 'SQL' > /volume1/docker/laviequibouscule/premium-simple.log 2>&1
update public.profiles set is_admin = true
where id = '3d026ded-6446-4df1-acf1-3f40cc5d0c5e';

insert into public.subscriptions (user_id, status, plan, current_period_end)
values ('3d026ded-6446-4df1-acf1-3f40cc5d0c5e', 'active', 'premium',
        now() + interval '1 year')
on conflict (user_id) do update set
  status = 'active', plan = 'premium',
  current_period_end = excluded.current_period_end, updated_at = now();

select user_id, status, plan, current_period_end from public.subscriptions;
SQL
```

### 4.5 Tâches de diagnostic (optionnelles)

- `LVQB debug storage` : logs storage + schémas + tables.
- `LVQB debug crash` : `docker ps`, `docker inspect`, logs storage/realtime/db.
- `LVQB debug invitation` : invitations, utilisateurs, membres.

---

## 5. Incidents rencontrés et corrections

| Symptôme | Cause | Correction |
|---|---|---|
| SSH `Connection refused` sur le DDNS:922 | DDNS = IP publique ; 922 non redirigé ; pas de NAT loopback | Utiliser l'IP LAN `192.168.1.6` pour SSH/SCP |
| Container Manager : `stat /usr/syno/synoman/webapi/docker-compose.yml` | Chemin de projet non pris en compte par l'interface Projet | Contournement : `docker compose` via Planificateur de tâches |
| `No such image: ghcr.io/imgproxy/imgproxy:v4.0.25` | Image indisponible ; transformations non utilisées | Suppression du service `imgproxy` |
| `listen tcp4 0.0.0.0:5432: bind: address already in use` | Port 5432 déjà occupé sur le NAS | Suppression du service `supavisor` (pooler inutile) |
| `Bind mount failed: .../volumes/db/data does not exist` | Dossier de données PostgreSQL absent | `mkdir -p .../volumes/db/data` |
| `Unable to parse JWT_JWKS value to JSON` (storage) | JSON mangé par l'ancien Compose | Guillemets simples dans `.env` **et** suppression de `${JWT_JWKS:-{"keys":[]}}` |
| Realtime : `Jason.DecodeError ... 0x7D ("}")` | `}` en trop ajouté par la valeur par défaut Compose | Remplacer par `${JWT_JWKS}` |
| Migrations : `relation "storage.buckets" does not exist` | Schéma storage pas encore créé | Redémarrer `supabase-storage`, puis reprendre à `20261202010000_storage.sql` |
| `curl /sb/auth/v1/health` → `Unauthorized` | En-tête `apikey` absent | Normal ; l'app envoie la clé publique |

---

## 6. État actuel

### Ce qui fonctionne

- HTTPS public avec certificat Let's Encrypt.
- Proxy inverse Synology → nginx → application Flutter.
- Supabase auto-hébergé : Auth, REST, Storage, Realtime, Edge Functions.
- Inscription et connexion.
- Création du profil via le trigger `handle_new_user`.
- Compte propriétaire : `ludovic@laviequibouscule.i234.me`
  (profil `Lud972vic`), `is_admin = true`, Premium actif jusqu'au
  12 décembre 2027 (grant de test).
- Création de cercle et messages : à confirmer côté interface après le
  grant Premium.

### Ce qui reste à faire

1. **Invitation d'un compte gratuit** : bloquée par le trigger
   `premium_write_gate` sur `invitations` (voir §7). C'est le point à
   corriger avant de tester avec des amis.
2. **Resend** : clé API dans Vault, `ENABLE_EMAIL_AUTOCONFIRM=false`,
   redémarrage de `supabase-auth`.
3. **Stripe** : clés, prix, portail, webhook `/webhooks/stripe`,
   redémarrage de `functions`.
4. **TOTP admin** : obligatoire pour valider un acte de décès.
5. **Sauvegarde quotidienne** : `backup-nas.sh` + Planificateur de tâches.
6. **Juridique** : CGV, rétractation, DPIA, audit indépendant.

---

## 7. Point ouvert : invitation d'un compte gratuit

### Symptôme

Un invité avec un compte **gratuit** voit l'invitation, clique
**Rejoindre**, et l'app affiche **« Action impossible. Réessayez. »**.
L'invitation reste `pending`, aucun membre n'est ajouté.

### Cause

La RPC `accept_invitation` fait :

```sql
update public.invitations set status = 'accepted' ...
```

Or `invitations` porte le trigger `premium_write_gate`
(`20261230000000_premium_write_gate.sql`), qui exige un abonnement Premium
pour tout `INSERT`/`UPDATE`. L'invité est gratuit → exception
`Un abonnement Premium est requis pour cette action.` (42501), et la
transaction est annulée. L'app masque l'erreur réelle avec un message
générique.

C'est incohérent avec la règle « Gratuit = lecture, profil, invitation ».
Un invité gratuit devrait pouvoir accepter.

### Correctifs possibles (non appliqués)

1. Dans `accept_invitation` et `decline_invitation`, ajouter avant l'UPDATE :
   ```sql
   perform set_config('app.bypass_premium', 'on', true);
   ```
2. Retirer `invitations` de la liste du trigger.
3. Ajouter une exception dans le trigger : autoriser l'UPDATE d'une
   invitation `pending` dont l'e-mail correspond à `auth.jwt()->>'email'`
   et dont le statut passe à `accepted`/`revoked`.
4. Afficher le message d'erreur réel dans l'app au lieu de
   « Action impossible. Réessayez. ».

> Décision à enregistrer dans `Docs/MD/DECISIONS.md.md` avant
> implémentation.

---

## 8. Maintenance

### Redémarrer la stack

Planificateur de tâches → `LVQB compose up` → **Exécuter**.

### Voir l'état

Container Manager → **Conteneur**. Les services doivent être verts :
`supabase-db`, `supabase-envoy`, `supabase-auth`, `supabase-rest`,
`realtime-dev.supabase-realtime`, `supabase-storage`,
`supabase-edge-functions`, `supabase-studio`, `supabase-meta`, `lvqb-web`.

### Logs

```sh
cd /volume1/docker/laviequibouscule/supabase
docker compose logs --tail=200 api-gw auth rest storage functions
docker logs --tail=200 realtime-dev.supabase-realtime
```

### Mettre à jour l'application web

1. Rebuild sur Windows avec `deploy/nas/scripts/build-web.ps1`.
2. Uploader `web/` via File Station (ou `deploy-nas.ps1` si SSH est
   disponible).
3. Redémarrer `lvqb-web` (ou `docker compose up -d web`).

### Mettre à jour Supabase

- Récupérer une version figée avec
  `deploy/nas/scripts/fetch-supabase-docker.ps1`.
- Comparer les images, sauvegarder, puis `docker compose pull` et
  `docker compose up -d`.
- Ne jamais mettre à jour PostgreSQL sans sauvegarde.

### Sauvegarde

Le script `deploy/nas/scripts/backup-nas.sh` produit :

- `backups/db-<date>.dump` (pg_dump) ;
- `backups/storage-<date>.tar.gz` (fichiers Storage) ;
- `backups/env-<date>.bak` (secrets).

À planifier chaque nuit en root. Copier aussi `.env` **hors du NAS** :
sans `JWT_SECRET` ni `VAULT_ENC_KEY`, les sessions et les messages
différés chiffrés sont irrécupérables.

---

## 9. Sécurité

- Seul le **443** est exposé sur Internet. Le **80** sert à Let's Encrypt.
- **Ne jamais** rediriger 922, 5000, 5001, 5432, 6543, 8000 ou 8080.
- Le port 8080 est lié à `127.0.0.1` : seul le proxy inverse du NAS y accède.
- Le Studio Supabase n'est pas exposé : `/sb/` et les chemins inconnus
  renvoient 404. Accès par tunnel SSH si besoin.
- Activer la **2FA** sur le compte DSM, désactiver QuickConnect s'il n'est
  pas utilisé, fermer SSH après le déploiement.
- Le NAS est un **point unique de panne** : sauvegarde 3-2-1 et test de
  restauration trimestriel obligatoires.
- Le dossier `deploy/nas/lvqb-nas.zip` contient `.env` : ne pas le partager,
  le supprimer après usage.

---

## 10. Fichiers utiles du dépôt

| Fichier | Rôle |
|---|---|
| `Docs/OPS/NAS_SYNOLOGY.md` | Runbook complet de déploiement |
| `Docs/OPS/RECAP_DEPLOIEMENT_NAS.md` | Ce récapitulatif |
| `Docs/OPS/CREER_BUNDLE_LVQB_NAS.md` | Guide agent pour recréer le bundle `lvqb-nas` |
| `deploy/nas/docker-compose.app.yml` | Override Compose (web, secrets, stockage) |
| `deploy/nas/nginx/default.conf` | Nginx : app, `/sb`, webhooks, sécurité |
| `deploy/nas/env.production.example` | Variables à reporter dans `.env` |
| `deploy/nas/sql/production_settings.sql` | Réglages `app_settings` |
| `deploy/nas/scripts/build-web.ps1` | Build Flutter production |
| `deploy/nas/scripts/deploy-nas.ps1` | Envoi SSH/SCP (si disponible) |
| `deploy/nas/scripts/fetch-supabase-docker.ps1` | Récupère le dossier Docker figé |
| `deploy/nas/scripts/backup-nas.sh` | Sauvegarde quotidienne |

---

## 11. Résumé en une phrase

L'application et Supabase tournent sur le DS218+, derrière le DDNS
`laviequibouscule.i234.me` en HTTPS, avec un proxy inverse Synology vers
nginx et une base PostgreSQL auto-hébergée. L'inscription fonctionne ; il
reste à corriger l'acceptation d'invitation pour les comptes gratuits avant
de tester avec des amis.
