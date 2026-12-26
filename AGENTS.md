# AGENTS.md — « La vie qui bouscule »

> Guide de reprise pour travailler sur ce projet. Écrit pour un débutant :
> lis-le en entier la première fois, puis reviens-y quand quelque chose
> ne fonctionne pas.

## C'est quoi ce projet ?

Application familiale (vision : transmettre les souvenirs, pas les perdre).
Les fondations sont en place : authentification, cercles familiaux,
messagerie, notifications, profil et documents familiaux (Quill, D-40/D-41).
La **Phase 4 — Souvenirs** est livrée (albums, « Notre histoire », favoris,
commentaires, recherche, export ZIP avec chat HTML).

La **Phase 7 — Transmission** est en cours :
- contacts de confiance (parts A/B, acceptation) ;
- « Mes mots pour demain » : texte et pièces jointes chiffrés
  (XChaCha20-Poly1305), photo/vidéo/audio en direct, document Quill,
  suppression définitive ;
- libération automatique à date fixe (`pg_cron`) et boîte de réception
  des messages reçus, avec export PDF des documents ;
- **libération au décès** : acte officiel déposé par un contact de
  confiance, grâce de 14 jours, bouton « Je suis en vie », puis remise ;
- **kit de continuité 2-de-2** : deux parts PDF dérivées de la clé par
  XOR et une archive chiffrée des messages, remises aux contacts A et B ;
- **e-mails de transmission** via Mailpit et `pg_net` (libération,
  signalement de décès, confirmation « En vie ») ;
- **vérification d'activité** à 30/60/90 jours, sans conclusion de décès ;
- **revue humaine de l'acte de décès** avant l'ouverture de la grâce ;
- **test annuel du kit** (vérification des parts A/B), **onboarding**
  en trois écrans et **visites guidées** par page ;
- **Premium** : Stripe Checkout en mode test, **15 jours offerts puis
  10 €/mois avec engagement 12 mois**, webhook d'activation, portail
  sans annulation libre, résiliation encadrée et **écritures réservées
  aux comptes Premium** (trigger serveur + upsell).

La mise en service du NAS est faite : l'application est en ligne sur
`https://laviequibouscule.i234.me` (récapitulatif réel :
`Docs/OPS/RECAP_DEPLOIEMENT_NAS.md`). Restent à faire : **corriger
l'acceptation d'invitation d'un compte gratuit**, brancher Resend et
Stripe, planifier les sauvegardes, la validation juridique des CGV/du
droit de rétractation, la surveillance de la délivrabilité Resend et
l'audit des consultations d'actes.

Plan de recette : `Docs/TEST/DEMO_TEST_PLAN.md`.

La documentation officielle est dans `Docs/` (vision, cahier des charges,
décisions validées dans `Docs/MD/DECISIONS.md.md`). **Toute décision
structurante doit y être enregistrée avant d'être implémentée.**

## Stack technique

| Couche | Outil | Rôle |
|---|---|---|
| UI | Flutter + `material_ui`, `cupertino_ui` | Les écrans |
| État | Riverpod 3 (`flutter_riverpod`) | Providers = sources de vérité réactives |
| Navigation | `go_router` | Routes + garde d'authentification |
| Backend | Supabase (local via CLI) | Postgres, Auth, Storage, RPC, RLS |
| Thème | `flex_color_scheme` + `google_fonts` | `app/lib/theme/app_theme.dart` |
| Illustrations | SVG dans `app/assets/illustrations/` | `flutter_svg` |

## Structure du dépôt

