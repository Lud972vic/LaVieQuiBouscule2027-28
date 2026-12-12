# Déploiement sur NAS Synology DS218+

> **Décision liée :** D-84 — auto-hébergement sur NAS Synology (12 décembre 2026).
> Cette procédure remplace, pour l'application, l'hébergement Supabase Cloud
> prévu par D-15. La vitrine reste sur GitHub Pages jusqu'à son déménagement.
>
> Public : quelqu'un qui sait ouvrir DSM et taper des commandes, pas
> nécessairement un administrateur Linux. Chaque étape explique **pourquoi**
> avant de donner la commande.

---

## 1. Architecture cible

```
Internet
   │  HTTPS 443 uniquement
   ▼
Box / routeur  ── redirection 443 → NAS
   ▼
Synology DSM  ── reverse proxy + certificat Let's Encrypt
   ▼
127.0.0.1:8080  (conteneur lvqb-web, nginx)
   ├── /                 → build Flutter web (web/)
   ├── /sb/...           → api-gw:8000 (Auth, REST, Storage, Realtime)
   └── /webhooks/...     → functions:9000 (Stripe, Resend)
                              │
                              ▼
                    Supabase auto-hébergé (Docker)
                    db · api-gw · auth · rest · realtime
                    storage · imgproxy · functions · studio · pooler
```

**Pourquoi un seul domaine et un seul port ?**
L'app et l'API partagent la même origine (`https://NAS.synology.me`). Le
navigateur ne voit aucun CORS, les cookies et les WebSockets fonctionnent,
et il n'y a qu'un certificat à gérer. Le préfixe `/sb` est retiré par nginx
avant d'atteindre Supabase.

**Ce qui n'est pas sur le NAS :**
- la vitrine Astro (GitHub Pages, en attendant un hébergeur européen) ;
- Resend (e-mails sortants) et Stripe (paiements) : services externes ;
- les sauvegardes hors site (disque externe, Hyper Backup, autre NAS).

---

## 2. Prérequis

| Élément | Valeur attendue | Vérification |
|---|---|---|
| Modèle | DS218+ (x86_64, 2 cœurs) | — |
| RAM | **10 Go** (2 + 8 Go) | DSM → Info centre |
| DSM | 7.2 ou plus récent | Panneau de configuration → Mise à jour |
| Docker | Container Manager installé | Centre de paquets |
| DDNS | `NAS.synology.me` actif | Panneau de configuration → Accès externe → DDNS |
| Certificat | Let's Encrypt pour ce nom | Sécurité → Certificat |
| SSH | activé | Terminal & SNMP |
| Domaine e-mail | vérifié dans Resend | Resend → Domains |
| Stripe | compte + prix + webhook | Dashboard Stripe |

> **RAM :** la stack Supabase complète demande 4 Go minimum, 8 Go
> recommandés. Avec 10 Go, elle tient, mais le CPU reste modeste : c'est
> dimensionné pour une famille, pas pour des milliers d'utilisateurs
> simultanés. Les 250 Go de stockage Premium supposent un volume dédié.

### 2.1 Créer l'arborescence

Dans File Station, créer le dossier partagé `docker` (s'il n'existe pas),
puis :

```
/volume1/docker/laviequibouscule/
├── supabase/            ← dossier docker/ officiel de Supabase
├── web/                 ← build Flutter (envoyé par deploy-nas.ps1)
├── nginx/default.conf   ← envoyé par deploy-nas.ps1
├── sql/                 ← scripts de production
├── scripts/             ← backup-nas.sh
├── backups/             ← dumps et archives
└── docker-compose.app.yml
```

Les droits doivent permettre au compte SSH (membre du groupe
`administrators`) de lire/écrire. Docker exige `sudo`.

### 2.2 Activer SSH

DSM → Panneau de configuration → Terminal & SNMP → **Activer le service SSH**.
Tester depuis Windows :

```powershell
ssh admin@NAS.synology.me
```

### 2.3 DDNS et certificat

1. Panneau de configuration → Accès externe → DDNS → Ajouter →
   Fournisseur **Synology** → nom `NAS` → domaine `synology.me`.
2. Sécurité → Certificat → Ajouter → **Obtenir un certificat depuis
   Let's Encrypt** → domaine `NAS.synology.me` → utiliser comme certificat
   par défaut.

Le certificat couvre `NAS.synology.me`, quel que soit le port. C'est pour
cela que l'API peut vivre sous `/sb` sur le même nom.

### 2.4 Proxy inverse

