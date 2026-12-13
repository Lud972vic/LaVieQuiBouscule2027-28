# Déploiement sur NAS Synology DS218+

> **Décision liée :** D-84 — auto-hébergement sur NAS Synology (12 décembre 2026).
> Cette procédure remplace, pour l'application, l'hébergement Supabase Cloud
> prévu par D-15. La vitrine reste sur GitHub Pages jusqu'à son déménagement.
>
> Public : quelqu'un qui sait ouvrir DSM et taper des commandes, pas
> nécessairement un administrateur Linux. Chaque étape explique **pourquoi**
> avant de donner la commande.
>
> **Récapitulatif de la mise en ligne réelle (12 décembre 2026) :**
> `Docs/OPS/RECAP_DEPLOIEMENT_NAS.md` — valeurs du NAS, corrections
> rencontrées, état actuel et point ouvert sur les invitations.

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
L'app et l'API partagent la même origine (`https://laviequibouscule.i234.me`). Le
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
| Disque | ≥ 50 Go libres (images, données, sauvegardes) | Gestionnaire de stockage |
| DDNS | `laviequibouscule.i234.me` actif | Panneau de configuration → Accès externe → DDNS |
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

DSM → Panneau de configuration → Terminal & SNMP → **Activer le service SSH**
→ champ **Port** : `922` (ou `22` par défaut) → Appliquer.

Tester depuis Windows (adapter le port) :

```powershell
ssh -p 922 Lud972vic@IP-DU-NAS
```

> Le port SSH ne doit **jamais** être redirigé sur Internet. Il sert
> uniquement au LAN, au VPN ou à un tunnel SSH. Pour `scp`, le port se
> passe avec un `P` majuscule : `scp -P 922 ...`.
>
> **SSH/SCP avec l'IP LAN, pas le DDNS.** Le DDNS pointe vers l'IP
> publique de la box ; depuis chez soi, la Freebox ne renvoie pas toujours
> la connexion (pas de NAT loopback) et le port 922 n'est pas redirigé
> (volontaire). Le DDNS sert uniquement à l'application sur 443.

### 2.3 DDNS et certificat

Le DDNS est déjà en place : **`laviequibouscule.i234.me`**. Vérifier qu'il
pointe bien vers l'IP publique de la box :

```powershell
Resolve-DnsName laviequibouscule.i234.me
```

Comparer avec l'IP publique (`https://ifconfig.me`). Si elles diffèrent,
attendre la mise à jour DDNS ou la relancer dans DSM → Accès externe → DDNS.

#### Obtenir le certificat Let's Encrypt

Let's Encrypt doit pouvoir joindre le NAS sur le **port 80** pour vérifier
le domaine. Avant de lancer la demande :

1. Sur la box : rediriger **TCP 80 → NAS:80** (temporairement).
2. Sur DSM → Sécurité → Pare-feu : autoriser **80** depuis Internet.
3. Tester depuis l'extérieur (partage 4G, pas le Wi-Fi de la maison) :
   ```powershell
   Test-NetConnection laviequibouscule.i234.me -Port 80
   ```
   `TcpTestSucceeded : True` est indispensable.

Puis :

1. DSM → **Sécurité → Certificat → Ajouter**.
2. **Obtenir un certificat depuis Let's Encrypt**.
3. Nom de domaine : `laviequibouscule.i234.me`.
4. E-mail : ton adresse de contact.
5. Valider, puis attendre la fin de l'émission.

Si l'émission échoue :

- le port 80 n'est pas redirigé, ou le FAI le bloque ;
- le pare-feu DSM bloque 80 ;
- le DDNS ne pointe pas encore vers la bonne IP.

Une fois le certificat obtenu :

- DSM → Sécurité → Certificat → **Paramètres** → définir ce certificat
  par défaut pour `laviequibouscule.i234.me` ;
- il sera sélectionnable dans la règle de proxy inverse.