```
LaVieQuiBouscule/
├── app/                  ← L'application Flutter (tout le code Dart est ici)
│   ├── lib/
│   │   ├── main.dart              Point d'entrée : init Supabase + runApp
│   │   ├── config/app_config.dart Identifiants Supabase (local dev)
│   │   ├── core/providers.dart    Providers globaux (client, session, user)
│   │   ├── router/app_router.dart Routes + redirection login ↔ app
│   │   ├── theme/app_theme.dart   Couleurs et thème clair/sombre
│   │   ├── ui/                    Composants réutilisables (brand, motion…)
│   │   └── features/              Un dossier par écran/module :
│   │       ├── auth/        login, signup, auth_controller
│   │       ├── family/      cercles, membres, invitations, repository
│   │       ├── messaging/   conversations, chat, repository
│   │       ├── documents/   textes riches du cercle (Quill, D-40/D-41)
│   │       ├── memories/    albums photo/vidéo + Notre histoire (Phase 4)
│   │       ├── demo/        mode démonstration local (créer / purger)
│   │       ├── transmission/ contacts de confiance, messages différés (Phase 7)
│   │       ├── search/       recherche globale (messages, documents, souvenirs)
│   │       ├── notifications/      notifications (requêtes directes !)
│   │       ├── profile/     profil + photo
│   │       └── home/        tableau de bord (agrège les providers)
│   ├── test/                flutter test
│   └── assets/demo/         photos, vidéos et textes du mode démo
├── supabase/
│   ├── config.jsonc         Config locale Supabase
│   ├── seed.sql             Outils de démo (local uniquement)
│   └── migrations/          Schéma SQL : tables, RLS, triggers, RPC, storage
├── landing/                Vitrine Astro (GitHub Pages)
└── Docs/                   Documentation officielle du projet
```

## Commandes utiles

```bash
# Depuis app/
flutter pub get        # après avoir modifié pubspec.yaml
flutter run            # lancer l'app (web : flutter run -d chrome)
flutter analyze        # vérif statique — doit passer sans erreur
flutter test           # tests (SVG, boutons, icônes, traductions Quill)

# Depuis la racine — backend local Supabase
supabase start         # démarre Postgres/Auth/Storage en local
supabase migration up  # applique les migrations en attente SANS effacer les données
supabase db reset      # ⚠️ EFFACE TOUTES les données locales ET charge seed.sql (démo)
supabase migration new <nom>   # nouvelle migration SQL
```

**Important** : l'app pointe vers `http://127.0.0.1:55321` (Supabase local).
Les ports 5432x sont réservés par Hyper-V sur cette machine ; la config locale
utilise donc la plage 5532x (API 55321, base 55322, Studio 55323, Mailpit 55324).
Si l'app ne charge rien, vérifie d'abord que `supabase start` tourne.

### Reprise rapide (état au 9 décembre 2026)

> Stack arrêtée le 9 décembre : relancer Supabase, la stack IA et les fonctions avant de tester.

```bash
# 1. Backend + app
supabase start
cd app && flutter run -d chrome

# 2. Stripe (deux terminaux séparés)
supabase functions serve --env-file supabase/functions/.env
stripe listen --forward-to http://127.0.0.1:55321/functions/v1/stripe-webhook \
  --events checkout.session.completed,customer.subscription.created,customer.subscription.updated,customer.subscription.deleted,invoice.payment_failed
```

