# Audit de sécurité et test de charge — 21 décembre 2026

> **Portée** : audit interne du code, de la base locale Supabase et des
> fonctions Edge, avec tests d'attaque contrôlés et mesure de charge sur
> la stack locale. Le NAS de production était hors ligne pendant l'audit :
> les contrôles TLS/en-têtes/ports restent à faire au redéploiement.
>
> **Ce document ne remplace pas un test d'intrusion indépendant.** Il
> élimine les erreurs exploitables évidentes ; un auditeur externe reste
> nécessaire avant d'accueillir des données familiales réelles.

## 1. Résumé exécutif

| Sévérité | Nombre | État |
|---|---|---|
| Critique | 2 | Corrigées en local, à vérifier en production |
| Élevée | 4 | 1 corrigée, 3 à appliquer avant les invitations |
| Moyenne | 4 | 2 corrigées, 2 à planifier |
| Faible | 4 | Documentées |

**Deux failles critiques ont été trouvées et corrigées :**

1. **Escalade de privilèges** : n'importe quel compte pouvait se donner
   `is_admin = true` (et annuler sa suspension) par un simple `PATCH`
   ou `INSERT` sur `profiles`.
2. **Fonctions de démo exécutables par `anon`** : `demo_ensure_admin` et
   `demo_ensure_accounts` réinitialisaient le compte admin avec un mot de
   passe connu, sans garde. Elles sont désormais révoquées et protégées.