> Le renouvellement automatique de Let's Encrypt utilise aussi le port 80.
> Laisser la redirection 80 active, ou renouveler manuellement tous les
> 90 jours. Un port 80 ouvert ne sert qu'à la validation et peut rediriger
> vers HTTPS.

### 2.4 Proxy inverse

DSM 7.2 : **Panneau de configuration → Portail de connexion → Avancé →
Proxy inverse → Créer**.

Onglet **Général** :

| Champ | Valeur |
|---|---|
| Description | `La vie qui bouscule — web` |
| Source — protocole | HTTPS |
| Source — nom d'hôte | `laviequibouscule.i234.me` |
| Source — port | `443` |
| Destination — protocole | HTTP |
| Destination — nom d'hôte | `127.0.0.1` |
| Destination — port | `8080` |

Onglet **Paramètres personnalisés** :

- cocher **HTTP/2** ;
- cocher **HSTS** (seulement quand le certificat fonctionne) ;
- ne pas ajouter de règle pour `/sb` : nginx s'en occupe.

Onglet **Certificat** :

- sélectionner le certificat Let's Encrypt de
  `laviequibouscule.i234.me`.

Enregistrer.

> **502 Bad Gateway est normal à ce stade** : le conteneur `lvqb-web`
> n'existe pas encore. La règle sera opérationnelle après l'étape 5.
>
> Ne pas créer de seconde règle pour l'API : tout passe par `/sb` sur le
> même nom et le même port 443.
>
> Si tu vois la page de **Web Station** au lieu de l'application, désactive
> le site par défaut de Web Station sur 443 ou change son port : la règle
> de proxy inverse doit être la première à répondre pour ce nom d'hôte.
>
> Le proxy inverse Synology doit laisser passer les WebSockets. Si le temps
> réel ne se connecte pas, voir la section 9 (dépannage).

### 2.5 Pare-feu et box

Deux couches : la box (NAT) et le pare-feu DSM.

#### Box / routeur

- Réserver l'IP du NAS dans la box (bail DHCP statique) : sinon les
  redirections 80/443 cassent au prochain redémarrage.
- Rediriger **TCP 443 → NAS:443** : obligatoire.
- Rediriger **TCP 80 → NAS:80** : pour Let's Encrypt et son renouvellement.
- **Ne pas** rediriger 922, 5000, 5001, 5432, 6543, 8000, 8080.
- Désactiver l'UPnP si tu n'en as pas besoin (évite les ouvertures
  accidentelles).
- Si la box a un pare-feu, l'entrant se limite à 80 et 443.

#### Freebox (Free)

1. **Vérifier l'IPv4 full-stack** (indispensable) : Espace Abonné →
   Ma Freebox. En zone ZMD, Free partage une IPv4 entre quatre abonnés et
   n'attribue qu'une plage de ports (0-16383, 16384-32767, 32768-49151 ou
   49152-65535). Si 80 et 443 ne sont pas dans ta plage, demande
   **« une adresse IPv4 fixe full-stack »** (gratuit), puis redémarre
   physiquement la Freebox. Sans cela, les redirections 80/443 ne
   recevront jamais rien.
2. **Réserver l'IP du NAS** : Freebox OS → Paramètres de la Freebox →
   Mode avancé → DHCP → Baux DHCP permanents (associer l'adresse MAC du
   NAS à une IP fixe).
3. **Rediriger 80** : Freebox OS → Paramètres de la Freebox → Mode
   avancé → **Gestion des ports** → **Redirection de ports** →
   **Ajouter une redirection** :
   - IP de destination : IP du NAS
   - IP source : Toutes
   - Protocole : TCP
   - Port de début : 80 — Port de fin : 80 — Port de destination : 80
   - Commentaire : `Let's Encrypt`
   - Sauvegarder, puis **Appliquer**.
4. **Rediriger 443** : même procédure avec 443 / 443 / 443 et le
   commentaire `La vie qui bouscule`.