Alternative : `powershell -ExecutionPolicy Bypass -File scripts/stripe-listen.ps1`
relance `stripe listen`, récupère le nouveau `whsec_`, met à jour `.env` et
redémarre `functions serve` (deux fenêtres s'ouvrent).

- Les secrets Stripe sont dans `supabase/functions/.env` (ignoré par Git) :
  `STRIPE_SECRET_KEY`, `STRIPE_PRICE_ID`, `STRIPE_WEBHOOK_SECRET`,
  `APP_URL`, `COMMITMENT_MONTHS=12`, `TRIAL_DAYS=15`.
- `stripe-webhook` a `verify_jwt = false` : la signature `whsec_…` protège la
  fonction ; sans cela Stripe reçoit 401.
- `alice@local.fr` est admin local pour la revue des actes et le journal
  d'audit (`/admin/audit`).
- Le portail Stripe utilise la configuration `bpc_…` sans annulation libre.
  La résiliation est gérée dans l'app (`cancel-subscription`).

### Passer les e-mails en production (Resend)

```sql
select vault.create_secret(
  're_...', 'resend_api_key', 'Clé Resend production'
);
update public.app_settings set value = 'resend'
where key = 'legacy_email_provider';
update public.app_settings
set value = 'La vie qui bouscule <noreply@laviequibouscule.fr>'
where key = 'legacy_email_from';
```

Le domaine doit être vérifié dans Resend. Sans clé Vault, les e-mails
Resend sont silencieusement ignorés ; Mailpit reste le provider local.

## Architecture : comment l'information circule

```
Écran (features/*/xxx_screen.dart)
   │  ref.watch(provider) / ref.read(provider.notifier).action()
   ▼
Provider Riverpod (xxxProvider)
   │  appelle…
   ▼
Repository (family_repository.dart, messaging_repository.dart,
documents_repository.dart)
   │  requêtes Supabase : .from() ou .rpc()
   ▼
Postgres + RLS (supabase/migrations/*.sql)
```

Règles à respecter :

- **Les écrans ne font JAMAIS de requête Supabase directe**, sauf
  `notifications_screen.dart` (choix assumé, requêtes simples).
  Nouvelle donnée → créer/étendre un repository.
- **La sécurité est en base, pas dans le code** : les policies RLS et les
  fonctions RPC dans `supabase/migrations/` décident ce qu'un utilisateur
  peut voir/faire. Si une requête renvoie vide, regarde les policies SQL.
- **Le routeur (`app_router.dart`) est fragile** : ne jamais le recréer.
  La redirection login ↔ app passe par `refreshListenable` + `redirect`.
- **Providers `autoDispose`** : ils se recalculent quand plus personne
  ne les écoute. `ref.invalidate(provider)` = « recharge cette donnée ».
- **CRUD complet** : tout objet créé (album, souvenir, commentaire,
  document…) doit pouvoir être modifié et supprimé par son auteur ou un
  responsable, avec confirmation avant suppression.

## Points sensibles (ne pas modifier à l'aveugle)

| Quoi | Où | Pourquoi |
|---|---|---|
| `display_name` envoyé à l'inscription | `auth_controller.dart` | Lu par le trigger SQL `handle_new_user` — renommer des deux côtés |
| Liste inversée du chat | `chat_screen.dart` (`reverse: true`) | Offset 0 = bas ; la pagination « messages anciens » en dépend |
| `AppConfig.supabaseUrl/Key` | `config/app_config.dart` | Valeurs locales par défaut ; en production, injectées par `--dart-define` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) ; jamais `service_role` |
| RPC au lieu de requêtes directes | repositories | `create_circle`, `my_pending_invitations`, `get_or_create_*` existent car la RLS bloquerait l'équivalent direct |
| URLs signées médias | `messaging_repository._mapMessage` | Bucket `media` privé, URLs valable 1 h |
| Cartes `PressableScale` | `ui/app_motion.dart` | Le `Semantics` doit exposer `onTap`, sinon les cartes ne sont pas activables en mode accessibilité (lecteurs d’écran). |
| `mounted` après chaque `await` | tous les écrans | Sans lui, `setState` sur un widget détruit = crash |
| Codecs audio du vocal | `chat_screen._encoderCandidates` | webm/mp4/wav selon le navigateur — ne pas retirer les fallbacks |
| Délégués Quill + locale `fr` | `main.dart` | Sans `FlutterQuillLocalizations.delegate`, l'éditeur de documents plante au premier rendu |
| JSON Delta des documents | `documents_repository.dart`, `document_editor_screen.dart` | Stocké en JSONB `{"ops": [...]}` ; `Document.fromJson` attend la **liste** `ops`, pas la map |
| Journal d’audit | `audit_logs` | Immuable (trigger) ; lecture limitée à `actor_id = auth.uid()` ; ne pas désactiver le trigger en production. |
| Sauvegarde locale | `scripts/backup-local.ps1` | Dumper schéma + données (`--data-only --schema public,auth`) et prévoir le repli `npx` ; sinon le ZIP ne contient que le schéma et l’auth. |
| Quota IA | `ai-assistant`, `ai-transcribe` | Vérifier l’`error` retourné par `consume_ai_quota` (supabase-js ne lève pas) ; sinon le quota n’est pas appliqué. |
| Types d’e-mails | `notify_legacy_email` | Toute redéfinition doit conserver la liste complète (décès, activité, kit, invitation) ; sinon des e-mails disparaissent silencieusement. |
| Export PDF des documents | `quill_pdf.dart`, `pdf_text.dart`, `assets/fonts` | Polices Lato embarquées pour les accents et les puces. Extraction vérifiée avec `unpdf` et `pdftotext -enc UTF-8` (accents et œ/€ corrects). Ne pas retirer les polices sans rejouer le rendu et l’extraction. |
| Partage document → chat | migration `20261208000000_document_chat.sql` | Le message ne stocke qu'un `document_id` ; le trigger refuse un partage hors du cercle ou en privé — ne pas le contourner |
| Une réaction par utilisateur | migrations `20261209000000_circle_moderation.sql` et `20261210000000_reaction_rpc.sql` | Clé primaire `(message_id, user_id)` ; `toggleReaction` appelle la RPC `set_message_reaction` (remplacement atomique) |
| Modération des cercles | RPC `leave_circle`, `remove_circle_member` | Règles en base (owner/admin, pas le propriétaire, pas un admin par un admin) ; le retrait coupe aussi l'accès au salon via trigger |
| Mode démo | `supabase/seed.sql`, `features/demo/` | **Local uniquement** : fonctions `demo_seed`/`demo_purge` avec garde-fou localhost ; ne jamais les déplacer dans `migrations/`. La démo commerciale crée 7 cercles, la famille Martin sur trois générations, un fil scripté, 5 souvenirs et un message délivré d’Henri à Emma (clé Vault fixe + enveloppe AES-GCM). Deux comptes : Camille (Premium) et Nina (gratuit) |
| Présentation démo | `landing/src/pages/demo.astro` | Page publique guidée en 5 chapitres, images dans `landing/public/screenshots/demo-*.png`. Le lien « Démo » est dans la navigation et le héros de la vitrine ; ne pas y mettre de données réelles |
| Médias de démo | `assets/demo/`, dossier Storage `{uid}/demo/` | « Purger » supprime les lignes ET les fichiers ; ne pas changer le préfixe sans mettre à jour la purge |
| Temps réel | migration `20261211000000_realtime_invitations.sql` | `messages`/`message_reactions`/`notifications` doivent rester dans la publication `supabase_realtime` ; `replica identity full` pour les filtres sur update/delete |
| Renvoi d'invitation | RPC `resend_invitation` | Owner/admin uniquement ; prolonge `expires_at` de 14 jours et renseigne `last_sent_at` |
| Médias d'album/souvenir | migration `20261212000000_albums_memories.sql` | `can_read_media_asset` doit couvrir messages, albums ET souvenirs, sinon les URL signées échouent pour les autres membres |
| Export d'album | `album_detail_screen.dart` | ZIP construit côté client (archive + file_saver) ; les URL signées expirent en 1 h |
| Favoris/commentaires souvenirs | migration `20261213000000_memory_social.sql` | Un favori par `(memory_id, user_id)` ; un commentaire n'est supprimable que par son auteur |
| Favoris/commentaires albums | migration `20261214000000_album_social.sql` | Un favori par `(album_id, user_id)` ; mêmes règles de suppression des commentaires |
| Export complet du cercle | `circle_export_service.dart` | Construit le ZIP côté client (médias via URL signées) ; inclut le chat en `chat/chat.html` ; peut être long et volumineux. Les noms de médias doivent conserver leur extension (`_safeFileName`), sinon les `<video>`/`<audio>` du HTML ne se lisent pas. |
| Contacts de confiance | migration `20261215000000_trusted_contacts_acceptance.sql` | Deux parts A/B ; désignation/acceptation via RPC ; un contact rattaché à un compte doit accepter |
| Messages différés | `legacy_messages_repository.dart`, `legacy_messages_screen.dart` | Contenu **XChaCha20-Poly1305** (nonce 24 octets) dans `content_envelope` ; clé Vault via `get_legacy_key` (plateforme, **pas E2E**) ; AES-GCM encore accepté en lecture ; INSERT brouillon puis UPDATE scellé (RLS) |
| Pièces jointes différées | migration `20261217000000_legacy_attachments.sql`, `legacy_media` | Fichiers chiffrés XChaCha20 dans le bucket privé `legacy-media`, enveloppe par fichier dans `legacy_message_attachments` ; déchiffrement à la demande |
| Libération à date fixe | migrations `20261219000000_legacy_release.sql` et `20261219001000_legacy_cron.sql` | `pg_cron` appelle `release_due_legacy_messages()` chaque jour ; ne pas exposer `get_released_legacy_key` aux non-destinataires ; l'accès reste limité aux messages `released` |
| Export PDF des documents différés | `quill_markdown.dart`, `quill_pdf.dart`, `legacy_document_export.dart` | Le stockage reste en Delta JSON chiffré ; la conversion `.pdf` ne se fait qu'au téléchargement. Ne pas renommer le suffixe interne `.quill.json` sans mettre à jour l'export ; `file_saver` ajoute l'extension, donc passer le nom **sans** extension |
| Libération au décès | migration `20261220000000_legacy_death.sql`, `trusted_contacts_card.dart` | Acte officiel obligatoire dans `legacy-certificates`, grâce de 14 jours, `confirm_legacy_alive()` pour annuler, `release_death_legacy_messages()` à l'échéance. Ne jamais libérer un message `on_death` via la date fixe |
| Kit de continuité | migration `20261221000000_continuity_kit.sql`, `continuity_kit_*` | Deux parts PDF dérivées de la clé par XOR ; **ne jamais stocker les parts** côté serveur. Une régénération révoque l'ancienne version. Les PDF doivent être remis séparément aux contacts A/B |
| E-mails de transmission | migration `20261222000000_legacy_email.sql`, `app_settings` | Trigger sur `notifications` → `pg_net` → Mailpit. L'endpoint local est `host.docker.internal:55324` ; en production, le remplacer et protéger l'accès. Ne jamais mettre de contenu déchiffré dans l'e-mail |
| Vérification d'activité | migration `20261223000000_legacy_activity.sql`, `app_shell.dart` | `touch_legacy_activity()` remet `last_stage` à 0 à chaque ouverture ; ne jamais déduire un décès des rappels 30/60/90. Le 90 prévient seulement les contacts |
| Revue de l'acte de décès | migration `20261224000000_legacy_death_review.sql`, `legacy_death_review_screen.dart` | Le signalement crée des dossiers `pending` ; seule la validation admin ouvre la grâce de 14 j. `is_admin` est un rôle sensible : ne pas l'attribuer à un propriétaire qui pourrait traiter son propre dossier en production |
| Archive chiffrée du kit | `continuity_kit_archive.dart` | Le ZIP ne contient que `manifest.enc`, des pièces jointes `.enc` et un LISEZ-MOI. Ne jamais y mettre de contenu en clair ; les noms de fichiers doivent rester opaques |
| Test du kit | migration `20261225000000_continuity_kit_test.sql`, `continuity_kit_card.dart` | Les parts sont collées puis comparées à la clé courante ; ne jamais stocker les parts. `record_continuity_kit_test()` n'enregistre que la date et le compteur |
| Onboarding | migration `20261226000000_onboarding.sql`, `onboarding_intro.dart` | Affiché une seule fois par profil ; ne doit jamais bloquer l'accueil si le chargement échoue |
| Premium / Stripe | migrations `20261227000000_premium_stripe.sql`, `20261227001000_premium_status_fix.sql`, `20261228000000_premium_trial.sql`, `supabase/functions/` | Le webhook est la seule source de vérité. La clé publique peut être côté app ; `sk_test_…` et `whsec_…` restent dans `supabase/functions/.env` (ignoré). `stripe-webhook` doit avoir `verify_jwt = false` (signature Stripe), sinon Stripe reçoit 401. Essai 15 j via `TRIAL_DAYS`, engagement calculé à partir de `trial_end` |
| Invitation d'un compte gratuit | migration `20261230000000_premium_write_gate.sql`, RPC `accept_invitation` | Le trigger `premium_write_gate` sur `invitations` bloque l'UPDATE d'acceptation pour un compte gratuit : l'app affiche « Action impossible. Réessayez. » et la transaction est annulée. Correctif à décider avant les tests avec des amis |
| Visites guidées | migration `20261229000000_guided_tours.sql`, `app/lib/features/tours/` | `GuidedTourHost` affiche une visite par page si `tours_enabled` et si la page n'est pas dans `tour_seen_pages`. `DynamicTourOverlay` spotlight les `TourAnchor` ; sans ancre, carte centrée. La carte profil permet de désactiver et rejouer. Ajouter une page = entrée `TourCatalog` + `TourAnchor` |
| Carte de visite guidée mobile | `guided_tour.dart` (`DynamicTourOverlay`) | Largeur `size.width - 32` : avec `- 28`, la plage `clamp(16, largeur - carte - 16)` devient invalide à 360 px (16 > 12) et la carte ne s'affiche pas. Garder au moins 16 px de marge de chaque côté |
| Privilèges profil | migrations `20261257000000` à `20261257000002` | `profiles_privileges_guard` réserve `is_admin`, `suspended_at` et `suspended_reason` aux admins, à l'INSERT comme à l'UPDATE. La fonction doit rester en mode **invoker** : en `security definer`, `current_user = postgres` et le contrôle est contourné |
| Beta privée | migration `20261258000000_beta_program.sql`, `functions/beta-signup`, `features/beta/` | Le code d’accès n’est stocké qu’en SHA-256 dans `app_settings.beta_access_code_hash`. L’inscription passe par `beta-signup` (`verify_jwt = false`) et accorde 180 jours Premium (`grant_reason = 'beta'`). Ne jamais partager le code de production ; fermer la beta en supprimant la clé. Les retours sont dans `beta_feedback`, visibles par leur auteur et les admins via RPC AAL2. Le bandeau `BetaRibbon` est affiché au-dessus de toutes les pages connectées dans `app_shell.dart` ; ne pas le dupliquer dans les écrans |
| Fonctions de démo | `supabase/seed.sql`, migration `20261257000000` | `demo_ensure_admin/accounts/users` sont révoquées pour `anon` et `authenticated` et gardées par `demo_assert_local()` hors postgres. Ne jamais charger le seed en production ; un accès anon réinitialiserait le mot de passe admin |
| Force brute Auth | `deploy/nas/nginx/default.conf` | `limit_req` 30 r/min + rafale 10 sur `/sb/auth/v1/(token|signup|recover|otp|verify)`. GoTrue local ne renvoie pas de 429 : la protection est au reverse proxy |
| Sauvegardes NAS | `deploy/nas/scripts/backup-nas.sh` | `umask 077` ; le dump, Storage et `.env` contiennent les clés de déchiffrement. Chiffrer les archives et les copier hors NAS avant la mise en service |
| CORS fonctions | `supabase/functions/*/index.ts` | `APP_ORIGIN` (secret de fonction) remplace `*` en production ; le fallback `*` ne sert qu'au développement local |
| Badges de compteur | `app_shell.dart`, `home_screen.dart`, `circles_screen.dart`, `conversations_screen.dart` | Texte blanc sur `terracottaInk` (7,22:1) ; le terracotta pur ne donne que 3,25:1, insuffisant pour du texte de 9-10 px. Le terracotta reste décoratif (points, icônes) |
| Vignette photo de discussion | `chat_screen.dart` (`_AdaptiveImage`) | Envelopper l'image tappable dans `Semantics(label: chatOpenPhoto, button: true)` ; sans libellé, le lecteur d'écran annonce un bouton sans nom |
| Résiliation Premium | `supabase/functions/cancel-subscription`, `premium_screen.dart` | Autorisée pendant l'essai ou après `commitment_end` ; refus 403 avant. Ne pas se fier au portail Stripe seul : la règle est dans l'Edge Function |
| Droits Premium | migration `20261230000000_premium_write_gate.sql`, `premium_gate.dart` | Trigger `enforce_premium_write()` sur les tables de contenu. Gratuit = lecture/profil/invitation. Toute nouvelle table d'écriture doit être ajoutée au trigger. La démo locale utilise `app.bypass_premium` |
| Audit admin | migration `20261231000000_admin_audit.sql`, `legacy_audit_screen.dart` | Le trigger `legacy_case_review_audit` écrit les validations/refus dans `audit_logs` ; `admin_audit_logs()` et `/admin/audit` sont réservés aux admins. Le journal est immuable |
| E-mails de production | migration `20261232000000_email_production.sql`, `app_settings` | `legacy_email_provider` = `mailpit` ou `resend`. La clé Resend est dans Vault (`resend_api_key`), jamais dans `app_settings`. Vérifier le domaine avant bascule |
| Délivrabilité Resend | migration `20261233000000_email_monitoring.sql`, `resend-webhook`, `legacy_email_monitor_screen.dart` | Webhook Svix (`RESEND_WEBHOOK_SECRET`, `verify_jwt = false`) → `email_delivery_events`. Écran `/admin/emails`. Ne pas exposer les événements aux non-admins |
| Audit des actes | `log_legacy_certificate_view()`, `legacy_death_review_screen.dart` | Toute ouverture d'acte depuis la file admin écrit `legacy_certificate.view`. La consultation directe Storage n'est pas couverte |
| Auto-review admin | migration `20261234000000_admin_self_review_guard.sql` | Un admin ne peut pas passer son propre dossier de `pending` à `grace/cancelled`. Prévoir un second admin en local pour tester |
| Quota Premium | migration `20261235000000_storage_quota.sql` | 250 GiB sur `media_assets` + `legacy_message_attachments`. Le trigger compte les octets de l'utilisateur ; les exports ne sont pas comptés |
| Rappel kit | migration `20261236000000_kit_test_reminder.sql` | `check_continuity_kit_tests()` notifie un kit actif non testé depuis un an, au plus tous les 30 jours |
| FAQ / assistant | migration `20261242000000_faq.sql`, `20261243000000_faq_search_fix.sql`, `app/lib/features/ai/faq_*` | La FAQ est la source de vérité ; `search_faq()` injecte 4 réponses dans le prompt LM Studio. Mettre la FAQ à jour à chaque évolution produit |
| IA locale | migrations `20261237000000_ai_local.sql`, `20261238000000_ai_lmstudio.sql`, `supabase/functions/ai-*` | LM Studio sur `/v1`, Whisper optionnel, quota `ai_usage`. `ai_enabled` est faux par défaut ; aucun appel cloud |
| MFA admin | migration `20261240000000_admin_mfa_guard.sql`, `admin_security_screen.dart` | TOTP via Supabase Auth. `aal2` obligatoire pour valider/refuser un acte. Enrôler un admin avant de tester une décision |
| Sauvegarde locale | `scripts/backup-local.ps1`, `admin_backup_screen.dart`, `Docs/OPS/RUNBOOKS.md` | Dump Postgres + Storage, ZIP, rétention 7 j. Écran `/admin/backup` avec commandes copiables. Planifier avec Task Scheduler ; production = backups/PITR Supabase |
| Runbooks | `Docs/OPS/RUNBOOKS.md` | Procédures Stripe, Resend, Supabase, restauration, admin compromis, IA, rotation des secrets. À mettre à jour après chaque incident |
| Alertes e-mail | migration `20261239000000_email_alerts.sql` | Rebond/plainte/échec → notification in-app aux admins. Le webhook Resend doit être configuré |
| Export audit | `legacy_audit_screen.dart`, `admin_audit_logs()` | Export CSV des 500 dernières entrées. La rétention/archivage long terme reste à définir |
| Notifications d'invitation | migrations `20261253000000_invitation_notify.sql`, `20261254000000_invitation_accept_bypass.sql` | Trigger `invitations_notify` : type `invitation` + e-mail via `notify_legacy_email`. Le token ne doit jamais partir par e-mail ; sans compte, seul l'e-mail d'inscription part. Accepter/refuser reste gratuit (D-65) : les RPC activent `app.bypass_premium` |