Panneau de configuration → Portail de connexion → Avancé → **Proxy inverse**
→ Créer :

| Champ | Valeur |
|---|---|
| Source — protocole | HTTPS |
| Source — nom d'hôte | `NAS.synology.me` |
| Source — port | `443` |
| Destination — protocole | HTTP |
| Destination — nom d'hôte | `localhost` |
| Destination — port | `8080` |

Onglet **Paramètres personnalisés** : activer HTTP/2 et HSTS.
Onglet **Certificat** : sélectionner le certificat Let's Encrypt.

> Ne pas créer de seconde règle pour l'API : tout passe par `/sb`.

### 2.5 Pare-feu et box

- Sur la box : rediriger **uniquement 443** vers le NAS.
- Sur DSM → Sécurité → Pare-feu : autoriser 443 depuis Internet ;
  **refuser** 5432, 6543, 8000 et 8080 depuis WAN.
- Ne jamais exposer PostgreSQL (5432/6543) : il contient toutes les données.

---

## 3. Installer Supabase auto-hébergé

### 3.1 Récupérer le dossier officiel (sur Windows)

Le dépôt Supabase est un monorepo. Le script fait un clone « sparse » et ne
garde que `docker/`, à une version figée :

```powershell
powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/fetch-supabase-docker.ps1
```

Puis envoyer le dossier sur le NAS :

```powershell
scp -r deploy/nas/supabase admin@NAS.synology.me:/volume1/docker/laviequibouscule/
```

> La version est figée par le commit `d65dacdb…` (30 novembre 2026).
> Ne pas prendre `master` au hasard : une mise à jour non testée peut
> changer les images ou le gateway.

### 3.2 Générer les secrets (sur le NAS)

```bash
cd /volume1/docker/laviequibouscule/supabase
cp .env.example .env
sh utils/generate-keys.sh --update-env
sh utils/add-new-auth-keys.sh --update-env
```

- `generate-keys.sh` crée `POSTGRES_PASSWORD`, `JWT_SECRET`, `ANON_KEY`,
  `SERVICE_ROLE_KEY`, `VAULT_ENC_KEY`, etc.
- `add-new-auth-keys.sh` crée la paire ES256 et les clés opaques
  `SUPABASE_PUBLISHABLE_KEY` / `SUPABASE_SECRET_KEY`.
- Le second script utilise Node ou Docker ; sur le NAS il télécharge
  `node:26-alpine` la première fois.

**Sauvegarder `.env` immédiatement** dans un gestionnaire de mots de passe.
Sans `JWT_SECRET` ni `VAULT_ENC_KEY`, les sessions et les messages différés
chiffrés sont irrécupérables.

### 3.3 Configurer `.env`

Ouvrir `supabase/.env` (File Station → clic droit → Modifier, ou `vi`) et
reporter les valeurs de `deploy/nas/env.production.example`. Les lignes
essentielles :

```dotenv
LVQB_ROOT=/volume1/docker/laviequibouscule

SUPABASE_PUBLIC_URL=https://NAS.synology.me/sb
API_EXTERNAL_URL=https://NAS.synology.me/sb/auth/v1
SITE_URL=https://NAS.synology.me
ADDITIONAL_REDIRECT_URLS=https://NAS.synology.me/*

API_GW_HTTP_PORT=127.0.0.1:8000
POSTGRES_PORT=5432
POOLER_PROXY_PORT_TRANSACTION=6543
POSTGRES_HOST=db
POSTGRES_DB=postgres
POOLER_TENANT_ID=laviequibouscule

DASHBOARD_USERNAME=admin
DASHBOARD_PASSWORD=<mot de passe long>

JWT_EXPIRY=3600
DISABLE_SIGNUP=false
ENABLE_EMAIL_SIGNUP=true
ENABLE_EMAIL_AUTOCONFIRM=false

SMTP_ADMIN_EMAIL=noreply@laviequibouscule.fr
SMTP_HOST=smtp.resend.com
SMTP_PORT=587
SMTP_USER=resend
SMTP_PASS=re_...
SMTP_SENDER_NAME=La vie qui bouscule

FUNCTIONS_VERIFY_JWT=false
FUNCTIONS_MEMORY_LIMIT=1g

APP_URL=https://NAS.synology.me
STRIPE_SECRET_KEY=sk_live_...
STRIPE_PRICE_ID=price_...
STRIPE_WEBHOOK_SECRET=whsec_...
STRIPE_PORTAL_CONFIGURATION_ID=bpc_...
COMMITMENT_MONTHS=12
TRIAL_DAYS=15
RESEND_WEBHOOK_SECRET=whsec_...
```