Après correctifs, la matrice d'attaque passe **27/30** ; les 3 écarts
restants sont documentés (rate-limit Auth, CORS `*`, et un test de
traversée de chemin qui s'est révélé sans effet).

## 2. Méthode

- Revue statique : 64 migrations, 105 policies RLS, 117 fonctions
  `security definer`, 10 fonctions Edge, bundle web, scripts NAS.
- Tests dynamiques avec 3 comptes dédiés (propriétaire, membre,
  non-membre), jetons JWT réels, appels REST/RPC/Storage directs.
- Test de charge local : lectures REST, RPC, fonction Edge, serving web,
  à 20/50/100 connexions simultanées.
- Scan des secrets suivis et du bundle web.
- Vérification des dépendances Flutter et npm.

## 3. Failles critiques

### C1 — Escalade de privilèges sur `profiles` (corrigée)

**Constat** : `profiles_update` autorise l'UPDATE de sa propre ligne sans
restreindre les colonnes. Un compte non-admin a obtenu `is_admin = true`
via `PATCH /rest/v1/profiles?id=eq.<son_id>` → **HTTP 200**, confirmé en
base. La policy `profiles_insert` permettait le même contournement à
l'insertion, et `suspended_at` pouvait être remis à `null` pour annuler
une suspension.

**Impact** : prise de contrôle du back-office (revue des actes de décès,
suspension de comptes, export d'audit, gestes commerciaux).

**Correctif** : migrations `20261257000000_profile_admin_guard.sql`,
`20261257000001_profile_guard_invoker.sql` et
`20261257000002_profile_insert_guard.sql` :
- trigger `profiles_privileges_guard` sur INSERT et UPDATE ;
- `is_admin`, `suspended_at`, `suspended_reason` réservés aux admins
  (ou à `postgres`/`service_role`) ;
- fonction en mode **invoker** (un premier essai en `security definer`
  laissait `current_user = postgres` et ne bloquait rien).

**Retest** : `PATCH is_admin` → **403** « Seul un administrateur peut
modifier le rôle admin. » ; `PATCH suspension` → **403** ; `INSERT
is_admin` → **403** « Colonnes réservées aux administrateurs. » ;
`display_name` reste modifiable (200).

### C2 — Fonctions de démo dangereuses pour `anon` (corrigée)

**Constat** : `demo_ensure_admin()` et `demo_ensure_accounts()` sont
`security definer`, sans `demo_assert_local()`, et étaient exécutables
par `anon` et `authenticated`. `demo_ensure_admin` recrée le compte
`admin@laviequibouscule.fr` avec un mot de passe **connu** et
`is_admin = true`.

**Impact** : si le seed local était appliqué en production, n'importe qui
pouvait réinitialiser le mot de passe admin et devenir administrateur.

**Correctif** :
- migration : `revoke ... from anon, authenticated` sur les trois
  fonctions `demo_ensure_*` ;
- `seed.sql` : garde `demo_assert_local()` hors `postgres`, et
  `revoke ... from public, anon, authenticated` ;
- vérification : `POST /rpc/demo_ensure_admin` en anon → **401
  permission denied**, sans exécution.

**À faire en production** : vérifier que ces fonctions n'existent pas
(le seed ne doit jamais y être chargé). Si elles existent, les supprimer
et changer le mot de passe admin.

## 4. Failles élevées

### H1 — Aucune limite de force brute sur l'authentification

**Preuve** : 35 mots de passe erronés consécutifs → **35 × HTTP 400**,
aucun **429**. La configuration `sign_in_sign_ups` n'est pas transmise
au conteneur GoTrue (`GOTRUE_RATE_LIMIT_SIGN_IN_SIGN_UPS` absent).

**Correctif partiel** :
- Nginx : `limit_req_zone ... rate=30r/m` + `burst=10` sur
  `/sb/auth/v1/(token|signup|recover|otp|verify)`, statut **429** ;
- longueur minimale serveur portée à **8** (`PASSWORD_MIN_LENGTH=8`,
  `GOTRUE_PASSWORD_MIN_LENGTH` dans le compose, `config.jsonc` local).

**Reste** : déployer Nginx, tester 35 essais → 429, et envisager
fail2ban/captcha. Le mot de passe client exigeait déjà 8 caractères,
mais l'API acceptait 6.

### H2 — Inscriptions ouvertes et e-mails non vérifiés en production

Le `.env` du bundle NAS contient :
- `ENABLE_EMAIL_AUTOCONFIRM=true` ;
- `DISABLE_SIGNUP=false`.

**Impact** : n'importe qui peut créer un compte sans vérifier son e-mail,
puis énumérer les noms via les profils partagés et consommer les quotas.
Pour une application familiale privée, c'est à corriger **avant**
d'envoyer les invitations.

**Correctif attendu** : `ENABLE_EMAIL_AUTOCONFIRM=false` après
vérification du domaine Resend ; soit `DISABLE_SIGNUP=true` avec
création par admin, soit captcha Turnstile + confirmation e-mail.

### H3 — Mot de passe admin en clair dans le dépôt

`AGENTS.md`, `Docs/TEST/DEMO_TEST_PLAN.md` et
`Docs/TEST/RECETTE_2026-12-09.md` contiennent le mot de passe du compte
`admin@laviequibouscule.fr`. Le seed local contient aussi des mots de
passe de démonstration.

**Impact** : si la production utilise le même mot de passe, il est public
dans l'historique Git.

**Correctif attendu** : changer le mot de passe admin de production,
retirer les valeurs des documents suivis (référencer le gestionnaire de
secrets), et ne jamais réutiliser les mots de passe du seed.

### H4 — Sauvegardes non chiffrées et secrets dans le bundle

`deploy/nas/scripts/backup-nas.sh` copie la base, Storage **et le
`.env`** (JWT_SECRET, VAULT_ENC_KEY) en clair. Le bundle
`deploy/nas/lvqb-nas.zip` contient `.env` et `.env.old` en **644**.

**Impact** : un accès au dossier `backups/` ou au bundle donne les clés
de déchiffrement des messages différés et les sessions.

**Correctif partiel** : `umask 077` ajouté au script de sauvegarde.

**Reste** : chiffrer les archives (age/gpg) avec une clé conservée hors
NAS, copier hors site, exclure `.env`/`.env.old` du bundle (les générer
sur le NAS), et restreindre les permissions du bundle.

## 5. Failles moyennes

### M1 — CORS `*` sur toutes les fonctions Edge (corrigé, à configurer)

Les 10 fonctions renvoyaient `Access-Control-Allow-Origin: *`.
Le jeton étant dans le `localStorage` de l'origine de l'app, le risque
direct est limité, mais l'origine doit être restreinte.

**Correctif** : `Deno.env.get("APP_ORIGIN") ?? "*"` dans chaque fonction,
et `APP_ORIGIN` documenté dans `.env.example`. En production :
`APP_ORIGIN=https://laviequibouscule.i234.me`.

### M2 — Helpers RPC fuyant le rôle/statut d'autrui (corrigé)

`circle_role(circle, autre_user)` renvoyait `"owner"` ;
`is_premium(autre_user)` renvoyait le statut ; `can_read_media_asset`
répondait pour n'importe quel utilisateur.

**Correctif** : les helpers ne répondent que pour `auth.uid()`, un admin
ou `service_role` (sinon `null`/`false`). Retest : `null`, `null`, et
`"owner"` pour soi-même.

### M3 — Dépendances

- `unpdf` importé **sans version** dans les fonctions Edge → non
  reproductible ; à épingler (version testée).
- `stripe@17.7.0` (npm : 23.x), `@supabase/supabase-js@2.49.1`
  (npm : 2.120.x) : versions anciennes.
- Vitrine : **4 vulnérabilités modérées** (`css-what` via `svgo`/Astro),
  build-time uniquement, pas d'exposition runtime ; mise à jour Astro à
  planifier.
- Flutter : 38 dépendances verrouillées en retard, 1 contrainte
  ancienne ; pas de CVE connue identifiée, mise à jour à planifier.

### M4 — En-têtes de sécurité uniquement sur le NAS

Le Nginx de production a HSTS, CSP, `X-Frame-Options`,
`X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`.
Le serveur local (Python) n'en a aucun : c'est normal en développement,
mais il faut vérifier le NAS après déploiement. La CSP contient
`'unsafe-eval'` (requis par CanvasKit) et `wss://$host` (restreint, au
lieu de `wss:`).

## 6. Failles faibles

- **L1 — Traversée de chemin Storage** : `POST .../media/<uid>/../<uid>/audit/x.png`
  renvoie 200 mais l'objet est **normalisé** dans `<uid>/audit/x.png` ;
  aucune écriture hors du dossier. Pas d'exploitation.
- **L2 — CSP** : `wss://$host` au lieu de `wss:` (corrigé) ; `img-src`
  autorise `gstatic.com`, nécessaire aux illustrations.
- **L3 — Consultation directe d'un acte** : l'audit couvre l'ouverture
  depuis la file admin, pas un accès direct au bucket
  `legacy-certificates`.
- **L4 — PDF** : le texte extrait reste mal encodé (copier-coller), sans
  impact de sécurité.
- **L5 — Audit indépendant** : non réalisé à ce stade.

## 7. Matrice d'attaque (après correctifs)

| Contrôle | Résultat |
|---|---|
| REST sans jeton | 200 avec **0 ligne** (RLS `anon`) — pas de fuite |
| JWT signature falsifiée / malformé | **401** |
| IDOR cercle, message, document, album, souvenir, discussion | **0 ligne** pour le non-membre |
| Membre du cercle | 1 message lisible |
| Profils : e-mail/téléphone | colonnes absentes, sélection limitée aux cercles partagés |
| `PATCH is_admin` | **403** |
| `INSERT profiles is_admin` | **403** |
| `PATCH suspension` | **403** |
| `INSERT audit_logs` | **403** |
| RPC admin sans MFA / non-admin | **403** |
| Helpers `circle_role` / `is_premium` sur autrui | `null` |
| Écritures compte gratuit | **403** `42501` |
| Upload propriétaire / URL signée | 200 / 200 |
| URL signée non-membre | **400** |
| Bucket `media` public | **400** |
| Upload dans le dossier d'autrui | **400** |
| Traversée `../` | normalisée dans le dossier de l'appelant |
| Injection PostgREST / RPC | 0 ligne, pas de 500 |
| `demo_ensure_admin` en anon | **401 permission denied** |
| Force brute 35 essais | **aucun 429** (voir H1) |
| CORS REST | `*` (standard Supabase, à surveiller) |
| Secrets dans le bundle web | aucun `service_role`, `sk_live`, `whsec`, `re_` |

## 8. Test de charge local

Stack locale, 12 s par palier, aucune erreur hors AI health.

| Scénario | VU | Débit | p50 | p95 | p99 | Erreurs |
|---|---:|---:|---:|---:|---:|---:|
| REST `messages` | 20 | 3 026 req/s | 6 ms | 9,5 ms | 12,9 ms | 0 |
| REST `messages` | 50 | 1 002 req/s | 35 ms | 136 ms | 210 ms | 0 |
| RPC `my_conversations` | 20 | 2 782 req/s | 6,7 ms | 11,3 ms | 15,3 ms | 0 |
| RPC `my_conversations` | 50 | 909 req/s | 42,5 ms | 136 ms | 206 ms | 0 |
| RPC `search_faq` | 20 | 1 774 req/s | 10,6 ms | 18,3 ms | 23,4 ms | 0 |
| RPC `search_faq` | 50 | 757 req/s | 52 ms | 158 ms | 235 ms | 0 |
| Edge `ai-health` | 20 | 329 req/s | 51 ms | 76 ms | 428 ms | 0,2 % |
| Edge `ai-health` | 50 | 436 req/s | 105 ms | 153 ms | 456 ms | 0,6 % |
| Web `index.html` | 50 | 1 577 req/s | 30 ms | 41 ms | 50 ms | 0 |
| Web `index.html` | 100 | 1 611 req/s | 62 ms | 74 ms | 82 ms | 0 |

**Lecture** : la machine locale sature entre 20 et 50 connexions (débit
divisé par 3, p95 × 14) mais reste sans erreur et sous 250 ms. Ces
chiffres **ne préjugent pas** des performances du DS218+ (2 cœurs,
10 Go) : ils donnent une baseline et un protocole.

**À faire sur le NAS** (depuis le LAN, hors sauvegarde/IA) :
1. k6 ou autocannon, 5 → 25 → 50 VU sur `token`, `messages`,
   `my_conversations`, `search_faq`, upload/download Storage.
2. Surveiller CPU, RAM, connexions Postgres, I/O disque.
3. Cible : p95 < 500 ms, erreurs < 1 %, pas de 5xx.
4. Ne pas lancer Ollama/Whisper pendant la mesure (CPU).
5. Tester la Realtime (websockets) séparément : mémoire par connexion.

## 9. À faire avant d'inviter la famille

1. Appliquer les migrations `20261257000000` à `20261257000002` sur le NAS.
2. Vérifier que `demo_ensure_*` n'existe pas ou est révoqué ; sinon,
   supprimer et changer le mot de passe admin.
3. Passer `ENABLE_EMAIL_AUTOCONFIRM=false` et décider
   `DISABLE_SIGNUP` (true ou captcha).
4. Ajouter `PASSWORD_MIN_LENGTH=8` et `APP_ORIGIN=https://…` au `.env`
   de production ; redémarrer Auth et les fonctions.
5. Déployer le Nginx avec `limit_req` et vérifier `nginx -t`.
6. Chiffrer les sauvegardes, les copier hors NAS, exclure `.env` du bundle.
7. Changer le mot de passe admin, activer TOTP, retirer les mots de passe
   des documents suivis.
8. Vérifier TLS, HSTS, ports fermés (SSH LAN uniquement) sur le NAS.
9. Rejouer cette matrice sur la production (lecture seule + comptes de test).
10. Faire réaliser un test d'intrusion indépendant avant l'ouverture.

## 10. Limites de cet audit

- NAS hors ligne : pas de vérification TLS, ports, en-têtes réels ni
  charge production.
- Pas de test d'intrusion réseau, ni d'ingénierie sociale, ni de revue
  cryptographique indépendante.
- Les tests de charge locaux ne mesurent pas le disque du NAS ni le
  comportement de Synology sous I/O soutenue.
- Les failles corrigées doivent être **redéployées** pour être effectives
  en production.
