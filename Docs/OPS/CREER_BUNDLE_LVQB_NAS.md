# Créer le bundle `lvqb-nas` (guide pour un agent)

**Objectif :** produire un dossier et un ZIP prêts à déposer sur le NAS
Synology, à partir du dépôt `LaVieQuiBouscule`.

**Sorties attendues :**

```
deploy/nas/lvqb-nas/
├── README.md
└── laviequibouscule/
    ├── supabase/       (docker-compose.yml fusionné + .env + volumes/functions)
    ├── web/            (build Flutter production)
    ├── nginx/default.conf
    ├── sql/production_settings.sql
    ├── scripts/        (configure-env.sh, backup-nas.sh)
    └── migrations/     (60 fichiers SQL)

deploy/nas/lvqb-nas.zip   (archive du dossier, ~53 Mo)
```

> **Ne jamais committer le bundle** : il contient `.env` avec
> `POSTGRES_PASSWORD`, `JWT_SECRET`, `VAULT_ENC_KEY`, etc.
> `deploy/nas/lvqb-nas/` et `deploy/nas/*.zip` sont déjà dans
> `.gitignore`.

---

## 1. Préconditions

Depuis la racine du dépôt :

| Élément | Doit exister | Si absent |
|---|---|---|
| `deploy/nas/supabase/` | dossier Docker officiel Supabase | `powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/fetch-supabase-docker.ps1` |
| `deploy/nas/supabase/.env` | secrets + URLs de production | voir §2 |
| `deploy/nas/web/` | build Flutter production | `powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/build-web-from-env.ps1` |
| `deploy/nas/nginx/default.conf` | config nginx | fourni dans le dépôt |
| `deploy/nas/sql/production_settings.sql` | réglages `app_settings` | fourni |
| `deploy/nas/scripts/configure-env.sh` | configure `.env` | fourni |
| `deploy/nas/scripts/backup-nas.sh` | sauvegarde | fourni |
| `supabase/migrations/` | 60 migrations | fourni |

---

## 2. Vérifications avant assemblage

### 2.1 `.env` configuré

```bash
grep -E '^(LVQB_ROOT|SUPABASE_PUBLIC_URL|API_EXTERNAL_URL|SITE_URL|APP_URL)=' \
  deploy/nas/supabase/.env
```

Attendu :

```dotenv
LVQB_ROOT=/volume1/docker/laviequibouscule
SUPABASE_PUBLIC_URL=https://laviequibouscule.i234.me/sb
API_EXTERNAL_URL=https://laviequibouscule.i234.me/sb/auth/v1
SITE_URL=https://laviequibouscule.i234.me
APP_URL=https://laviequibouscule.i234.me
```

Si les URLs sont encore `localhost`, lancer :

```bash
cd deploy/nas/supabase
NAS_HOST=laviequibouscule.i234.me sh ../scripts/configure-env.sh
cd ../../..
```

### 2.2 JWKS entre guillemets simples

L'ancien Compose de DSM mange les guillemets internes du JSON. Les deux
lignes doivent commencer et finir par une apostrophe :

```bash
grep '^JWT_KEYS=' deploy/nas/supabase/.env | cut -c1-12
grep '^JWT_JWKS=' deploy/nas/supabase/.env | cut -c1-13
grep '^JWT_JWKS=' deploy/nas/supabase/.env | tail -c 6
```

Attendu :

```
JWT_KEYS='[
JWT_JWKS='{"k
"}]}'
```

Si ce n'est pas le cas :

```bash
cd deploy/nas/supabase
NAS_HOST=laviequibouscule.i234.me sh ../scripts/configure-env.sh
cd ../../..
```

### 2.3 Compose sans `imgproxy` ni `supavisor`

```bash
grep -E '^  (imgproxy|supavisor):' deploy/nas/supabase/docker-compose.yml \
  && echo "ERREUR: service à retirer" \
  || echo "OK: imgproxy/supavisor absents"
```

Les lignes JWKS doivent être sans valeur par défaut :

```bash
grep -n 'JWT_JWKS\|GOTRUE_JWT_KEYS\|PGRST_JWT_SECRET' \
  deploy/nas/supabase/docker-compose.yml
```

Attendu :

```yaml
GOTRUE_JWT_KEYS: ${JWT_KEYS}
PGRST_JWT_SECRET: ${JWT_JWKS}
API_JWT_JWKS: ${JWT_JWKS}
JWT_JWKS: ${JWT_JWKS}
SUPABASE_JWKS: ${JWT_JWKS}
```

Si une ligne contient `:-{"keys":[]}`, la remplacer par `${JWT_JWKS}`.

### 2.4 Build web pointant sur le NAS

```bash
grep -c 'laviequibouscule.i234.me/sb' deploy/nas/web/main.dart.js
```

Attendu : au moins `1`. Si `0`, reconstruire :

```bash
powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/build-web-from-env.ps1
```

### 2.5 Fonctions Edge présentes

```bash
ls deploy/nas/supabase/volumes/functions
```

Doit contenir `main`, `hello`, `stripe-webhook`, `resend-webhook`,
`create-checkout-session`, etc.

---

## 3. Assemblage du dossier

Depuis la racine du dépôt, dans Git Bash (Windows) ou un shell POSIX :