> `ENABLE_EMAIL_AUTOCONFIRM=true` permet de tester sans SMTP, mais crée des
> comptes non vérifiés : à remettre à `false` avant toute ouverture réelle.

### 3.4 Copier les Edge Functions

Depuis Windows :

```powershell
scp -r supabase/functions admin@NAS.synology.me:/volume1/docker/laviequibouscule/
```

Sur le NAS :

```bash
cd /volume1/docker/laviequibouscule
mkdir -p supabase/volumes/functions
cp -r functions/. supabase/volumes/functions/
ls supabase/volumes/functions
```

On doit voir `main`, `hello`, `stripe-webhook`, `resend-webhook`,
`create-checkout-session`, etc. Le routeur `main` du dossier officiel
découvre les fonctions par leur nom de dossier.

### 3.5 Démarrer la stack

```bash
cd /volume1/docker/laviequibouscule/supabase
sudo docker compose -f docker-compose.yml \
                    -f /volume1/docker/laviequibouscule/docker-compose.app.yml \
                    up -d
```

Premier démarrage : plusieurs minutes (téléchargement des images, init de
PostgreSQL). Suivre l'état :

```bash
sudo docker compose ps
sudo docker compose logs -f db auth rest storage api-gw
```

Attendre que `supabase-db`, `supabase-auth`, `supabase-rest`,
`supabase-storage` et `supabase-envoy` soient **healthy**.

> Le conteneur `lvqb-web` peut rester en erreur tant que `web/` est vide :
> c'est normal avant l'étape 4.

---

## 4. Appliquer les migrations

Les migrations vivent dans le dépôt, pas dans le dossier Docker. On les
applique avec la CLI Supabase, à travers un tunnel SSH (PostgreSQL n'est pas
exposé sur Internet).

### 4.1 Ouvrir le tunnel (Windows)

```powershell
ssh -L 5433:127.0.0.1:5432 admin@NAS.synology.me
```

Laisser ce terminal ouvert. `127.0.0.1:5433` sur le PC pointe vers le
Supavisor du NAS.

### 4.2 Pousser les migrations (second terminal)

```powershell
supabase db push `
  --db-url "postgresql://postgres:MOT_DE_PASSE@127.0.0.1:5433/postgres" `
  --skip-vault
```

- `MOT_DE_PASSE` = `POSTGRES_PASSWORD` dans `supabase/.env`.
- `--skip-vault` évite d'écraser les secrets Vault avec la config locale.
- La CLI crée `supabase_migrations.schema_migrations` et applique les
  60 migrations dans l'ordre.

Vérifier :

```bash
sudo docker exec -it supabase-db psql -U postgres -d postgres -c "\dt public.*"
sudo docker exec -it supabase-db psql -U postgres -d postgres -c "select count(*) from public.profiles;"
```

> **Si `db push` refuse** (base non reconnue comme projet Supabase), la
> solution de repli est d'exécuter les fichiers un par un :
>
> ```bash
> cd /volume1/docker/laviequibouscule
> for f in migrations/*.sql; do
>   echo "→ $f"
>   sudo docker exec -i supabase-db psql -U postgres -d postgres \
>        -v ON_ERROR_STOP=1 < "$f" || break
> done
> ```
>
> Il faut alors copier `supabase/migrations` sur le NAS au préalable.

---

## 5. Construire et publier l'application web

### 5.1 Construire (Windows)

```powershell
powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/build-web.ps1 `
  -SupabaseUrl "https://NAS.synology.me/sb" `
  -SupabaseAnonKey "sb_publishable_..." `
  -StripePublishableKey "pk_live_..."
```

- `SupabaseAnonKey` = `SUPABASE_PUBLISHABLE_KEY` dans `supabase/.env`.
  Jamais `SUPABASE_SECRET_KEY` ni `SERVICE_ROLE_KEY`.
- Le script refuse toute clé qui ressemble à un secret.
- Le résultat est copié dans `deploy/nas/web`.

### 5.2 Envoyer sur le NAS

```powershell
powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/deploy-nas.ps1 `
  -NasHost NAS.synology.me -NasUser admin
```

Le script envoie `web/`, `nginx/`, `docker-compose.app.yml`, `sql/` et les
Edge Functions (sans `.env`). Il ne redémarre pas les conteneurs par défaut.

### 5.3 Redémarrer le conteneur web

Container Manager → Conteneur `lvqb-web` → Action → **Redémarrer**.