## Déploiement production (NAS Synology, D-84)

Depuis le 12 décembre 2026, l'application et Supabase sont auto-hébergés sur
un NAS Synology DS218+ (10 Go de RAM, Container Manager, DSM 7.2), derrière
le DDNS `laviequibouscule.i234.me` et Let's Encrypt. **Seul le port 443 est
exposé.** L'application est en ligne : `https://laviequibouscule.i234.me`.

- Récapitulatif réel : `Docs/OPS/RECAP_DEPLOIEMENT_NAS.md`.
- Runbook complet : `Docs/OPS/NAS_SYNOLOGY.md`.
- Kit : `deploy/nas/` (compose override, nginx, SQL, scripts).
- Adressage : SSH/SCP sur l'IP LAN `192.168.1.6` (port 922) ; le DDNS sert
  uniquement à l'app/API. Le SSH n'est jamais exposé sur Internet.
- L'app et l'API partagent l'origine `https://laviequibouscule.i234.me` :
  nginx proxifie Supabase sous `/sb` (pas de CORS, pas de port
  supplémentaire).
- Build production :
  ```powershell
  powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/build-web.ps1 `
    -SupabaseUrl "https://laviequibouscule.i234.me/sb" `
    -SupabaseAnonKey "sb_publishable_..."
  powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/deploy-nas.ps1 -NasHost 192.168.1.6 -NasUser Lud972vic -SshPort 922
  ```