5. **Conflits Freebox** : désactiver l'**accès distant Freebox OS** et le
   **serveur web** de la Freebox s'ils occupent déjà 80/443. Désactiver
   l'UPnP si tu n'en as pas besoin. Ne pas utiliser le DMZ.
6. **Tester depuis la 4G** : `Test-NetConnection
   laviequibouscule.i234.me -Port 80` puis `-Port 443`.

#### Pare-feu DSM

DSM → **Sécurité → Pare-feu → Modifier les règles**.

> Garde une session DSM ouverte pendant la modification : une règle trop
> stricte peut te bloquer. En cas de doute, garde le pare-feu DSM
> désactivé et repose-toi sur la box (seuls 80/443 sont redirigés).

Ordre conseillé (la première règle qui correspond gagne) :

| # | Action | Port | Source |
|---|---|---|---|
| 1 | Autoriser | TCP 443 | Toutes |
| 2 | Autoriser | TCP 80 | Toutes |
| 3 | Autoriser | TCP 922 | Réseau local uniquement |
| 4 | Autoriser | TCP 5000-5001 | Réseau local uniquement |
| 5 | Refuser | TCP 5432, 6543, 8000, 8080 | Toutes |
| 6 | Politique par défaut | — | Refuser (ou Autoriser LAN, Refuser WAN) |

Appliquer.

#### Vérifications

Depuis l'extérieur (partage 4G, pas le Wi-Fi de la maison) :

```powershell
Test-NetConnection laviequibouscule.i234.me -Port 443   # True
Test-NetConnection laviequibouscule.i234.me -Port 80    # True (certificat)
Test-NetConnection laviequibouscule.i234.me -Port 922   # False (sauf VPN)
Test-NetConnection laviequibouscule.i234.me -Port 5432  # False
```

Depuis le LAN :

```powershell
Test-NetConnection 192.168.1.XX -Port 922    # True
Test-NetConnection 192.168.1.XX -Port 8080   # False (lié à 127.0.0.1)
```

Le port 8080 doit être refusé depuis le LAN : seul le proxy inverse du NAS
y accède, via `localhost`. C'est volontaire.

Enfin, vérifier le certificat :

```powershell
curl.exe -I https://laviequibouscule.i234.me
```