Ou en SSH :

```bash
cd /volume1/docker/laviequibouscule/supabase
sudo docker compose -f docker-compose.yml \
                    -f /volume1/docker/laviequibouscule/docker-compose.app.yml \
                    up -d web
```

### 5.4 Vérifier

```bash
curl -I https://NAS.synology.me/
curl -s https://NAS.synology.me/sb/auth/v1/health
curl -s https://NAS.synology.me/healthz
```

Attendu : `200` pour l'app, `{"name":"GoTrue",...}` pour l'auth.

---

## 6. Réglages de production en base

### 6.1 Réglages applicatifs

Le plus simple est d'exécuter le fichier **sur le NAS**, sans installer
`psql` sur Windows :

```bash
cd /volume1/docker/laviequibouscule
sudo docker exec -i supabase-db psql -U postgres -d postgres \
  -v nas_host=NAS.synology.me \
  -v mail_from='La vie qui bouscule <noreply@laviequibouscule.fr>' \
  -f /dev/stdin < sql/production_settings.sql
```

Variante depuis Windows (si `psql` est installé), via le tunnel SSH :

```powershell
psql "postgresql://postgres:MOT_DE_PASSE@127.0.0.1:5433/postgres" `
  -v nas_host=NAS.synology.me `
  -v mail_from="La vie qui bouscule <noreply@laviequibouscule.fr>" `
  -f deploy/nas/sql/production_settings.sql
```

Cela règle `app_base_url`, `legacy_email_provider=resend`,
`legacy_email_from`, `legacy_email_enabled=true` et `ai_enabled=false`.

### 6.2 Clé Resend dans Vault

```bash
sudo docker exec -i supabase-db psql -U postgres -d postgres -c \
  "select vault.create_secret('re_...', 'resend_api_key', 'Clé Resend production');"
```

Sans cette clé, les e-mails Resend sont silencieusement ignorés.

### 6.3 Premier administrateur

Créer le compte dans l'application, puis :

```bash
sudo docker exec -i supabase-db psql -U postgres -d postgres -c \
  "update public.profiles set is_admin = true where id = (select id from auth.users where email = 'ADMIN@EXEMPLE.FR');"
```

`is_admin` ouvre la revue des actes de décès et le journal d'audit. Ne
jamais l'attribuer à un propriétaire qui pourrait traiter son propre dossier.

### 6.4 Stripe

Dashboard Stripe → Developers → Webhooks → Ajouter un endpoint :

```
https://NAS.synology.me/webhooks/stripe
```

Événements : `checkout.session.completed`,
`customer.subscription.created`, `customer.subscription.updated`,
`customer.subscription.deleted`, `invoice.payment_failed`.

Copier le `whsec_...` dans `STRIPE_WEBHOOK_SECRET` (`.env`), puis :

```bash
cd /volume1/docker/laviequibouscule/supabase
sudo docker compose -f docker-compose.yml \
                    -f /volume1/docker/laviequibouscule/docker-compose.app.yml \
                    up -d functions