- Ne jamais envoyer `supabase/.env` ni `supabase/functions/.env` sur un
  dépôt ou dans une archive partagée. `JWT_SECRET` et `VAULT_ENC_KEY` sont
  irremplaçables : les sauvegarder hors du NAS.
- Sauvegarde quotidienne : `deploy/nas/scripts/backup-nas.sh` (dump +
  Storage + `.env`, rétention 14 j). Tester une restauration par trimestre.
- Les outils de démo restent locaux : `AppConfig.isLocalDev` est faux en
  production, et `seed.sql` n'est jamais chargé.
- LM Studio n'est pas sur le NAS : `ai_enabled=false` par défaut. Pour
  l'activer, pointer `lmstudio_url` vers l'IP LAN du poste concerné.

### Avant d'inviter des amis

1. **Invitation d'un compte gratuit bloquée.** `accept_invitation` met à
   jour `public.invitations`, mais le trigger `premium_write_gate`
   (`20261230000000_premium_write_gate.sql`) exige Premium sur
   `INSERT`/`UPDATE`. Un invité gratuit reçoit « Un abonnement Premium est
   requis », l'app affiche « Action impossible. Réessayez. », et la
   transaction est annulée (aucun membre ajouté). Correctif à décider :
   bypass ciblé dans la RPC, retrait de `invitations` du trigger, ou
   exception pour l'invité qui répond à sa propre invitation.