- `502 Bad Gateway` : le proxy fonctionne, mais `lvqb-web` n'est pas encore
  démarré (normal avant l'étape 5).
- `200` : l'application est en ligne.
- Erreur de certificat : la règle n'utilise pas le bon certificat.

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
scp -P 922 -r deploy/nas/supabase Lud972vic@IP-DU-NAS:/volume1/docker/laviequibouscule/
```

> Ne relancer cette copie que si le dossier distant n'existe pas encore :
> sinon `scp` créerait `supabase/supabase`. Pour les mises à jour, utiliser
> `deploy-nas.ps1` (qui n'envoie que l'app, nginx, SQL et fonctions).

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
- Si Docker exige `sudo` :
  ```bash
  sudo sh utils/add-new-auth-keys.sh --update-env
  sudo chown "$USER" .env .env.old
  ```
  (pour pouvoir éditer `.env` ensuite).

**Sauvegarder `.env` immédiatement** dans un gestionnaire de mots de passe.
Sans `JWT_SECRET` ni `VAULT_ENC_KEY`, les sessions et les messages différés
chiffrés sont irrécupérables.

### 3.3 Configurer `.env`

Le script `configure-env.sh` règle les valeurs non secrètes (URLs, ports,
chemins) sans toucher aux secrets générés. L'envoyer sur le NAS :

```powershell
scp -P 922 deploy/nas/scripts/configure-env.sh `
  Lud972vic@IP-DU-NAS:/volume1/docker/laviequibouscule/scripts/
```

Puis, sur le NAS :

```bash
cd /volume1/docker/laviequibouscule/supabase
NAS_HOST=laviequibouscule.i234.me sh ../scripts/configure-env.sh
```

Il reste à éditer **à la main** dans `.env` (`vi .env`) :

```dotenv
DASHBOARD_USERNAME=admin
DASHBOARD_PASSWORD=<mot de passe long>

JWT_EXPIRY=3600
DISABLE_SIGNUP=false
ENABLE_EMAIL_SIGNUP=true
# true uniquement pour un premier test sans Resend
ENABLE_EMAIL_AUTOCONFIRM=false

SMTP_ADMIN_EMAIL=noreply@laviequibouscule.fr
SMTP_HOST=smtp.resend.com
SMTP_PORT=587
SMTP_USER=resend
SMTP_PASS=re_...
SMTP_SENDER_NAME=La vie qui bouscule

FUNCTIONS_MEMORY_LIMIT=1g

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
>
> La liste complète des variables est dans
> `deploy/nas/env.production.example`.

### 3.4 Copier les Edge Functions

Depuis Windows, envoyer **uniquement les dossiers de fonctions** (jamais
`supabase/functions/.env`, qui contient les secrets locaux) :

```powershell
scp -P 922 -r `
  supabase/functions/admin-stripe-sync `
  supabase/functions/ai-assistant `
  supabase/functions/ai-document-text `
  supabase/functions/ai-health `
  supabase/functions/ai-speak `
  supabase/functions/ai-transcribe `
  supabase/functions/cancel-subscription `
  supabase/functions/create-checkout-session `
  supabase/functions/create-portal-session `
  supabase/functions/resend-webhook `
  supabase/functions/stripe-webhook `
  Lud972vic@IP-DU-NAS:/volume1/docker/laviequibouscule/functions/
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

> Les mises à jour suivantes passent par `deploy-nas.ps1`, qui exclut
> automatiquement `.env` et copie les fonctions au bon endroit.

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
sudo docker compose version   # doit afficher v2.x
sudo docker compose ps
sudo docker compose logs -f db auth rest storage api-gw
```

> Si `docker compose` n'existe pas (ancien paquet Docker), mettre à jour
> Container Manager / DSM. Le fichier utilise la clé `name:` et les
> `depends_on` conditionnels, non supportés par l'ancien `docker-compose` v1.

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
ssh -p 922 -L 5433:127.0.0.1:5432 Lud972vic@IP-DU-NAS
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
  -SupabaseUrl "https://laviequibouscule.i234.me/sb" `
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
  -NasHost IP-DU-NAS -NasUser Lud972vic -SshPort 922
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
curl -I https://laviequibouscule.i234.me/
curl -s https://laviequibouscule.i234.me/sb/auth/v1/health
curl -s https://laviequibouscule.i234.me/healthz
```

Attendu : `200` pour l'app, `{"name":"GoTrue",...}` pour l'auth.

### 5.5 Servir la vitrine sous `/vitrine/` (optionnel)

La vitrine peut rester sur GitHub Pages. Pour la servir depuis le NAS :

```powershell
cd landing
$env:BASE_PATH = "/vitrine/"
$env:SITE_URL = "https://laviequibouscule.i234.me"
npm ci
npm run build
scp -P 922 -r dist/* Lud972vic@IP-DU-NAS:/volume1/docker/laviequibouscule/web/vitrine/
```

Le `try_files` de nginx sert alors `https://laviequibouscule.i234.me/vitrine/`.

---

## 6. Réglages de production en base

### 6.1 Réglages applicatifs

Le plus simple est d'exécuter le fichier **sur le NAS**, sans installer
`psql` sur Windows :

```bash
cd /volume1/docker/laviequibouscule
sudo docker exec -i supabase-db psql -U postgres -d postgres \
  -v nas_host=laviequibouscule.i234.me \
  -v mail_from='La vie qui bouscule <noreply@laviequibouscule.fr>' \
  -f /dev/stdin < sql/production_settings.sql
```

Variante depuis Windows (si `psql` est installé), via le tunnel SSH :

```powershell
psql "postgresql://postgres:MOT_DE_PASSE@127.0.0.1:5433/postgres" `
  -v nas_host=laviequibouscule.i234.me `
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
https://laviequibouscule.i234.me/webhooks/stripe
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
https://laviequibouscule.i234.me/webhooks/resend
```

Copier le secret dans `RESEND_WEBHOOK_SECRET`, puis redémarrer `functions`.
Vérifier le domaine d'envoi avant l'ouverture des comptes.

---

## 7. Sauvegardes

Copier `deploy/nas/scripts/backup-nas.sh` sur le NAS :

```powershell
scp -P 922 deploy/nas/scripts/backup-nas.sh Lud972vic@IP-DU-NAS:/volume1/docker/laviequibouscule/scripts/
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
powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/deploy-nas.ps1 -NasHost ... -NasUser Lud972vic -SshPort 922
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
| `db push` refuse | port/tunnel | Vérifier `ssh -p 922 -L` et `POSTGRES_PASSWORD` |
| `storage` unhealthy | `imgproxy` arrêté | `docker compose ps`, logs |
| Certificat invalide | règle proxy sans certificat | Réassigner Let's Encrypt |
| Conteneur OOM | RAM insuffisante | `docker stats`, réduire `FUNCTIONS_MEMORY_LIMIT` |
| SSH « Connection refused » sur 922 | SSH désactivé, port resté 22, pare-feu, ou DDNS sans NAT loopback | Tester l'IP LAN, vérifier Terminal & SNMP et le pare-feu |

### SSH : « Connection refused » sur le port 922

1. **Tester l'IP LAN** plutôt que le DDNS (pas de NAT loopback sur
   beaucoup de box) :
   ```powershell
   ssh -p 922 Lud972vic@192.168.1.XX
   Test-NetConnection 192.168.1.XX -Port 922
   Test-NetConnection 192.168.1.XX -Port 22
   ```
2. **DSM → Terminal & SNMP** : service SSH activé, champ Port = `922`,
   puis Appliquer.
3. **DSM → Sécurité → Pare-feu** : autoriser 922 depuis le réseau local.
   Vérifier aussi le blocage automatique.
4. **Depuis Internet** : ne pas rediriger 922 sur la box. Utiliser le LAN,
   un VPN Synology ou Tailscale. Seul 443 doit être exposé.

Commandes utiles :

```bash
cd /volume1/docker/laviequibouscule/supabase
sudo docker compose ps
sudo docker compose logs --tail=200 api-gw auth storage functions
sudo docker stats --no-stream
```

> **Temps réel :** le proxy inverse Synology doit laisser passer les
> en-têtes `Upgrade` / `Connection`. Pour isoler un problème, tester
> d'abord nginx via un tunnel SSH (le port 8080 est lié à 127.0.0.1) :
>
> ```powershell
> ssh -p 922 -L 8080:127.0.0.1:8080 Lud972vic@IP-DU-NAS
> ```
>
> puis ouvrir `http://localhost:8080`. Si le WebSocket fonctionne en
> tunnel mais pas via `https://laviequibouscule.i234.me`, le proxy Synology est
> en cause ; sinon, vérifier la configuration nginx `/sb/`.

### Accéder à Studio sans l'exposer

```powershell
ssh -p 922 -L 8001:127.0.0.1:8000 Lud972vic@IP-DU-NAS
```

Puis ouvrir `http://localhost:8001/` et se connecter avec
`DASHBOARD_USERNAME` / `DASHBOARD_PASSWORD`.

---

## 10. Recette minimale après déploiement

- [ ] `https://laviequibouscule.i234.me` affiche l'écran de connexion.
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
- **Sécuriser DSM** : 2FA sur le compte administrateur, désactiver
  QuickConnect s'il n'est pas utilisé, fermer SSH après le déploiement.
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