```

> Le webhook passe par `/webhooks/stripe`, pas par `/sb/functions/v1/...` :
> il n'a pas besoin d'apikey et la signature Stripe le protège.

### 6.5 Resend

Dashboard Resend → Webhooks → ajouter :

```
https://NAS.synology.me/webhooks/resend
```

Copier le secret dans `RESEND_WEBHOOK_SECRET`, puis redémarrer `functions`.
Vérifier le domaine d'envoi avant l'ouverture des comptes.

---

## 7. Sauvegardes

Copier `deploy/nas/scripts/backup-nas.sh` sur le NAS :

```powershell
scp deploy/nas/scripts/backup-nas.sh admin@NAS.synology.me:/volume1/docker/laviequibouscule/scripts/
```

Sur le NAS :

```bash
chmod +x /volume1/docker/laviequibouscule/scripts/backup-nas.sh
```

DSM → Planificateur de tâches → Créer → Script utilisateur, en **root**,
tous les jours à 03:30 :

```
/volume1/docker/laviequibouscule/scripts/backup-nas.sh
```

Le script produit :

- `backups/db-<date>.dump` : `pg_dump` compressé ;
- `backups/storage-<date>.tar.gz` : photos, vidéos, pièces jointes ;
- `backups/env-<date>.bak` : secrets (à déplacer hors du NAS !).

Conservation : 14 jours par défaut (`KEEP_DAYS`).

> **Règle 3-2-1 :** une copie sur le NAS, une copie sur un disque externe
> ou un second NAS, une copie hors site. Tester une restauration au moins
> une fois par trimestre.

---

## 8. Mise à jour

### 8.1 Application seule

```powershell
powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/build-web.ps1 -SupabaseUrl ... -SupabaseAnonKey ...
powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/deploy-nas.ps1 -NasHost ... -NasUser ...
```

Puis redémarrer `lvqb-web`.

### 8.2 Migrations

```powershell
supabase db push --db-url "postgresql://postgres:...@127.0.0.1:5433/postgres" --skip-vault
```

### 8.3 Images Supabase

Ne pas modifier `docker-compose.yml` à la main. Récupérer une version
figée avec `fetch-supabase-docker.ps1`, comparer les images, puis :

```bash
cd /volume1/docker/laviequibouscule/supabase
sudo docker compose pull
sudo docker compose up -d
```

Sauvegarder **avant** toute montée de version majeure (PostgreSQL).

---

## 9. Dépannage

| Symptôme | Cause probable | Action |
|---|---|---|
| Page blanche | `web/` vide ou mauvais `base href` | Vérifier `lvqb-web` et `curl -I /` |
| `401` sur l'app | clé anon incorrecte | Rebuild avec `SUPABASE_PUBLISHABLE_KEY` |
| `CORS` | requête hors `/sb` | Vérifier `SUPABASE_URL=.../sb` |
| WebSocket fermé | proxy ne passe pas `Upgrade` | Vérifier la config nginx `/sb/` |
| E-mails absents | Resend non configuré | Vault + `legacy_email_provider` |
| `db push` refuse | port/tunnel | Vérifier `ssh -L` et `POSTGRES_PASSWORD` |
| `storage` unhealthy | `imgproxy` arrêté | `docker compose ps`, logs |
| Certificat invalide | règle proxy sans certificat | Réassigner Let's Encrypt |
| Conteneur OOM | RAM insuffisante | `docker stats`, réduire `FUNCTIONS_MEMORY_LIMIT` |

Commandes utiles :

```bash
cd /volume1/docker/laviequibouscule/supabase
sudo docker compose ps
sudo docker compose logs --tail=200 api-gw auth storage functions
sudo docker stats --no-stream
```

### Accéder à Studio sans l'exposer

```powershell
ssh -L 8001:127.0.0.1:8000 admin@NAS.synology.me
```

Puis ouvrir `http://localhost:8001/` et se connecter avec
`DASHBOARD_USERNAME` / `DASHBOARD_PASSWORD`.

---

## 10. Recette minimale après déploiement

- [ ] `https://NAS.synology.me` affiche l'écran de connexion.
- [ ] Création de compte + e-mail de confirmation reçu.
- [ ] Connexion, création d'un cercle, invitation d'un second compte.
- [ ] Envoi d'un message texte, d'une photo et d'un vocal (micro HTTPS).
- [ ] Document Quill créé et partagé dans le chat.
- [ ] Album photo + favori + commentaire.
- [ ] Message différé chiffré créé, relu après reconnexion.
- [ ] Libération à date fixe testée avec une date proche.
- [ ] Export ZIP d'un album.
- [ ] Stripe Checkout en test, webhook reçu, statut Premium en base.
- [ ] E-mail Resend reçu (puis vérifier `/admin/emails`).
- [ ] Sauvegarde manuelle : dump + storage, restauration sur une base vide.
- [ ] Redémarrage du NAS : les conteneurs remontent seuls.

> Les outils de démonstration (`demo_seed` / `demo_purge`) ne s'affichent
> pas en production : `AppConfig.isLocalDev` est faux.

---

## 11. Points de vigilance

- **Ne jamais** exposer 5432, 6543, 8000 ou 8080 sur Internet.
- **Ne jamais** committer `supabase/.env` ni `functions/.env`.
- **Ne jamais** mettre la clé `service_role` dans le build Flutter.
- Le NAS est un point unique de panne : sauvegardes hors site obligatoires.
- Le CPU 2 cœurs limite les exports ZIP et les transcodages : éviter les
  vidéos 4K et les exports simultanés.
- LM Studio n'est pas sur le NAS : `ai_enabled=false` tant qu'un serveur
  local n'est pas joignable. Pour l'activer, pointer `lmstudio_url` vers
  l'IP LAN du poste qui l'héberge, puis redémarrer `functions`.
- La validation juridique des CGV et le droit de rétractation restent
  bloquants avant toute ouverture commerciale (voir
  `Docs/AVANT_MISE_EN_PRODUCTION.md`).