2. **Gratuit = lecture seule.** Les comptes de test doivent recevoir
   Premium (`subscriptions.status = 'active'` avec `current_period_end`
   futur) ou la politique doit être ajustée. Le compte propriétaire
   `ludovic@laviequibouscule.i234.me` est `is_admin = true` et Premium
   jusqu'au 12 décembre 2027 (grant de test).
3. **Inscription ouverte.** `ENABLE_EMAIL_AUTOCONFIRM=true` et
   `DISABLE_SIGNUP=false`. Acceptable pour un test privé ; avant
   l'ouverture publique, configurer Resend et fermer l'inscription ou la
   limiter aux invitations.

## Commentaire du code

Le projet est commenté pour un relecteur débutant. En modifiant un fichier :

- conserve les commentaires existants, actualise-les si le code change ;
- ajoute un commentaire quand un choix technique n'est pas évident
  (le « pourquoi », pas le « quoi ») ;
- signale les parties sensibles avec `⚠️` ;
- chaque fichier a un bloc `///` en tête : mets-le à jour si tu changes
  le rôle du fichier.

## En cas de problème

1. `flutter analyze` dans `app/` — corrige ce qu'il signale.
2. L'app affiche une page blanche ou rien → `supabase start` tourne ?
3. Erreur de permission/RLS → lire la migration SQL concernée dans
   `supabase/migrations/`.