```bash
set -eu

BUNDLE="deploy/nas/lvqb-nas"

rm -rf "$BUNDLE"
mkdir -p "$BUNDLE/laviequibouscule/nginx" \
         "$BUNDLE/laviequibouscule/sql" \
         "$BUNDLE/laviequibouscule/scripts"

cp -r deploy/nas/supabase "$BUNDLE/laviequibouscule/supabase"
cp -r deploy/nas/web      "$BUNDLE/laviequibouscule/web"

cp deploy/nas/nginx/default.conf          "$BUNDLE/laviequibouscule/nginx/"
cp deploy/nas/sql/production_settings.sql "$BUNDLE/laviequibouscule/sql/"
cp deploy/nas/scripts/configure-env.sh \
   deploy/nas/scripts/backup-nas.sh       "$BUNDLE/laviequibouscule/scripts/"

cp -r supabase/migrations "$BUNDLE/laviequibouscule/migrations"
```

### 3.1 Sécurité : ne jamais embarquer la base vivante

Le bundle ne doit **pas** contenir `volumes/db/data` (données PostgreSQL)
ni de fichiers de `volumes/storage` :

```bash
rm -rf "$BUNDLE/laviequibouscule/supabase/volumes/db/data"
```

Vérifier :

```bash
test ! -d "$BUNDLE/laviequibouscule/supabase/volumes/db/data" \
  && echo "OK: pas de données DB dans le bundle"
```

### 3.2 Nettoyage optionnel

```bash
rm -f "$BUNDLE/laviequibouscule/supabase/docker-compose.base.yml"
```

On peut aussi retirer `dev/`, `tests/`, `CHANGELOG.md`, `CONFIG.md` du
dossier Supabase pour alléger, mais ce n'est pas nécessaire.

### 3.3 README du bundle

Créer `deploy/nas/lvqb-nas/README.md` :

```bash
cat > "$BUNDLE/README.md" <<'EOF'
# Bundle de déploiement — La vie qui bouscule (NAS)

Contenu : supabase/, web/, nginx/, sql/, scripts/, migrations/.
Build web : https://laviequibouscule.i234.me/sb.

## Déploiement
1. Uploader `laviequibouscule/` dans /volume1/docker/.
2. mkdir -p /volume1/docker/laviequibouscule/supabase/volumes/db/data
3. cd /volume1/docker/laviequibouscule/supabase
   docker compose up -d --remove-orphans
4. Si base vide : migrations puis sql/production_settings.sql.

## ⚠️ Secrets
`.env` contient POSTGRES_PASSWORD, JWT_SECRET, VAULT_ENC_KEY.
Ne pas partager. Sauvegarder hors du NAS.
EOF
```

---

## 4. Création du ZIP

### Windows / Git Bash

```bash
rm -f deploy/nas/lvqb-nas.zip
tar -a -cf deploy/nas/lvqb-nas.zip \
  -C deploy/nas/lvqb-nas laviequibouscule README.md
```

`tar -a` choisit le format ZIP d'après l'extension `.zip`.

### Linux / macOS

```bash
rm -f deploy/nas/lvqb-nas.zip
( cd deploy/nas/lvqb-nas && zip -r ../lvqb-nas.zip laviequibouscule README.md )
```

---

## 5. Validation

```bash
ls -lh deploy/nas/lvqb-nas.zip

# Le ZIP doit contenir ces trois fichiers
tar -tf deploy/nas/lvqb-nas.zip | grep -E \
  'laviequibouscule/(supabase/docker-compose.yml|supabase/\.env|web/index.html)$'

# Le Compose doit être valide
docker compose \
  -f deploy/nas/lvqb-nas/laviequibouscule/supabase/docker-compose.yml \
  --env-file deploy/nas/lvqb-nas/laviequibouscule/supabase/.env \
  config --quiet && echo "compose OK"

# Pas de données DB dans le bundle
test ! -d deploy/nas/lvqb-nas/laviequibouscule/supabase/volumes/db/data \
  && echo "pas de DB dans le bundle"
```

Attendu : le ZIP fait environ 53 Mo, contient `.env`, `docker-compose.yml`
et `web/index.html`, et `compose OK`.

---

## 6. Pièges à éviter

| Piège | Conséquence | Correction |
|---|---|---|
| `volumes/db/data` inclus | écrase la base vivante lors d'un copier/coller | le supprimer du bundle |
| `.env` avec JWKS non quotés | `storage`/`realtime` plantent (`Unable to parse JWT_JWKS`) | relancer `configure-env.sh` |
| `${JWT_JWKS:-{"keys":[]}}` dans le Compose | `}` en trop, `Jason.DecodeError` | remplacer par `${JWT_JWKS}` |
| `imgproxy` conservé | image introuvable, stack bloquée | retirer le service |
| `supavisor` conservé | conflit port 5432 | retirer le service |
| `web/` compilé avec `127.0.0.1` | l'app ne joint pas le NAS | rebuild avec `build-web-from-env.ps1` |
| ZIP partagé | fuite de secrets | ne jamais partager, supprimer après upload |
| ZIP commité | secrets dans Git | vérifier `.gitignore` (`deploy/nas/lvqb-nas/`, `deploy/nas/*.zip`) |

---

## 7. Ce que le bundle ne remplace pas

- **La base de données vivante** : elle est dans
  `/volume1/docker/laviequibouscule/supabase/volumes/db/data` sur le NAS.
- **Les fichiers Storage** : dans `.../supabase/volumes/storage`.
- **Les secrets à jour** : si le NAS a reçu des clés Resend/Stripe depuis,
  sauvegarder son `.env` avant d'écraser avec celui du bundle.

Le bundle sert à **reconstruire** la stack ou à la déployer sur un second
NAS, pas à sauvegarder les données.