4. Logs utiles : `debugPrint` déjà présents dans les `catch` des écrans.


## Back-office admin (D-80)

- Compte local : `admin@laviequibouscule.fr` (mot de passe dans le
  gestionnaire de secrets local, **jamais versionné** ; seed local uniquement).
- Comptes de recette : `ludovic@local.fr` et `aurore@local.fr` (mots de
  passe locaux hors dépôt).
- MFA/TOTP obligatoire : sans AAL2, toutes les RPC admin répondent `42501`.
- TOTP activé dans `supabase/config.jsonc` (`auth.mfa.totp.enroll_enabled` et `verify_enabled`). Après modification, `supabase stop && supabase start`.
- Session admin : 30 minutes maximum ; rate limit 120 actions/minute.
- Routes : `/admin`, `/admin/users`, `/admin/subscriptions`, `/admin/moderation`, `/admin/alerts`, `/admin/deaths`, `/admin/audit`, `/admin/emails`, `/admin/security`, `/admin/backup`.
- Migration : `20261245000000_admin_backoffice.sql` et `20261246000000_admin_mfa_all.sql`.
- Doc : `Docs/OPS/ADMIN.md`.
- Ne jamais accorder `service_role` à l’app ; les RPC `security definer` vérifient `is_admin`.

## Reprise vitrine (9 décembre 2026)

- Vitrine locale : `python -m http.server 4321 --directory landing/dist`
- URL : http://127.0.0.1:4321
- Pages : https://lud972vic.github.io/LaVieQuiBouscule2027-28/
- Section directe : https://lud972vic.github.io/LaVieQuiBouscule2027-28/#developpement
- Captures : `landing/public/screenshots/` (desktop + mobile + English).
- Le dossier local `Médias/` est volontairement non commité.
- Dernier commit vitrine : `e9d92c9`.
- Workflow de déploiement : `.github/workflows/deploy-landing.yml` (push sur `main`, chemins `landing/**`).
- i18n : inventaire dans `Docs/TEST/I18N_INVENTORY.md`, script `scripts/i18n-inventory.py`.
