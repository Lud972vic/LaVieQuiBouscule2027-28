# CHANGELOG — LA VIE QUI BOUSCULE

## Version 1.16 — 26 décembre 2026

**Documents :** `app/lib/features/beta/beta_ribbon.dart`, `app_shell.dart`
**Modification :** bandeau beta dans toute l’application.
**Contenu :**
- Bandeau rouge fin et persistant au-dessus de toutes les pages connectées.
- Même rouge et même vocabulaire que la page beta : « **BÊTA PRIVÉE · Espace familial · 180 jours Premium offerts · Mon avis** ».
- Version courte sur mobile : « Espace familial · 180 j offerts · Avis ».
- Le bouton ouvre directement le formulaire de retour.
- Suppression de la carte beta redondante sur l’accueil.
- Bandeau complet sur les écrans de connexion et d’inscription, sans bouton feedback, pour être visible dès l’ouverture. Badge redondant « BÊTA » retiré à côté de « Espace familial ».
- Versions web, Windows et Android reconstruites.
**Statut :** testé en web desktop/mobile ; Windows et APK reconstruits.

---

## Version 1.15 — 26 décembre 2026

**Documents :** `landing/src/pages/beta.astro`, `beta-conditions.astro`,
`mentions-legales.astro`, `confidentialite.astro`, `sitemap.xml`
**Modification :** beta à 180 jours, cohérence des pages et plateformes.
**Contenu :**
- Beta portée de 90 à **180 jours** (Edge Function, docs, page, admin).
- Fin de beta : **aucun prélèvement automatique**, choix entre suppression
  du compte et passage volontaire à Premium.
- Page `/beta/` : « gratuit · sans carte bancaire · 6 mois offerts ».
- Plateformes : **Android disponible** (APK release construit), **iOS à
  venir** ; **Windows disponible**, **macOS/Linux à venir** via le web.
- Page publique **`/beta-conditions/`** + pied de page légal sur `/beta/`.
- Mentions légales et confidentialité mises à jour pour la beta.
- Accueil : « inscriptions publiques fermées, beta privée sur invitation ».
- Sitemap : ajout de `/beta/` et `/beta-conditions/`.
**Statut :** déployé sur GitHub Pages ; APK Android dans
`app/build/app/outputs/flutter-apk/app-release.apk`.

---

## Version 1.14 — 26 décembre 2026

**Documents :** `landing/src/pages/index.astro`, `home-top.css`
**Modification :** lien beta depuis la page d’accueil.
**Contenu :**
- Banderole rouge décorative sous l’en-tête de l’accueil.
- Texte « Beta privée · Quelques places avant l’ouverture · Découvrir la beta ».
- Lien vers `/beta/`, style identique à la page beta.
- Vérifié à 360 et 1440 px, sans débordement.
**Statut :** déployé sur GitHub Pages.

---

## Version 1.13 — 26 décembre 2026

**Documents :** `landing/src/pages/beta.astro`
**Modification :** plateformes et captures mobiles sur la page beta.
**Contenu :**
- **Banderole rouge décorative** : « Beta privée — quelques places avant
  l’ouverture », avec lien pour demander une place. Aucune mention de Noël.
- Section « Sur tous vos écrans » : **Android · iOS**, **Windows · macOS ·
  Linux**, **Web**.
- Quatre captures de la version mobile (accueil, discussion, documents,
  préférences) dans des cadres téléphone, avec effet de survol.
- Aperçu **bureau** dans un cadre navigateur.
- Icônes phone/monitor ajoutées au composant `Icon`.
- Vérifié à 360 et 1440 px, sans débordement.
**Statut :** déployé sur GitHub Pages.

---

## Version 1.12 — 26 décembre 2026

**Documents :** `Docs/OPS/BETA_PHASE_1.md`, `Docs/JURIDIQUE/BETA.md`
**Modification :** mise en place de la phase 1 — beta privée.
**Contenu :**
- Migration `beta_feedback`, métriques et RPC admin beta.
- Edge Function **`beta-signup`** : code SHA-256, création du compte et
  **180 jours Premium offerts**.
- Inscription : champ code beta + consentement aux conditions.
- Bandeau « Beta privée » et formulaire de retour dans l’app.
- Écran admin `/admin/beta` : métriques et file de retours.
- Page vitrine `/beta/` + lien discret dans le pied de page.
- Conditions de la beta et runbook d’exploitation.
- **Guide complet** `Docs/OPS/GUIDE_BETA.md` et script
  `scripts/beta-code.ps1` pour générer code + hash.
- **Exécutable Windows release** produit et lancé.
**Statut :** testé en local (inscription, feedback, RPC, session) ; à
déployer sur le NAS et à valider juridiquement.

---

## Version 1.11 — 26 décembre 2026

**Documents :** `Docs/JURIDIQUE/`, `Docs/OPS/AUDIT_INDEPENDANT_CAHIER_DES_CHARGES.md`
**Modification :** préparation juridique et finitions techniques.
**Contenu :**
- **CGV** (offre gratuite, Premium 15 jours / 10 € / 12 mois), **politique
  de rétractation** avec formulaire type, **DPIA** RGPD.
- **Cahier des charges** pour l’audit de sécurité indépendant.
- `unpdf` épinglé à **3.1.0** et testé sur un PDF accentué.
- Extraction PDF vérifiée avec `unpdf` et `pdftotext -enc UTF-8`.
- Mise à jour mineure des dépendances Flutter (23/23 tests OK).
- Cible **Windows** ajoutée au dépôt.
**Statut :** documents à valider par un avocat ; audit externe à commander ;
exécutable Windows release à produire après réactivation du mode développeur.

---

## Version 1.10 — 23 décembre 2026

**Documents :** `landing/src/pages/demo.astro`
**Modification :** chapitre 4 de la démonstration rendu interactif.
**Contenu :**
- Remplacement de la capture statique par une **capsule scellée** avec
  bouton « Ouvrir la capsule » / « Refermer la capsule ».
- État « Scellé » → « Ouvert », ouverture animée de la lettre d’Henri,
  sceau et waveform repris de la section « Un mot pour plus tard ».
- Section sombre alignée sur le conteneur, vérifiée à 360 et 1440 px.
- Cartes de la démo : apparition douce au scroll, léger soulèvement et
  zoom au survol, désactivés si « réduire les animations » est actif.
**Statut :** déployé sur GitHub Pages.

---

## Version 1.09 — 21 décembre 2026

**Documents :** `Docs/OPS/CHECKLIST_MISE_EN_SERVICE.md`, `AGENTS.md`
**Modification :** démonstration commerciale dans l’app et présentation guidée publique.
**Contenu :**
- Seed démo enrichi : **7 cercles**, famille Martin sur **trois générations**
  (Henri, Jeanne, Camille, Paul, Emma), 11 messages scriptés avec réactions,
  photos, vidéo, 5 souvenirs datés, 2 albums, 2 documents.
- **Message délivré** d’Henri à Emma, chiffré AES-GCM et lisible dans
  « Messages reçus » ; la purge supprime aussi les messages différés de démo.
- **Deux comptes** : Camille (Premium, essai 15 jours) et Nina (gratuit),
  affichés dans la carte admin.
- Carte admin : « **Activer la démo** » + comptes de démonstration.
- Vitrine : nouvelle page publique **`/demo`** (5 chapitres, captures réelles,
  histoire, citation d’Henri, profils gratuit/Premium), lien « Démo » dans la
  navigation et bouton « Voir la démo » dans le héros.
- Photos d’illustration familiales ajoutées aux assets de démo.
**Statut :** démo générée et purgée en local, page `/demo` sans débordement
à 360 et 1440 px ; à redéployer sur le NAS et GitHub Pages.

---

## Version 1.08 — 21 décembre 2026

**Documents :** `Docs/OPS/AUDIT_SECURITE_2026-12-21.md`, `AGENTS.md`
**Modification :** audit de sécurité interne, tests d'attaque et test de charge.
**Contenu :**
- **Critique corrigée** : escalade `is_admin`/suspension par `PATCH` ou
  `INSERT` sur `profiles` (trigger `profiles_privileges_guard`).
- **Critique corrigée** : `demo_ensure_admin/accounts/users` exécutables
  par `anon` (révoquées + garde local).
- **Élevée** : rate-limit Nginx sur l'authentification, mot de passe
  serveur à 8 caractères, `umask 077` sur les sauvegardes.
- **Moyenne** : helpers RPC non fuyants, CORS configurable par
  `APP_ORIGIN`, CSP WebSocket restreint.
- Matrice d'attaque 27/30, charge locale mesurée (REST 3 026 req/s à
  20 VU, p95 9,5 ms).
- Reste avant production : autoconfirm/signup, rotation du mot de passe
  admin, chiffrement des sauvegardes, test TLS/ports NAS, pentest.
**Statut :** correctifs appliqués en local ; à redéployer sur le NAS.

---

## Version 1.07 — 21 décembre 2026

**Documents :** `Docs/TEST/DEMO_TEST_PLAN.md`, `AGENTS.md`
**Modification :** recette de sécurité, responsive/accessibilité et fin de recette.
**Contenu :**
- Section 18 — Sécurité/RLS : 9/9 (isolation non-membre, non-destinataire,
  non-admin, verrou Premium, MFA admin, auto-revue, URL signée expirée,
  `audit_logs` immuable, aucun secret versionné).
- Section 19 — Responsive/accessibilité : 7/7 (360/1440/1920 px, zoom 200 %,
  clavier, contrastes AA, lecteur d’écran, visites guidées).
- Section 20 — Fin de recette : 5/5 (purge démo, comptes/réglages conservés,
  aucune donnée de démo, anomalies consignées).
- Correctifs : carte de visite guidée à 360 px, badges de compteur
  (contraste AA), vignette photo de discussion annonçable.
- Petites améliorations : titre d’album en lien direct, URL de recherche
  partageable, racine Storage des sauvegardes, repli `npx` Stripe.
**Statut :** sections 0 à 20 validées ; reste la mise en production NAS et
la validation juridique.

---

## Version 1.06 — 12 décembre 2026

**Documents :** `Docs/OPS/RECAP_DEPLOIEMENT_NAS.md`, `Docs/OPS/NAS_SYNOLOGY.md`
**Modification :** mise en ligne réelle sur le NAS Synology.
**Contenu :**
- Application et Supabase en ligne sur `https://laviequibouscule.i234.me`.
- 60 migrations appliquées, réglages `app_settings` de production.
- Compte propriétaire Premium et admin (grant de test).
- Corrections : `imgproxy`, `supavisor`, volume `db/data`, JSON `JWT_JWKS`.
- Point ouvert : acceptation d'invitation par un compte gratuit.
**Statut :** inscription et connexion OK ; invitations gratuites à corriger.

---

## Version 1.05 — 12 décembre 2026

**Documents :** `DECISIONS.md` (D-84), `AGENTS.md`, `Docs/OPS/NAS_SYNOLOGY.md`, `deploy/nas/`
**Modification :** déploiement auto-hébergé sur NAS Synology.
**Contenu :**
- Décision D-84 : production sur DS218+ (10 Go), Supabase auto-hébergé, TLS Let's Encrypt.
- `AppConfig` configurable par `--dart-define` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`).
- Kit `deploy/nas/` : compose override, nginx `/sb`, SQL de production, scripts de build, d'envoi et de sauvegarde.
- Runbook complet : `Docs/OPS/NAS_SYNOLOGY.md`.
- Manifeste web et titre de l'application mis à jour.
**Statut :** `flutter analyze` OK, 23/23 tests, build web de production OK. Déploiement NAS à exécuter.

---

## Version 1.04 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `AGENTS.md`
**Modification :** vitrine publiée et suivi de reprise.
**Contenu :**
- Section « Développement en cours » publiée sur GitHub Pages.
- 8 captures desktop + 5 captures mobile, dont l’interface anglaise.
- Captures avec 5 cercles, 46 messages, 13 médias, photos/vidéo et assistant.
- Vitrine locale : http://127.0.0.1:4321
- Pages : https://lud972vic.github.io/LaVieQuiBouscule2027-28/#developpement
- Le dossier `Médias/` reste hors Git.
**Statut :** build vitrine OK, app 200, déploiement Pages effectué.

---

## Version 1.03 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** vitrine — section développement et captures.
**Contenu :**
- Section « Développement en cours » avec statut du projet.
- Galerie de 7 captures réelles de l’application.
- Captures stockées dans `landing/public/screenshots/`.
- Le dossier local `Médias/` reste hors Git.
**Statut :** build vitrine OK, app 200.

---

## Version 1.02 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `Docs/TEST/I18N_INVENTORY.md`
**Modification :** Mes mots pour demain et composeur.
**Contenu :**
- Statuts des messages différés.
- Déchiffrement, pièces jointes, suppression et annulation.
- Confirmation « Je suis en vie ».
- Composeur : confidentialité, média, date/décès, erreurs.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 1.01 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `Docs/TEST/I18N_INVENTORY.md`
**Modification :** états vides Cercles et Discussions.
**Contenu :**
- Créer mon premier cercle.
- Message d’accueil du premier cercle.
- Aucune discussion, message et Voir mes cercles.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 1.00 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `Docs/TEST/I18N_INVENTORY.md`
**Modification :** contacts de confiance et Premium.
**Contenu :**
- Contacts de confiance : désignation, retrait, décès, statuts.
- Premium : annulation, résiliation, paiement, essai.
- Inventaire i18n actualisé.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.99 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `Docs/TEST/I18N_INVENTORY.md`
**Modification :** détail de cercle, souvenirs et albums.
**Contenu :**
- Rôles, invitation, discussion privée et cartes du détail de cercle.
- Notre histoire : introduction, états vides, commentaires, ajout.
- Albums : création, export, favoris, commentaires et stockage.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.98 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `Docs/TEST/I18N_INVENTORY.md`
**Modification :** filtres du chat et derniers libellés visibles.
**Contenu :**
- Filtres Tous/Texte/Images/Vidéos/Audio/Fichiers.
- Derniers messages, infos de discussion, actions de cercle.
- Marquer comme lue, carte Mes mots pour demain, visites.
- Inventaire i18n actualisé.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.97 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `Docs/TEST/I18N_INVENTORY.md`
**Modification :** chat, notifications, visites et carte Transmission.
**Contenu :**
- Infos de discussion, documents du cercle, recherche dans le chat.
- Filtres Type/Auteur, actions de cercle, marquer comme lue.
- Carte Mes mots pour demain et messages reçus.
- Visites guidées et inventaire i18n actualisé (1 101 occurrences brutes).
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.96 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `Docs/TEST/I18N_INVENTORY.md`
**Modification :** inventaire i18n complet et derniers blocs visibles.
**Contenu :**
- Script `scripts/i18n-inventory.py` et rapport `Docs/TEST/I18N_INVENTORY.md`.
- 1 123 occurrences brutes détectées, 62 fichiers, hors l10n généré.
- Derniers blocs : invitations, kit de continuité, purge, recherche vide.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.95 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** écrans Admin secondaires et messages d’erreur.
**Contenu :**
- Alertes, modération, revue des actes, audit et sauvegarde locale.
- Message MFA admin traduit côté client.
- Derniers blocs visibles : confidentialité, astuce Discussions, introduction du chat, boîte vide.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.94 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** ultimes libellés visibles FR/EN.
**Contenu :**
- Profil : nom affiché, enregistrement, compte privé, déconnexion.
- Chat : pièces jointes, réactions, téléchargements, filtres et périodes.
- Contacts de confiance et assistant local.
- Slogan, carte « Entre vous », Messages reçus et confidentialité.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.93 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** derniers libellés visibles FR/EN.
**Contenu :**
- Bandeau Profil, carte Messages reçus, confidentialité et nom affiché.
- En-têtes Discussions, Notifications et filtres.
- Slogan du logo, carte « Entre vous ».
- Chat : pièces jointes, réactions, téléchargements, filtres et états vides.
- Visites guidées entièrement bilingues.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.92 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** derniers libellés FR visibles et visites guidées bilingues.
**Contenu :**
- « Purger », « Créer la démo » et les outils de test traduits.
- Titre « Les cercles qui vous rassemblent » corrigé en anglais.
- Toutes les étapes et libellés des visites guidées traduits en anglais.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.91 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** i18n Premium, Admin, FAQ, notifications et visites.
**Contenu :**
- Premium : titre, sous-titre et actions principales.
- Admin : hub et titres des sections.
- FAQ, notifications et onboarding : surfaces principales.
- Visites guidées : boutons Passer / Suivant / Précédent / Terminer.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.90 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** i18n Souvenirs, Documents, Transmission et e-mails.
**Contenu :**
- Albums, Notre histoire et Documents : titres, filtres, actions et états vides traduits.
- Transmission : liste, composeur et messages reçus traduits sur les surfaces principales.
- E-mails de transmission : objet et corps bilingues selon `profiles.locale`.
- PDF : contenu laissé dans la langue de l’auteur, sans libellé artificiel.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.89 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** i18n FR/EN des écrans d’entrée et des surfaces principales.
**Contenu :**
- Connexion et inscription traduites.
- Accueil, tuiles du quotidien et message de confidentialité traduits.
- Cercles : titre, création, rôle, espace privé et menu traduits.
- Chat : composeur, filtres, pièces jointes et actions principales traduits.
- ARB FR/EN enrichis.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.88 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`
**Modification :** socle i18n FR/EN.
**Contenu :**
- `flutter_localizations`, `intl`, fichiers ARB et génération `AppLocalizations`.
- Locale persistée dans `profiles.locale`.
- Sélecteur Français/English dans Profil → Préférences.
- Navigation et Profil traduits ; base prête pour ES/PT.
- FAQ mise à jour sur l’état de la traduction.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.87 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** FAQ, visites guidées et vitrine.
**Contenu :**
- FAQ : back-office, MFA, suspension, abonnements, modération, audit, alertes, PDF audio et IA locale.
- Visite guidée de l’administration ajoutée.
- Vitrine : IA locale, modération des contenus signalés et lecture audio des documents.
**Statut :** migration FAQ appliquée, `flutter analyze` OK, 23/23 tests, builds app et landing OK.

---

## Version 0.86 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** profil réorganisé en blocs dépliables.
**Contenu :**
- Profil allégé : identité et compte restent visibles.
- Blocs **Transmission**, **Préférences** et **Administration** dépliables.
- Visite guidée du profil adaptée au nouveau groupe.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.85 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** logo cliquable.
**Contenu :**
- Le logo du rail desktop ramène à l’accueil.
- Le composant `BrandWordmark` accepte un `onTap` optionnel.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.84 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** deuxième passe de micro-animations.
**Contenu :**
- Squelette de chargement avec reflet animé plus visible.
- Transition entre filtres de discussions, sans double carte.
- Effet de survol (scale + ombre) sur les cartes pressables desktop.
- Entrée animée du message le plus récent dans le chat.
- Micro-interaction sur les boutons « J’aime » des albums.
**Statut :** `flutter analyze` OK, build web OK.

---

## Version 0.83 — 9 décembre 2026

**Documents :** `CHANGELOG.md`
**Modification :** passe de finition visuelle et micro-animations.
**Contenu :**
- Transitions de pages globales (fondu + glissement), respectant « réduire les animations ».
- Navigation : icônes qui rebondissent, badges qui apparaissent en scale, rail animé.
- Réactions du chat : apparition en scale.
- Liste des discussions plus rapide (durée et délais réduits).
- Sous-titre « Discussion privée » pour les conversations directes.
**Statut :** `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.82 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `AGENTS.md`, `Docs/OPS/ADMIN.md`, `Docs/TEST/DEMO_TEST_PLAN.md`, `Docs/TEST/RECETTE_2026-12-09.md`
**Modification :** reset complet, 3 comptes, données de recette, corrections issues des tests humains.
**Contenu :**
- Reset base + Storage, recréation Admin/Ludovic/Aurore.
- 7 cercles, 53 messages, 12 médias, 10 documents, 5 albums, 10 souvenirs, 1 conversation privée, 1 message scellé.
- Corrections : visite guidée mobile, suppression de message, titres des conversations privées, bandeau MFA, cache après reconnexion, copies PDF/IA, clic PDF, configuration IA du seed.
**Statut :** testé dans l’interface, `flutter analyze` OK, 23/23 tests, build web OK.

---

## Version 0.81 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`, `AGENTS.md`, `Docs/OPS/ADMIN.md`
**Modification :** back-office administrateur complet.
**Contenu :**
- Gestion utilisateurs : recherche, suspension (bannissement Auth), réactivation, réinitialisation MFA, promotion/rétrogradation admin.
- Abonnements : essai offert, geste commercial, historique (`subscription_events`) et synchronisation Stripe réelle (`admin-stripe-sync`).
- Modération : signalement par les membres, file admin, masquage, suppression douce, audit.
- Audit : journal append-only, export CSV, conservation sans purge applicative.
- Sécurité : AAL2 obligatoire, session admin 30 min, rate limit 120 actions/min.
- Alertes : actes en attente, e-mails en échec, signalements, sauvegardes anciennes.
- Compte local `admin@laviequibouscule.fr` (mot de passe local uniquement).
- Entrée **Admin** dans la barre de navigation (mobile) et le rail (desktop), visible uniquement pour `is_admin`.
**Statut :** testé localement (smoke SQL, RPC, suspension, modération, build web).

---

## Version 0.80 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`, `AGENTS.md`
**Modification :** lecture audio des PDF et hub d’administration.
**Contenu :**
- Edge Function `ai-document-text` : extraction de texte PDF avec `unpdf`, fichiers texte, limite 20 000 caractères.
- Bouton **Écouter** sur les PDF dans le chat : extraction puis Kokoro.
- Route `/admin` : compteurs (membres, cercles, messages, actes, e-mails en alerte, Premium actifs) et accès aux outils.
- RPC `admin_dashboard_stats()` protégée par `is_admin`.
- Décision D-79 : le backend admin reste fondé sur des RPC `security definer` et des policies RLS ; aucune clé `service_role` dans l’app.
**Statut :** validé localement, tests manuels à poursuivre.

---

## Version 0.79 — 9 décembre 2026

**Documents :** `CHANGELOG.md`, `AGENTS.md`
**Modification :** arrêt de la stack et point de reprise.
**Contenu :**
- Arrêt de Supabase, des Edge Functions, du serveur web et de la stack IA Docker (`LaVieQuiBousculeIA`).
- Les volumes Ollama/Speaches/Kokoro et les modèles sont conservés.
- Reprise : `supabase start`, `docker compose -f docker-compose.ai.yml up -d`, `supabase functions serve`, serveur web.
**Statut :** pause.

---

## Version 0.78 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-75), `supabase/migrations/20261242000000_faq.sql`, `20261243000000_faq_search_fix.sql`, `app/lib/features/ai/faq_*`, `ai-assistant`, `app_router.dart`
**Modification :** FAQ du projet et assistant ancré dessus.
**Contenu :**
- Table `faq_entries` avec 40 questions/réponses (projet, compte, cercles, discussion, souvenirs, documents, transmission, Premium, IA, sécurité, dépannage).
- RPC `search_faq()` en recherche OR classée par pertinence.
- L’assistant injecte les 4 meilleures réponses FAQ dans le prompt LM Studio.
- Écran `/faq` avec recherche et accès à l’assistant.
- Test réel : question Premium → réponse correcte (10 €/mois, 15 jours, 12 mois).
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** livré.

---

## Version 0.77 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `scripts/run-demo-tests.ps1`, `supabase/tests/smoke.sql`, `Docs/TEST/AUTOMATED_TESTS.md`, `DEMO_TEST_PLAN.md`
**Modification :** automatisation des tests de démonstration.
**Contenu :**
- Script `run-demo-tests.ps1` : analyze, tests Flutter, build web et smoke SQL.
- Smoke SQL : Premium, gate d'écriture, quota 250 Go, libération date fixe, auto-review admin.
- Documentation de ce qui reste manuel (caméra/micro, Stripe, MFA, Resend, LM Studio, visuel).
- Vérifications : smoke SQL OK, tests Flutter 23/23.
**Statut :** livré.

---

## Version 0.76 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `supabase/seed.sql`, `Docs/TEST/DEMO_TEST_PLAN.md`, `AGENTS.md`, `README.md`
**Modification :** démo enrichie et plan de recette complet.
**Contenu :**
- La démo crée désormais : Premium actif (Paul), essai Premium (Camille), contacts A/B acceptés, kit actif, notifications de scénarios (message, activité, kit, e-mail) et événements Resend (livré/rebond/plainte).
- Purge associée pour ces données.
- `Docs/TEST/DEMO_TEST_PLAN.md` : comptes, mots de passe et 20 sections de scénarios (auth, cercles, chat, documents, souvenirs, transmission, Premium, IA, sauvegarde, RLS, accessibilité).
- Vérifications : `demo_seed` exécuté, 5 cercles, 2 contacts, 1 kit, 4 notifications, 3 e-mails ; tests Flutter 23/23.
**Statut :** livré. Les messages différés chiffrés et les actes de décès restent à créer manuellement dans l'UI (clé locale).

---

## Version 0.75 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `app/lib/features/admin/admin_backup_screen.dart`, `profile_screen.dart`, `app_router.dart`
**Modification :** section admin « Sauvegarde locale et restauration ».
**Contenu :**
- Écran `/admin/backup` avec commandes copiables : sauvegarde, vérification, restauration test, planification.
- Carte « Sauvegarde locale » dans le profil admin.
- Avertissement : ne pas restaurer sur la base de travail ; Vault non inclus ; production = PITR Supabase.
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** livré.

---

## Version 0.73 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-74), `supabase/migrations/20261240000000_admin_mfa_guard.sql`, `app/lib/features/admin/admin_security_screen.dart`, `profile_screen.dart`, `app_router.dart`, `scripts/backup-local.ps1`, `Docs/OPS/RUNBOOKS.md`
**Modification :** MFA admin, sauvegarde locale automatisable et activation LM Studio.
**Contenu :**
- Écran `/admin/security` : enrôlement TOTP, QR code, code de vérification.
- Trigger `guard_self_death_review` : `aal2` obligatoire pour valider/refuser un acte.
- Script `scripts/backup-local.ps1` : dump Postgres + Storage, ZIP, rétention 7 jours.
- Runbooks mis à jour (MFA, sauvegardes, LM Studio).
- LM Studio activé avec `qwen/qwen4-35b-a3b` en local.
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** livré. MFA à enrôler avant la prochaine validation d'acte ; sauvegarde à planifier via Task Scheduler.

---

## Version 0.72 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-73), `supabase/migrations/20261237000000_ai_local.sql`, `20261238000000_ai_lmstudio.sql`, `20261239000000_email_alerts.sql`, `supabase/functions/ai-*`, `app/lib/features/ai/`, `profile_screen.dart`, `app_router.dart`, `Docs/OPS/RUNBOOKS.md`
**Modification :** socle IA locale LM Studio, runbooks et alertes e-mail admin.
**Contenu :**
- Configuration `ai_provider=lmstudio`, URL `/v1`, modèle de chat, Whisper, quota quotidien.
- Edge Functions `ai-assistant`, `ai-health`, `ai-transcribe`.
- Écran `/assistant` et carte profil, avertissement « aucune donnée cloud ».
- Quota IA via `consume_ai_quota()` et table `ai_usage`.
- Trigger admin sur rebond/plainte/échec e-mail.
- Runbooks : Stripe, Resend, Supabase, restauration, compromission admin, IA, rotation des secrets, escalade.
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** socle livré. LM Studio doit être lancé et `ai_enabled=true` ; Whisper reste optionnel.

---

## Version 0.71 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-72), `supabase/migrations/20261235000000_storage_quota.sql`, `20261236000000_kit_test_reminder.sql`, `premium_read_only_banner.dart`, `home_screen.dart`, `albums_screen.dart`, `story_screen.dart`
**Modification :** upsells commentaires, bandeau lecture seule, quota 250 Go et rappel annuel du kit.
**Contenu :**
- Upsell Premium sur l'envoi d'un commentaire d'album ou de souvenir.
- Bandeau « Lecture seule » sur l'accueil pour les comptes gratuits.
- Trigger `enforce_storage_quota()` : 250 GiB pour les médias + pièces jointes différées.
- Job `check_continuity_kit_tests()` : rappel annuel, au plus tous les 30 jours.
- Test backend : quota dépassé refusé ; rappel de kit créé puis nettoyé.
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** livré.

---

## Version 0.70 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-71), `app/lib/features/tours/guided_tour.dart`, `home_screen.dart`, `profile_screen.dart`, `chat_screen.dart`, `premium_screen.dart`, `albums_screen.dart`, `story_screen.dart`, `legacy_messages_screen.dart`
**Modification :** tutoriel dynamique avec spotlight.
**Contenu :**
- Scrim percé autour de l'élément réel, bordure terracotta et carte positionnée au-dessus/en dessous.
- `TourAnchor` + `TourTargets` pour les éléments clés.
- Ancres : accueil, profil, chat, Premium, albums, histoire, messages différés.
- Fallback carte centrée si l'élément n'est pas présent.
- Boutons Précédent/Suivant/Terminer, progression.
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** livré. Le tutoriel guide le clic mais ne déclenche pas l'action à la place de l'utilisateur.

---

## Version 0.69 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-70), `supabase/migrations/20261234000000_admin_self_review_guard.sql`, `legacy_audit_screen.dart`, `legacy_admin_repository.dart`
**Modification :** séparation admin/propriétaire et export du journal d'audit.
**Contenu :**
- Trigger `guard_self_death_review` : un admin ne peut pas valider/refuser son propre dossier.
- Export CSV des 500 dernières entrées d'audit depuis `/admin/audit`.
- Test backend : auto-validation d'Alice refusée avec le message dédié.
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** livré. La file admin reste visible ; la décision doit être prise par un autre admin.

---

## Version 0.68 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-68, D-69), `supabase/migrations/20261233000000_email_monitoring.sql`, `supabase/functions/resend-webhook`, `legacy_admin_repository.dart`, `legacy_email_monitor_screen.dart`, `legacy_death_review_screen.dart`, `legacy_audit_screen.dart`, `app_router.dart`
**Modification :** surveillance de la délivrabilité Resend et audit des consultations d'actes.
**Contenu :**
- Webhook `resend-webhook` avec vérification de signature Svix.
- Table `email_delivery_events` et RPC `admin_email_events()`.
- Écran `/admin/emails` : livrés, rebonds, plaintes, derniers événements.
- RPC `log_legacy_certificate_view()` et action `legacy_certificate.view` dans le journal.
- Ouverture d'un acte depuis la file admin tracée automatiquement.
- Test backend : résumé 1 livré / 1 rebond / 1 plainte ; consultation d'acte journalisée.
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** livré. L'endpoint Resend doit être configuré avec `RESEND_WEBHOOK_SECRET` ; le webhook est en `verify_jwt = false` (signature).

---

## Version 0.67 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-66, D-67), `supabase/migrations/20261231000000_admin_audit.sql`, `20261232000000_email_production.sql`, `legacy_admin_repository.dart`, `legacy_audit_screen.dart`, `app_router.dart`, `chat_screen.dart`, `albums_screen.dart`, `story_screen.dart`
**Modification :** upsells réactions/favoris, audit admin et e-mails de production.
**Contenu :**
- Upsell Premium avant une réaction ou un favori.
- Trigger `audit_legacy_case_review` : validation/refus d'acte écrit dans `audit_logs`.
- RPC `admin_audit_logs()` et écran `/admin/audit` accessibles depuis la file de vérification.
- `send_legacy_email()` bascule entre Mailpit local et Resend (`legacy_email_provider`), clé Resend dans Vault.
- Test local Mailpit après bascule : e-mail reçu.
- Test audit : validation d'un dossier → entrée `legacy_death.approve`.
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** livré. Resend nécessite un domaine vérifié et une clé Vault ; les CGV restent à valider.

---

## Version 0.66 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-65), `supabase/migrations/20261230000000_premium_write_gate.sql`, `supabase/seed.sql`, `supabase/functions/create-portal-session`, `app/lib/features/premium/premium_gate.dart`, écrans de création
**Modification :** portail Stripe sans annulation libre et droits Premium sur les écritures.
**Contenu :**
- Configuration Stripe `bpc_…` avec `subscription_cancel.enabled = false`, utilisée par `create-portal-session`.
- Fonction `is_premium()` et trigger `enforce_premium_write()` sur les tables de contenu.
- Gratuit : lecture, profil, acceptation d'invitation, sortie de cercle. Premium : création/modification de contenu et transmission.
- Upsell « Premium requis » sur la création de cercle, l'envoi de message/média, les documents, albums, souvenirs, messages différés, contacts et kit.
- Démo locale exemptée via `app.bypass_premium`.
- Tests : Alice (gratuite) bloquée sur cercle et message ; Bob (Premium) autorisé.
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** livré. Les suppressions restent autorisées pour le nettoyage ; les réactions/favoris ont la règle serveur mais pas encore d'upsell dédié.

---

## Version 0.65 — 6 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-64), `supabase/functions/cancel-subscription`, `premium_repository.dart`, `premium_screen.dart`
**Modification :** résiliation encadrée de Premium.
**Contenu :**
- Edge Function `cancel-subscription` : autorise l'annulation pendant l'essai ou après `commitment_end` ; refuse avant avec un message daté.
- Bouton « Annuler l'essai » / « Résilier » dans l'écran Premium.
- Si l'engagement est en cours, affichage de la date de résiliation possible.
- Si une résiliation est déjà programmée, message dédié.
- Test backend : refus **403** pour Bob avant le 05/12/2027 ; essai de Camille toujours actif.
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** livré. Le portail Stripe doit encore être configuré sans annulation libre.

---

## Version 0.64 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `AGENTS.md`, `README.md`
**Modification :** point de reprise et état du projet.
**Contenu :**
- Phase 7 et Premium documentés avec l'essai de 15 jours, l'engagement 12 mois, les visites guidées et le kit.
- Procédure de reprise rapide : Supabase, Flutter, fonctions Stripe et `stripe listen`.
- Prochaines étapes : audit admin, portail Stripe sans annulation anticipée, page « Résilier », droits Premium sur les écritures, validation juridique.
**Statut :** pause de développement.

---

## Version 0.63 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-63), `supabase/migrations/20261229000000_guided_tours.sql`, `app/lib/features/tours/`, `app_shell.dart`, `app_router.dart`, `profile_screen.dart`, `app/test/guided_tour_test.dart`
**Modification :** visites guidées natives sur toutes les pages.
**Contenu :**
- Catalogue de visites : accueil, cercles, discussion, albums, histoire, documents, messages reçus, transmission, Premium, profil, notifications, recherche, administration.
- Affichage automatique à la première ouverture d'une page, une seule fois par profil (`tour_seen_pages`).
- Carte « Visites guidées » dans le profil : interrupteur **Visites automatiques** et rejeu à la demande.
- Overlay Flutter (pas intro.js), compatible web/mobile.
- Tests du catalogue et des routes.
- Vérifications : `flutter analyze` OK, `flutter test` 23/23, build web.
**Statut :** livré. Les visites sont des cartes explicatives, pas un spotlight élément par élément.

---

## Version 0.62 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-62), `supabase/migrations/20261228000000_premium_trial.sql`, `create-checkout-session`, `stripe-webhook`, `premium_repository.dart`, `premium_screen.dart`, `.env.example`
**Modification :** essai gratuit de 15 jours puis engagement de 12 mois.
**Contenu :**
- Checkout crée l'abonnement avec `trial_period_days = 15` (`TRIAL_DAYS`).
- La table `subscriptions` stocke `trial_end`.
- `commitment_start = trial_end`, `commitment_end = trial_end + 12 mois`.
- L'écran Premium affiche « Essai gratuit jusqu'au … » puis l'engagement.
- Le webhook reste la source de vérité.
- Vérifications : `flutter analyze` OK, `flutter test` 20/20, build web.
**Statut :** livré. La résiliation anticipée reste une règle applicative (portail Stripe à configurer sans annulation avant l'échéance).

---

## Version 0.61 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-61), `supabase/migrations/20261227000000_premium_stripe.sql`, `20261227001000_premium_status_fix.sql`, `supabase/functions/create-checkout-session`, `stripe-webhook`, `app/lib/features/premium/`, `app_config.dart`, `app_router.dart`, `profile_screen.dart`
**Modification :** abonnement Premium via Stripe Checkout et webhook.
**Contenu :**
- Tables `stripe_customers` et `subscriptions` ; RPC `my_premium_status()`.
- Edge Function `create-checkout-session` (client Stripe, session 10 €/mois, engagement 12 mois).
- Edge Function `stripe-webhook` (signature, activation, mise à jour, annulation, échec de paiement).
- Écran `/premium` : offre, avantages, statut actif, CTA Checkout, retours succès/annulation.
- Carte Premium dans le profil.
- Clé publique de test dans `AppConfig` ; secrets dans `supabase/functions/.env` ignoré par Git.
- Correction `is_premium = false` sans abonnement.
- Vérifications : RPC statut gratuit testé, `flutter analyze` OK, `flutter test` 20/20, build web.
**Statut :** code livré. Pour tester le paiement, renseigner `STRIPE_SECRET_KEY` et `STRIPE_WEBHOOK_SECRET`, puis servir les fonctions.

---

## Version 0.60 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-59, D-60), `supabase/migrations/20261225000000_continuity_kit_test.sql`, `20261226000000_onboarding.sql`, `continuity_kit_*`, `onboarding_*`, `home_screen.dart`, `pdf_text.dart`, `quill_pdf.dart`
**Modification :** test annuel du kit et introduction de bienvenue.
**Contenu :**
- Test du kit : collage des codes A/B, vérification XOR contre la clé courante, enregistrement de `last_tested_at` et `test_count`.
- Bouton « Tester le kit » et affichage du dernier test dans la carte.
- Onboarding en 3 écrans (cercles, souvenirs, transmission), passable, affiché une seule fois via `profiles.onboarding_completed_at`.
- Normalisation ASCII des textes PDF pour éviter les glyphes manquants (apostrophes courbes, puces, tirets).
- Vérifications : test backend du compteur, `flutter analyze` OK, `flutter test` 20/20, build web.
**Statut :** livré. L'onboarding n'est pas encore rejouable depuis le profil.

---

## Version 0.59 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-58), `continuity_kit_archive.dart`, `continuity_kit_card.dart`, `continuity_kit_repository.dart`, `continuity_kit_pdf.dart`, `legacy_messages_repository.dart`
**Modification :** archive chiffrée incluse dans le kit de continuité.
**Contenu :**
- Génération de `kit-donnees-chiffrees-vN.zip` en plus des deux PDF.
- `manifest.enc` : titres, dates, destinataires, enveloppes et métadonnées, chiffrés XChaCha20-Poly1305 avec la clé des messages.
- `pieces-jointes/<id>.enc` : pièces jointes déjà chiffrées, noms opaques.
- `LISEZ-MOI.txt` : procédure sans contenu sensible.
- La clé se reconstitue avec les parts A+B ; l’archive seule reste illisible.
- Le PDF de chaque part mentionne l’archive et la procédure.
- Vérifications : `flutter analyze` OK, `flutter test` 19/19, build web.
**Statut :** livré. La génération peut être longue avec de grosses vidéos.

---

## Version 0.58 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-57), `supabase/migrations/20261224000000_legacy_death_review.sql`, `legacy_admin_repository.dart`, `legacy_death_review_screen.dart`, `trusted_contacts_card.dart`, `trusted_contacts_repository.dart`, `profile_screen.dart`, `app_router.dart`, `notifications_screen.dart`
**Modification :** revue humaine de l'acte de décès avant la grâce.
**Contenu :**
- Colonne `profiles.is_admin` et métadonnées d'acte (`certificate_authority`, `certificate_reference`, `certificate_issued_on`).
- `report_legacy_death()` crée désormais des dossiers `pending` et exige l'autorité émettrice.
- RPC `pending_legacy_deaths()` et `review_legacy_death()` réservées aux admins.
- Validation → grâce de 14 jours + notification ; refus → dossier annulé + motif + notifications.
- Écran `/admin/deaths` : file d'attente, ouverture de l'acte signé, validation/refus.
- Carte « Administration » dans le profil si `is_admin`.
- Emails ajoutés : `legacy_death_pending`, `legacy_death_rejected`, `legacy_death_reviewed`.
- `alice@local.fr` est admin local pour tester.
- Test backend : dépôt `pending`, file admin, validation, grâce, notifications ; refus d'accès pour un non-admin.
- Vérifications : `flutter analyze` OK, `flutter test` 19/19, build web.
**Statut :** livré. La vérification reste humaine ; pas de registre officiel automatique.

---

## Version 0.57 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-56), `supabase/migrations/20261223000000_legacy_activity.sql`, `legacy_messages_repository.dart`, `app_shell.dart`, `notifications_screen.dart`
**Modification :** vérification d'activité à 30 / 60 / 90 jours.
**Contenu :**
- Table `legacy_activity` et RPC `touch_legacy_activity()` appelée à l'ouverture de l'application.
- RPC `check_legacy_activity()` : rappel à 30 j, second rappel à 60 j, prise de nouvelles auprès des contacts acceptés à 90 j.
- Aucun décès n'est déduit ; un retour d'activité remet le compteur à zéro.
- E-mails ajoutés aux types D-55 (`legacy_activity_30/60`, `legacy_contact_check`).
- Job quotidien `pg_cron` enrichi.
- Notifications routées vers « Mes mots pour demain » ou le profil.
- Test backend : les trois paliers déclenchent les bonnes notifications et les e-mails Mailpit.
- Vérifications : `flutter analyze` OK, `flutter test` 19/19, build web.
**Statut :** livré.

---

## Version 0.56 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-55), `supabase/migrations/20261222000000_legacy_email.sql`, `AGENTS.md`, `README.md`
**Modification :** e-mails de transmission via Mailpit.
**Contenu :**
- Extension `pg_net` et table `app_settings` (`legacy_mail_endpoint`, `app_base_url`, `legacy_email_enabled`).
- Trigger `AFTER INSERT` sur `notifications` pour `legacy_message`, `legacy_death_report` et `legacy_alive`.
- Envoi HTTP vers Mailpit (`http://host.docker.internal:55324/api/v1/send`), sans bloquer la transaction en cas de panne.
- Les e-mails notifient et renvoient vers l'application ; aucun contenu déchiffré n'est envoyé.
- Test : notification de libération insérée → e-mail « TEST EMAIL » reçu dans Mailpit pour `bob@local.fr`.
- Vérifications : `flutter analyze` OK, `flutter test` 19/19, build web.
**Statut :** livré en local. En production, remplacer l'endpoint par un fournisseur SMTP/API.

---

## Version 0.55 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-54), `supabase/migrations/20261221000000_continuity_kit.sql`, `continuity_kit_repository.dart`, `continuity_kit_pdf.dart`, `continuity_kit_card.dart`, `profile_screen.dart`, `app/test/continuity_kit_test.dart`
**Modification :** kit de continuité 2-de-2 avec deux parts PDF.
**Contenu :**
- Table `continuity_kits` (version, statut, contacts A/B) et RPC `create_continuity_kit()`.
- Génération locale de deux PDF distincts : part A pour le contact A, part B pour le contact B.
- Les parts sont dérivées de la clé par XOR (32 octets chacune) et **ne sont pas stockées** par la plateforme.
- Procédure incluse : 90 jours d'indisponibilité + document officiel, puis acte de décès + 14 jours pour les messages au décès.
- Régénération : l'ancienne version est révoquée, les anciennes parts ne fonctionnent plus.
- Carte « Kit de continuité » dans le profil, active seulement quand les deux contacts ont accepté.
- Tests : XOR des deux parts = clé, deux PDF distincts, versions 1 révoquée / 2 active.
- Vérifications : `flutter analyze` OK, `flutter test` 19/19, build web.
**Statut :** livré. Le kit ne contient pas encore l'export chiffré des messages ; la remise des PDF reste manuelle et doit être séparée.

---

## Version 0.54 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md` (D-53), `supabase/migrations/20261220000000_legacy_death.sql`, `20261220001000_legacy_certificates_policy_fix.sql`, `legacy_messages_repository.dart`, `legacy_messages_screen.dart`, `trusted_contacts_repository.dart`, `trusted_contacts_card.dart`, `notifications_screen.dart`
**Modification :** libération au décès avec acte officiel et grâce de 14 jours.
**Contenu :**
- Bucket privé `legacy-certificates` et policies de dépôt/lecture pour les contacts de confiance.
- RPC `report_legacy_death()` : acte obligatoire, dossier `grace` par message `on_death`, notification du propriétaire.
- RPC `confirm_legacy_alive()` : annulation de tous les dossiers en grâce, notification au contact.
- RPC `release_death_legacy_messages()` : libération après l'échéance, notification et journalisation ; planifiée avec la libération à date fixe.
- La libération à date fixe ignore désormais les messages `on_death`.
- Interface : alerte « Un décès a été signalé » avec bouton « Je suis en vie » ; carte contact de confiance avec dépôt d'acte et confirmation explicite.
- Notifications : un signalement ouvre « Mes mots pour demain », une confirmation « En vie » ouvre le profil.
- Vérifications backend : signalement, notification, annulation, libération après grâce, accès destinataire, refus non-autorisé.
- Vérifications : `flutter analyze` OK, `flutter test` 17/17, build web.
**Statut :** livré. Reste le kit de continuité, les e-mails Mailpit et la vérification officielle de l'acte.

---

## Version 0.53 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `app/lib/features/transmission/legacy_inbox_screen.dart`
**Modification :** écran « Messages reçus » plus clair et plus chaleureux.
**Contenu :**
- Fond ivoire/sable avec halos terracotta et sauge, au lieu du fond sombre du thème.
- En-tête illustré (boîte aux lettres) « Des mots pour vous ».
- Cartes de messages crème, accents terracotta, textes vert profond.
- État vide illustré (enveloppe) avec un message plus chaleureux.
- Vérifications : `flutter analyze` OK, `flutter test` 17/17, build web.
**Statut :** livré.

---

## Version 0.52 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `app/lib/features/transmission/legacy_inbox_screen.dart`, `app/lib/features/profile/profile_screen.dart`
**Modification :** mise en avant des messages reçus.
**Contenu :**
- Carte « Messages reçus » remontée en haut du profil, juste après l'en-tête.
- Grande carte illustrée (enveloppe), dégradé de couleurs, ombre et compteur.
- Libellé « Le dernier message » et bouton pleine largeur.
- La carte reste visible même sans message, pour rendre la destination identifiable.
- Vérifications : `flutter analyze` OK, `flutter test` 17/17, build web.
**Statut :** livré.

---

## Version 0.51 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `app/lib/features/documents/quill_markdown.dart`, `quill_pdf.dart`, `app/lib/features/transmission/legacy_document_export.dart`, `legacy_messages_screen.dart`, `legacy_inbox_screen.dart`, `app/test/quill_markdown_test.dart`, `pubspec.yaml`
**Modification :** export des documents Quill en PDF.
**Contenu :**
- Les pièces jointes `.quill.json` sont converties en `.pdf` au téléchargement.
- Mise en forme conservée : titres, gras, italique, barré, souligné, listes, citations, liens et blocs de code.
- Le fichier interne reste en Delta JSON chiffré pour l'édition et l'aperçu.
- Le nom affiché dans l'interface devient `.pdf`.
- Le double suffixe (`.json.json`, `.pdf.pdf`) est corrigé : le nom de base et l'extension sont passés séparément à `file_saver`.
- Tests : conversion Delta → Markdown, génération PDF (`%PDF`), export `.pdf`, fichier non Quill inchangé.
- Vérifications : `flutter analyze` OK, `flutter test` 17/17, build web.
**Statut :** livré.
**Prochaine étape :** libération au décès et kit de continuité.

---

## Version 0.50 — 5 décembre 2026

**Documents :** `CHANGELOG.md`, `supabase/migrations/20261219000000_legacy_release.sql`, `20261219001000_legacy_cron.sql`, `app/lib/features/transmission/legacy_inbox_screen.dart`, `legacy_messages_repository.dart`, `app_router.dart`
**Modification :** moteur de libération à date fixe et boîte de réception des messages reçus.
**Contenu :**
- RPC `release_due_legacy_messages()` : libère les messages échus, crée le dossier de livraison, notifie les destinataires et journalise la remise.
- Planification quotidienne via `pg_cron` (03:15).
- RPC `get_released_legacy_message()` et `get_released_legacy_key()` réservées aux destinataires d'un message libéré.
- RLS : message, pièces jointes et objets `legacy-media` accessibles aux destinataires après libération.
- Écran « Messages reçus » : liste, lecture du texte déchiffré, téléchargement des pièces jointes.
- Ports locaux décalés en 5532x (5432x réservés par Hyper-V) ; API sur `http://127.0.0.1:55321`.
- Vérifications : libération testée en base (statut, notification, accès destinataire, refus non-destinataire), `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** livré. Reste la libération au décès (grâce 14 jours) et le kit de continuité.
**Prochaine étape :** signalement du décès par un contact de confiance, acte, bouton « En vie », puis remise après grâce.

---

## Version 0.49 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `app/lib/features/transmission/legacy_media_menu.dart`, `legacy_composer_screen.dart`
**Modification :** menu complet de pièces jointes pour « Mes mots pour demain ».
**Contenu :**
- Menu « Ajouter un média ou un document » : fichier, photo (caméra), vidéo (caméra), audio en direct (micro + minuterie) et document Quill.
- Le document Quill produit un Delta JSON, chiffré comme les autres pièces jointes.
- Chaque élément rejoint la liste des pièces jointes du message, puis est chiffré XChaCha20-Poly1305 à l'enregistrement.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** livré. Phase 7 : reste le moteur de libération et le kit de continuité.

---

## Version 0.48 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `supabase/migrations/20261218000000_delete_legacy_message.sql`, `app/lib/features/transmission/`
**Modification :** suppression définitive d'un message différé.
**Contenu :**
- RPC `delete_legacy_message` (auteur uniquement) ; suppression en cascade des destinataires et pièces jointes.
- Les fichiers du bucket `legacy-media` sont retirés avant l'appel.
- Menu d'un message : « Supprimer », avec confirmation explicite.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** suppression livrée. Le document Quill en pièce jointe reste à brancher.
**Prochaine étape :** document Quill + capture photo/vidéo/audio dans le menu de pièce jointe, puis moteur de libération.

---

## Version 0.47 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `AGENTS.md`, `supabase/migrations/20261217000000_legacy_attachments.sql`, `app/lib/features/transmission/`
**Modification :** pièces jointes chiffrées de « Mes mots pour demain ».
**Contenu :**
- Migration : table `legacy_message_attachments` + bucket privé `legacy-media`, RLS auteur.
- Composeur : ajout d'un écrit, d'une image, d'une vidéo, d'un audio ou d'un document ; chaque fichier est chiffré en **XChaCha20-Poly1305** (nonce 24 octets) avant l'envoi.
- Détail d'un message : liste des pièces jointes, déchiffrement local et téléchargement du fichier en clair.
- Le texte et les pièces jointes utilisent le même service de clé Vault ; les anciens messages AES-GCM restent lisibles.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** pièces jointes livrées ; le moteur de libération reste à faire.
**Prochaine étape :** moteur de libération (date fixe / au décès, grâce 14 j), avec e-mails locaux via **Mailpit** (`http://127.0.0.1:8025/`).

---

## Version 0.46 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`, `AGENTS.md`, `app/lib/features/transmission/legacy_messages_repository.dart`
**Modification :** passage à XChaCha20-Poly1305 pour les messages différés.
**Contenu :**
- Les nouveaux messages sont chiffrés en **XChaCha20-Poly1305** (nonce 24 octets) au lieu d'AES-GCM.
- Les anciens messages AES-GCM restent lisibles : le déchiffrement choisit l'algorithme indiqué dans l'enveloppe.
- D-51 : XChaCha20-Poly1305 pour le texte et les futures pièces jointes ; clé par fichier + nonce unique par bloc prévus.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** livré.
**Prochaine étape :** pièces jointes chiffrées, puis moteur de libération.

---

## Version 0.45 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`, `AGENTS.md`, `README.md`, `landing/src/pages/index.astro`, `supabase/migrations/20261216000000_platform_legacy_key.sql`, `app/lib/features/transmission/`, `app/pubspec.yaml`
**Modification :** la clé des messages différés est gérée par la plateforme (D-50).
**Contenu :**
- Suppression de la clé locale : la clé AES-GCM est conservée dans **Supabase Vault**, chiffrée au repos, et récupérable sur n'importe quel appareil via `get_legacy_key`.
- Plus de perte des messages après un changement d'appareil ou un nettoyage du navigateur.
- **Conséquence assumée :** ce n'est plus un chiffrement de bout en bout. La plateforme peut techniquement déchiffrer ; la protection repose sur la politique d'accès (aucun écran de lecture, engagement de non-accès, accès technique réservé à la maintenance).
- Textes de l'application, décisions, README et **vitrine** mis à jour pour refléter cette limite sans surestimer la sécurité.
- Vérifications : `get_legacy_key` testé (même clé retournée deux fois), `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** livré.
**Prochaine étape :** moteur de libération (date fixe / au décès, grâce 14 j) et kit de continuité.

---

## Version 0.44 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `AGENTS.md`, `app/pubspec.yaml`, `app/lib/features/transmission/`, `app/lib/router/app_router.dart`, `app/lib/features/profile/profile_screen.dart`
**Modification :** démarrage de « Mes mots pour demain » — messages différés chiffrés.
**Contenu :**
- Composeur : titre, message, date de remise, mode « à une date » / « au décès », sélection des destinataires parmi les membres des cercles.
- Chiffrement **AES-GCM sur l'appareil** : le texte est chiffré avant stockage dans `content_envelope` ; la clé reste dans le stockage local et n'est jamais envoyée au serveur.
- Liste des messages : statut, date, mode, destinataires, aperçu déchiffré localement, annulation.
- Profil : carte « Mes mots pour demain » avec accès à la liste.
- Routes : `/transmission/mots` et `/transmission/mots/nouveau`.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web, flux RLS brouillon → destinataires → scellé testé via API.
**Statut :** écriture et conservation chiffrée livrées ; la libération automatique reste à implémenter.
**Prochaine étape :** moteur de libération (date fixe, au décès, grâce 14 j) et kit de continuité.

---

## Version 0.43 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `AGENTS.md`, `app/lib/features/search/`, `app/lib/router/app_router.dart`, `app/lib/features/home/home_screen.dart`
**Modification :** recherche globale dans l'application.
**Contenu :**
- Écran `/search`, accessible par l'icône loupe de l'accueil.
- Recherche dans les **messages**, **documents**, **souvenirs** et **albums** (titre, récit, description, corps des messages).
- Résultats dédupliqués, avec type, cercle/auteur et lien direct vers le contenu.
- RLS appliquée : seuls les contenus accessibles à l'utilisateur remontent.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** livré.
**Prochaine étape :** messages différés (« Mes mots pour demain ») avec chiffrement, puis kit de continuité.

---

## Version 0.42 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`, `AGENTS.md`, `supabase/migrations/20261215000000_trusted_contacts_acceptance.sql`, `app/lib/features/transmission/`, `app/lib/features/profile/profile_screen.dart`
**Modification :** démarrage de la Phase 7 — contacts de confiance.
**Contenu :**
- D-49 : deux contacts de confiance (parts A/B), désignation par nom + e-mail, acceptation explicite.
- Migration : `status`/`accepted_at` sur `trusted_contacts`, RPC `designate_trusted_contact` et `respond_trusted_contact`, notification au contact et au propriétaire.
- Profil : carte « Contacts de confiance » avec les deux parts, statut (en attente/accepté/refusé), remplacement et retrait.
- Le contact rattaché à un compte voit l'invitation dans son profil et peut accepter ou refuser ; les contacts externes restent en attente.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web, désignation testée via API (part A → Camille, statut en attente).
**Statut :** socle des contacts de confiance livré.
**Prochaine étape :** messages différés (« Mes mots pour demain »), puis kit de continuité.

---

## Version 0.41 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `app/lib/features/memories/circle_export_service.dart`
**Modification :** les vidéos et audios du chat sont intégrés dans le transcript HTML.
**Contenu :**
- Les vidéos utilisent un lecteur `<video controls>` intégré (plus de simple lien).
- Les fichiers audio utilisent un lecteur `<audio controls>`.
- Les images restent affichées inline ; les autres fichiers gardent un lien de téléchargement.
- Styles dédiés aux lecteurs vidéo/audio dans le HTML exporté.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** livré.
**Prochaine étape :** Phase 5 (IA) ou Phase 7 (transmission).

---

## Version 0.40 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `AGENTS.md`, `app/lib/features/memories/circle_export_service.dart`, `app/lib/features/memories/albums_screen.dart`, `app/lib/features/messaging/messaging_repository.dart`
**Modification :** la discussion du cercle est incluse dans l'export, en HTML.
**Contenu :**
- Transcript **`chat/chat.html`** : messages groupés par date, auteur, heure, texte, médias et réactions, avec une mise en page lisible aux couleurs de la marque.
- Médias du chat copiés dans `chat/media/` et référencés dans le HTML ; les documents partagés renvoient vers `documents/`.
- `MessagingRepository.fetchAllMessages` remonte tout l'historique par pages de 100.
- Le manifeste `souvenirs.json` inclut désormais le nombre de messages et le fichier du chat ; le message de bilan affiche les messages.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** livré.
**Prochaine étape :** Phase 5 (IA) ou Phase 7 (transmission).

---

## Version 0.39 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `app/lib/features/memories/albums_screen.dart`
**Modification :** recherche et filtre favoris dans les albums.
**Contenu :**
- Champ de recherche dans l'écran Albums : filtre sur le titre et la description.
- Filtre **« Favoris »** pour n'afficher que les albums aimés.
- Compteur et état vide adaptés (« Aucun album trouvé » avec suggestion).
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** livré.
**Prochaine étape :** Phase 5 (IA) ou Phase 7 (transmission).

---

## Version 0.38 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `AGENTS.md`, `app/lib/features/memories/circle_export_service.dart`, `app/lib/features/memories/albums_screen.dart`
**Modification :** export complet des souvenirs du cercle.
**Contenu :**
- Bouton d'export dans l'écran Albums : confirmation, puis archive ZIP contenant tous les albums, photos, vidéos, souvenirs et documents du cercle.
- Arborescence claire : `albums/<album>/…`, `souvenirs/…`, `documents/…` + `souvenirs.json` (manifeste complet).
- Les documents sont exportés en `.txt` et leur Delta Quill est conservé dans le manifeste.
- Modale de progression bloquante (album par album) et message de bilan.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** livré.
**Prochaine étape :** recherche dans les albums, puis Phase 5 (IA) ou Phase 7 (transmission).

---

## Version 0.37 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`, `AGENTS.md`, `supabase/migrations/20261214000000_album_social.sql`, `supabase/seed.sql`, `app/lib/features/memories/`
**Modification :** favoris et commentaires sur les albums.
**Contenu :**
- D-48 : un favori par personne et par album, commentaires visibles par le cercle et supprimables par leur auteur.
- Migration `album_favorites` / `album_comments` avec RLS.
- Cartes d'album : boutons **« J’aime »** et **« Commenter »** avec compteurs.
- Feuille de commentaires : liste, auteur, date, envoi, suppression de ses propres commentaires.
- Mode démo : chaque album reçoit un favori et un commentaire.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web, seed/purge validés.
**Statut :** livré.
**Prochaine étape :** export complet du cercle, recherche dans les albums, puis Phase 5 (IA) ou Phase 7 (transmission).

---

## Version 0.36 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `app/lib/features/memories/story_screen.dart`
**Modification :** recherche et filtre favoris dans « Notre histoire ».
**Contenu :**
- Champ de recherche dans la timeline : filtre sur le titre et le récit, avec bouton d'effacement.
- Filtre **« Favoris »** dans la barre d'années : n'affiche que les souvenirs marqués d'un cœur.
- Les filtres se combinent (année + favoris + recherche) ; le compteur affiche les souvenirs visibles sur le total.
- État vide adapté : « Aucun souvenir trouvé » avec suggestion de changer de filtre.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** livré.
**Prochaine étape :** commentaires/favoris sur les albums, export complet du cercle.

---

## Version 0.35 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`, `AGENTS.md`, `supabase/migrations/20261213000000_memory_social.sql`, `supabase/seed.sql`, `app/lib/features/memories/`
**Modification :** favoris et commentaires sur les souvenirs de « Notre histoire ».
**Contenu :**
- D-47 : chaque membre peut marquer un souvenir comme **favori** (un seul par personne) et le **commenter**.
- Migration : `memory_favorites` (clé primaire souvenir + utilisateur) et `memory_comments`, RLS cercle, suppression d'un commentaire par son auteur.
- Timeline : compteurs favoris/commentaires sur chaque carte, bouton cœur et bouton commentaires, avec libellés visibles **« J’aime »** et **« Commenter »**.
- Les actions favori/commentaire sont aussi disponibles dans la modale de lecture d’un souvenir.
- Feuille de commentaires : liste des messages, auteur, date, suppression de ses propres commentaires, champ d'envoi.
- Mode démo : chaque souvenir reçoit un favori et un commentaire.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, seed/purge validés.
**Statut :** livré.
**Prochaine étape :** recherche dans Notre histoire, commentaires/favoris sur les albums, export complet du cercle.

---

## Version 0.34 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `app/lib/features/memories/story_screen.dart`, `app/lib/features/memories/album_detail_screen.dart`
**Modification :** « Notre histoire » passe en timeline visuelle.
**Contenu :**
- Timeline verticale : ligne dégradée terracotta → sauge, point par souvenir, années en grands caractères.
- Filtre par année (chips « Toutes » + années disponibles).
- Sur grand écran, les cartes alternent gauche/droite autour de la ligne ; sur mobile, une seule colonne.
- Animations d'entrée décalées, aperçu photo, auteur, et **modale de lecture complète** au clic.
- Suppression toujours accessible via le menu de la carte.
- Correctif de compilation sur l'export ZIP (encodeur non nul).
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** livré.
**Prochaine étape :** commentaires/favoris/recherche dans les albums, export complet du cercle.

---

## Version 0.33 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`, `AGENTS.md`, `README.md`, `supabase/migrations/20261212000000_albums_memories.sql`, `supabase/seed.sql`, `app/lib/features/memories/`, `app/lib/router/app_router.dart`, `app/lib/features/family/circle_detail_screen.dart`, `app/pubspec.yaml`
**Modification :** Phase 4 — souvenirs de cercle : albums photo/vidéo, « Notre histoire », stockage et export.
**Contenu :**
- D-46 : albums et souvenirs rattachés au cercle, consultables et enrichis par tout membre.
- Migration : tables `albums`, `album_items` et `memories` avec RLS ; `can_read_media_asset` étendu aux albums/souvenirs (les URL signées restent privées au cercle) ; RPC `circle_storage_usage`.
- Écran **Albums** : liste, création, stockage utilisé (sur 250 Go), accès à « Notre histoire ».
- Écran **Album** : grille photo/vidéo, ajout de médias (upload Storage + `media_assets`), aperçu, retrait, **export ZIP** (médias + `album.json`).
- Écran **Notre histoire** : souvenirs datés (titre, récit, photo facultative, auteur), ajout et suppression.
- Fiche du cercle : carte « Souvenirs du cercle » avec accès aux albums et à Notre histoire.
- Mode démo : chaque famille reçoit un album et deux souvenirs datés.
- Vérifications : `flutter analyze` OK, `flutter test` 13/13, build web, seed de démo (5 albums, 10 souvenirs) et purge validés.
**Statut :** Phase 4 MVP livrée.
**Prochaine étape :** commentaires/favoris/recherche dans les albums, export complet du cercle, puis Phase 5 (IA) ou Phase 7 (transmission).

---

## Version 0.32 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `AGENTS.md`, `supabase/migrations/20261211000000_realtime_invitations.sql`, `app/lib/features/messaging/`, `app/lib/features/family/`
**Modification :** finitions messagerie — temps réel, discussions privées depuis les membres, invitations en attente avec renvoi.
**Contenu :**
- **Temps réel** : `messages`, `message_reactions` et `notifications` publiés dans Supabase Realtime (`replica identity full`). Le chat affiche les nouveaux messages/réactions sans rafraîchir, marque la conversation lue et revient en bas si on y était. La liste des discussions se met aussi à jour à l'arrivée d'un message.
- **Messages privés 1-à-1** : bouton « Discuter en privé » sur chaque membre d'un cercle (hors soi-même), ouvre ou crée la conversation directe correspondante.
- **Invitations en attente** : la fiche du cercle liste les invitations non acceptées (e-mail, rôle, expiration) avec un bouton **Renvoyer** qui prolonge de 14 jours (`invitations.last_sent_at`, RPC `resend_invitation`, owner/admin uniquement).
- Vérifications : message inséré par un autre membre visible en direct sans rechargement ; `flutter analyze` OK, `flutter test` 13/13, build web.
**Statut :** backlog messagerie terminé.
**Prochaine étape :** Phase 4 (souvenirs/albums) ou tutoriels de prise en main.

---

## Version 0.31 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`, `AGENTS.md`, `supabase/seed.sql`, `app/assets/demo/`, `app/lib/features/demo/`, `app/lib/features/messaging/`, `app/lib/features/documents/`, `app/lib/features/home/home_screen.dart`, `app/pubspec.yaml`
**Modification :** mode démonstration local (5 familles, invités, contenus, notifications) avec purge, correction de l'aperçu des documents du chat et fluidification de l'entrée dans une discussion.
**Contenu :**
- **Mode démo** : boutons « Créer la démo » et « Purger » dans l'accueil (section « Outils de test », visible uniquement en local). La démo génère 5 familles complètes (rôles owner/admin/member/guest), 11 profils de démonstration, 46 messages (texte, photos, vidéos, documents partagés), 10 documents, des réactions, 2 invitations en attente, 2 discussions privées et 8 notifications.
- Les médias fournis ont été allégés et intégrés dans `app/assets/demo/` (10 photos redimensionnées, 2 vidéos, 10 textes). Ils sont envoyés dans le bucket privé `media` au moment de la démo.
- Les fonctions `demo_seed` / `demo_purge` vivent dans `supabase/seed.sql` (local uniquement, jamais une migration de production) et refusent de s'exécuter si l'hôte n'est pas localhost. « Purger » supprime les familles de démo, les médias Storage, les conversations privées et les notifications associées, sans toucher aux cercles personnels.
- **Correctif** : la carte d'un document partagé dans le chat ouvre désormais un **aperçu en modale** (chargement + erreur explicites) au lieu de quitter la discussion. « Modifier » ouvre l'**éditeur riche dans une seconde modale**, sans changer de page ; l'enregistrement met à jour le document du cercle et l'aperçu se recharge.
- **Performance** : les URL signées des médias sont demandées en une seule requête (au lieu d'une par média), les réponses citées et réactions sont chargées en parallèle, les animations d'entrée par message sont retirées et chaque bulle est isolée dans un `RepaintBoundary` — l'entrée dans une discussion est nettement plus fluide.
- Vérifications : `flutter analyze` sans erreur, `flutter test` 13/13, build web, démo créée et purgée en conditions réelles dans le navigateur (familles, médias, documents, réactions, notifications), flux SQL validé.
**Statut :** fonctionnalités livrées et vérifiées en local.
**Prochaine étape :** test utilisateur du mode démo, puis Phase 4 (souvenirs/albums).

---

## Version 0.30 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`, `AGENTS.md`, `supabase/migrations/20261209000000_circle_moderation.sql`, `app/lib/features/family/`, `app/lib/features/messaging/`, `app/lib/features/documents/`, `app/test/documents_test.dart`
**Modification :** modération des cercles, réactions uniques, création de documents depuis le chat, documents visibles sous les cercles et raffinement visuel de la discussion.
**Contenu :**
- D-42 : modération des cercles. Tout membre non propriétaire peut **quitter** un cercle (RPC `leave_circle`) ; owner/admin peuvent **retirer** un membre (RPC `remove_circle_member`). Un admin ne peut pas retirer un autre admin ni le propriétaire ; le propriétaire ne peut pas quitter (il supprime le cercle). La RLS interdit aussi ces suppressions directes. Quitter ou être retiré supprime l'accès au salon de discussion (trigger `circle_members_remove_chat`).
- D-43 : **une seule réaction par utilisateur et par message**. La clé primaire de `message_reactions` devient `(message_id, user_id)` ; la RPC `set_message_reaction` remplace l'ancienne réaction dans une seule transaction (ou la retire si l'utilisateur retape le même emoji). L'interface le rappelle dans la feuille « Réagir ».
- D-44 : **création d'un document depuis le chat**. La modale de pièce jointe propose « Écrire un document » : titre + éditeur riche Quill, puis création dans le cercle et partage dans la discussion en une action. Accès multiples pour être visible : icône directe dans la barre de saisie (écrans ≥ 320 px), amorce « ✍️ Écrire un document » dans le fil et la carte d'introduction, et boutons dans la fiche d'infos de la discussion. Le titre est facultatif : à défaut, la première ligne du texte sert de titre ; les erreurs de création et de partage sont désormais distinctes et explicites.
- Liste des cercles : chaque carte affiche ses documents récents sous le dernier message ; un appui ouvre un **aperçu en modale** (lecture seule) avec accès à l'éditeur. Menu d'actions par cercle : renommer, quitter, supprimer.
- Détail du cercle : bouton « Retirer du cercle » sur les membres (selon le rôle) et « Quitter le cercle » en bas de page.
- Design de la discussion : les bulles de médias et de documents ne prennent plus le vert de marque (fond ivoire/neutre, bord discret) ; tuiles de fichiers, lecteur audio et carte de document harmonisés ; pastilles de réaction plus compactes ; images arrondies ; bulles ajustées à leur contenu (plus de grand vide à droite) ; horodatage et réactions discrets.
- Responsive : cartes de cercle qui placent les actions sous le texte sur écran étroit, en-têtes `PageIntro` et connexion qui réduisent la typographie, modales dont les boutons passent à la ligne.
- Tests : `documents_test.dart` (format Delta et aperçu en modale). Flux backend rejoué : départ, retrait, refus admin/propriétaire, perte du salon, réaction unique.
- Vérifications : `flutter analyze` sans erreur, `flutter test` 12/12, build web, contrôle visuel desktop et mobile (liste des cercles, pastilles documents, aperçu, chat, média, réactions, éditeur).
**Statut :** fonctionnalités livrées et vérifiées en local ; reste le test UI par le propriétaire.
**Prochaine étape :** test UI, puis Phase 4 (souvenirs/albums) ou peaufiner les tutoriels de prise en main.

---

## Version 0.29 — 4 décembre 2026

**Documents :** `CHANGELOG.md`, `DECISIONS.md`, `AGENTS.md`, `supabase/migrations/20261207000000_documents.sql`, `supabase/migrations/20261208000000_document_chat.sql`, `app/lib/features/documents/`, `app/lib/features/messaging/`, `app/lib/features/family/circle_detail_screen.dart`, `app/lib/main.dart`, `app/lib/router/app_router.dart`, `app/lib/ui/`, `app/lib/theme/`, `app/pubspec.yaml`, `app/test/`
**Modification :** module Documents familiaux (texte riche) + partage dans le chat du cercle (D-40, D-41) + finitions visuelles et respect de « réduire les animations ».
**Contenu :**
- D-40 et D-41 enregistrées (registre v0.25) : documents rattachés au cercle, créés et modifiés par tout membre ; partage dans le chat par **référence vivante** (pas une copie).
- Migration 007 : table `documents` (titre, contenu JSONB au format Delta de Quill, `created_by`/`updated_by`, `updated_at` automatique), index par cercle, RLS complète (lecture, création, modification et suppression réservées aux membres).
- Migration 008 : type de message `document` (`document_id` + contrainte `messages_content_check`), trigger `validate_document_message` (refus d'un partage hors du cercle ou en conversation privée), RPC `share_document_in_circle_chat`, notification « A partagé un document », suppression en cascade des cartes quand le document est supprimé.
- Application : écran « Documents du cercle » (liste, création, partage), éditeur Quill (titre, barre d'outils, enregistrement, modification, suppression, sauvegarde avant partage), carte document cliquable dans le chat, accès depuis le détail du cercle, routes `/circles/:circleId/documents` et `/circles/:circleId/documents/:documentId`.
- Localisation : application forcée en français + délégués `FlutterQuillLocalizations`, Material, Widgets et Cupertino. Sans le délégué Quill, l'éditeur plantait au premier rendu (« FlutterQuillLocalizations instance is required »).
- Refonte UI : `app_motion.dart` (durées et effets désactivés si « réduire les animations »), `LivelyIcon` (survol/appui), `HoverShine` (CTA), navigation persistante `AppShell`, en-têtes et thèmes harmonisés, boutons retour avec `fallbackLocation` pour les liens directs web.
- Tests : `button_layout_test` (boutons bornés en hauteur et dans un dialogue), `lively_icon_test` (le tap atteint bien le bouton parent), `quill_localization_test` (traductions Quill), `svg_test` mis à jour.
- Vérifications : `flutter analyze` sans erreur, `flutter test` 8/8, flux backend complet rejoué sur la stack locale — membre vs non-membre, création/modification/suppression, partage dans le chat, refus en conversation privée, cascade de la carte.
**Statut :** module Documents terminé et vérifié en local ; reste le test UI par le propriétaire.
**Prochaine étape :** test UI (création, édition, partage), puis backlog modération des cercles (quitter/retirer un membre) ou Phase 4 (souvenirs).

---

## Version 0.28 — 2 décembre 2026

**Documents :** `CHANGELOG.md`, `app/lib/theme/app_theme.dart`, `app/lib/main.dart`, `app/lib/features/messaging/`, `app/lib/features/home/`, `app/lib/features/auth/`, `app/pubspec.yaml`, `theme.txt`
**Modification :** finitions Phase 3 (lecteurs multimédias, légendes, édition/suppression, réactions, recherche) + intégration FlexColorScheme + refonte visuelle.
**Contenu :**
- Lecteurs intégrés dans le chat : audio compact (play/pause, progression, temps) via `just_audio`/`audioplayers`, lecteur vidéo via `video_player`, repli sur tuile fichier si format illisible.
- Légendes sur tous les médias : fenêtre « Joindre un fichier » avec aperçu image + champ légende ; les messages vocaux demandent aussi une légende après enregistrement ; « Message vocal » affiché au lieu du nom technique.
- Édition de message (auteur uniquement) : option « Modifier » dans le menu appui long, mention « modifié · » sous l'heure ; fonctionne aussi sur la légende d'un média.
- Suppression de média complète : le fichier storage est effacé en plus du masquage du message.
- Réactions aux messages : rangée d'emojis ❤️😂👍😮😢🙏 dans le menu appui long, pastilles emoji+compteur sous la bulle, tap pour basculer sa réaction ; RLS vérifiée (on ne peut pas retirer la réaction d'autrui).
- Recherche : icône loupe dans le chat (filtre texte/nom de fichier côté client) et champ de recherche dans la liste des discussions.
- Thème : `flex_color_scheme` + `cupertino_ui` intégrés (structure du fichier `theme.txt`, schéma `jungle` adapté à la palette de marque), mode sombre `ThemeMode.system`.
- Refonte visuelle : en-tête d'accueil en dégradé vert avec halos, tuiles du menu à icônes dégradées, écrans connexion/inscription sur fond dégradé ivoire→sauge avec illustration, icônes cercles/discussions en dégradé.
**Statut :** Phase 3 quasi complète.
**Prochaine étape :** tests UI par le propriétaire, puis Phase 4 (souvenirs/albums) ou finitions (quitter cercle, retirer membre, messages privés 1-à-1 depuis la liste des membres).

---

## Version 0.27 — 2 décembre 2026

**Documents :** `CHANGELOG.md`, `supabase/migrations/20261202000000_messaging.sql`, `20261202010000_storage.sql`, `20261202020000_fix_last_message.sql`, `20261202030000_media_select_fix.sql`, `app/`
**Modification :** démarrage de la Phase 3 — communication (messagerie, médias, notifications).
**Contenu :**
- Purge des données de test de la Phase 2 (comptes, cercles, invitations) avant reprise.
- Schéma messagerie (migration 005) : `conversations` (kind `circle`/`direct`), `conversation_members` (avec `last_read_at`), `messages` (texte/média, réponse citée, suppression douce, édition), `media_assets`, `message_reactions`. RLS complet : un admin ne lit jamais les messages d'autrui (CDC §3) ; helpers `is_conversation_member` et `can_read_media_asset` en security definer.
- Synchronisation automatique : salon de cercle créé à la demande (`get_or_create_circle_conversation`), membres du cercle ajoutés au salon (trigger), conversation directe 1-à-1 réservée aux cercles communs (`get_or_create_direct_conversation`), `my_conversations` (titre, dernier message, non-lus), `mark_conversation_read`.
- Notifications automatiques à chaque message (trigger `notify_new_message`) avec payload `conversation_id`.
- Bucket Storage privé `media` : upload dans le dossier `{uid}/`, lecture propriétaire ou membre de conversation (`can_read_media_asset`), URL signées 1 h.
- Correctifs en route : `last_message_at` renseigné par le trigger ; policy SELECT de `media_assets` simplifiée (le check propriétaire direct passe là où la fonction security definer échouait sur INSERT…RETURNING).
- Application Flutter : écrans « Discussions » (liste avec badges non-lus) et « Chat » (bulles, réponses citées, pièces jointes image/vidéo/audio/fichier via file_picker, suppression douce, marquage lu) ; tuiles « Discussions » et « Notifications » sur l'accueil ; bouton « Ouvrir la discussion » dans le détail cercle ; écran « Notifications» (liste, tout marquer lu, navigation vers la discussion).
- Tests de bout en bout via API : création cercle → invitation → acceptation → salon → messages texte et média → notifications → URL signée — tous validés.
- Suite du 2 décembre : zoom plein écran + téléchargement pour les images (InteractiveViewer, FileSaver) ; bouton de téléchargement sur toutes les pièces jointes ; **enregistreur de messages vocaux** dans le chat (record 7 — codec détecté automatiquement opus/mp4/wav selon le navigateur, envoi en audio). Correctif : `startStream` n'accepte que pcm16bits sur le web → passage par `start()`/`stop()` + récupération des octets depuis la blob URL.
**Statut :** en cours — Phase 3 (réactions et recherche dans les conversations non encore exposées dans l'UI ; lecteur audio/vidéo intégré à venir).
**Prochaine étape :** tests UI du chat par le propriétaire, puis enregistreur audio, lecteur audio/vidéo intégré, réactions et recherche dans les conversations ; finitions Phase 2 (quitter cercle, retirer membre).

---

## Version 0.26 — 1er décembre 2026

**Documents :** `CHANGELOG.md`, `supabase/migrations/20261201000000_init_schema.sql`, `app/`
**Modification :** démarrage de la Phase 1 — fondations (base de données + application Flutter).
**Contenu :**
- Schéma PostgreSQL initial (11 tables) : profiles, circles, circle_members, invitations, trusted_contacts (parts de kit 2-de-2), legacy_messages / legacy_recipients / legacy_cases / legacy_delivery_logs (modèle D-36 : date de remise obligatoire, mode « au décès », grâce 14 j, bouton « En vie »), notifications, audit_logs append-only. Row Level Security activé sur toutes les tables ; fonctions de permission `security definer` (circle_role, is_circle_member, shares_circle_with, is_legacy_message_author, is_released_message_recipient).
- Trigger `handle_new_user` : création automatique du profil à l'inscription.
- Application Flutter créée dans `app/` : Riverpod 3 + GoRouter + supabase_flutter ; design system reprenant les tokens de la vitrine (ivoire, vert #263F39, terracotta #C47D62, Fraunces/Inter) ; écrans de connexion et d'inscription branchés sur Supabase Auth ; routeur avec garde d'authentification.
- Vérifications : `flutter analyze` propre, build web OK, test smoke OK, inscription + création de profil + lecture RLS testés sur la stack locale.
- Phase 2 (familles) : migrations 002-004 — RPC `accept_invitation` / `decline_invitation` (security definer, validation e-mail + expiration), RPC `create_circle` atomique (contournement de la policy SELECT sur RETURNING), RPC `my_pending_invitations` (la RLS masque le cercle à l'invité). Écrans Flutter : profil (nom affiché), mes cercles (liste + création), détail cercle (membres + invitation owner/admin), invitations reçues (accepter/refuser). Flux complet testé en local : création → invitation → acceptation → membership.
- Session de test UI en direct (soir du 1er décembre) :
  - Correctif : section « Inviter un proche » invisible — le rôle n'est plus lu via un provider intermédiaire (`circleInfoProvider`) qui pouvait échouer silencieusement, mais directement dans la liste des membres (`isSelf`).
  - Correctif : crash « BoxConstraints forces an infinite width » — `minimumSize: Size.fromHeight(52)` du thème imposait une largeur infinie aux boutons dans un `Row` ; bouton « Inviter » enveloppé dans `Flexible`.
  - Rafraîchissement dynamique : providers famille passés en `autoDispose` (rechargement à chaque visite) + `RefreshIndicator` (tirer pour actualiser) sur « Mes cercles » et « Invitations ».
  - Refonte de l'écran d'accueil : en-tête éditorial, titre serif, tuiles de menu arrondies aux couleurs de la vitrine, badge d'invitations.
  - Illustrations vectorielles unDraw (licence libre, pas d'attribution) ajoutées dans `app/assets/illustrations/` et recolorées sur la palette du projet (vert/terracotta) ; `flutter_svg` ajouté ; visuels sur l'accueil, les états vides (cercles, invitations) et l'inscription.
  - Test en conditions réelles : invitation envoyée par Ludovic à `aurore@local.fr` dans le cercle « FamilleFrMadinina ».
  - Point d'attention : les illustrations ne se sont pas affichées chez le propriétaire lors du test — assets vérifiés dans le bundle et test widget OK ; cause probable : cache navigateur (à confirmer en navigation privée).
**Statut :** en cours — Phase 2.
**Prochaine étape :** purger les données de test locales (comptes ludovic@/aurore@/test-ui@local.fr, cercles, invitations) ; finitions Phase 1/2 (tests RLS avancés, Edge Functions du kit de continuité), puis Phase 3 (communication : messagerie, photos, audios, vidéos, notifications).

---

## Version 0.25 — 1er décembre 2026

**Documents :** `DECISIONS.md`, `CHANGELOG.md`, `Fichier 06 — 05_MESSAGES_ET_TRANSMISSION.md.md`, `Fichier 11 — 10_ENVIRONNEMENT_TEST_ET_DONNEES_FICTIVES.md.md`, `Fichier 02 — 01_CAHIER_DES_CHARGES.md.md`, `LANDING_PAGE_BRIEF_ET_TEXTES.md`, `landing/`, `Docs/AVANT_MISE_EN_PRODUCTION.md`
**Modification :** simplification du modèle de transmission, du kit de continuité et suppression du fonds de dotation.
**Contenu :**
- D-36 : transmission simplifiée — date de remise obligatoire, 4 relances avant la date, option « au décès » par message (signalement d'un contact + acte de décès + grâce de 14 jours), bouton « En vie » qui suspend sans jamais déclencher. Jamais de livraison sur le seul silence.
- D-37 : conservation des messages différés jusqu'à libération, plancher ramené de 30 à 5 ans, financée par les revenus d'exploitation.
- D-38 : kit de continuité sans avocat ni coffre bancaire — les deux contacts de confiance détiennent chacun une part ; libération automatique après 90 jours d'indisponibilité et document officiel.
- D-39 : fonds de dotation supprimé (remplace D-21 et D-21b) ; D-09, D-22, D-04 à D-07 révisées ou précisées en conséquence.
- Fichier 06 aligné sur D-36 ; scénarios de test de transmission mis à jour ; CDC §7 aligné ; brief et landing page corrigés (retrait du fonds et de l'avocat, plancher 5 ans, photo bougie retirée).
- `Docs/AVANT_MISE_EN_PRODUCTION.md` créé : checklist bloquants avant lancement (juridique, sécurité, transmission, continuité, paiements, RGPD, IA, tests, exploitation, stores).
- Landing page : section « Témoignages » ajoutée après « Une lettre pour plus tard » — témoignages réels de Ludovic (petit-fils de Julie E., grand-mère ; neveu d’une tante partie à 67 ans), recueillis avec accord ; chaque témoignage illustré d’une photo (mains — Danie Franco ; chambre d’hôpital — Irshad Pathan, Unsplash) ; crédits photo mis à jour (7 photographies).
**Statut :** décisions validées par le propriétaire.
**Prochaine étape :** achèvement de l'alignement documentaire (CDC), puis démarrage du développement par phases.

---

## Version 0.24 — 1er décembre 2026

**Documents :** `DECISIONS.md`, `CHANGELOG.md`, `LANDING_PAGE_BRIEF_ET_TEXTES.md`, `landing/`
**Modification :** vitrine statique sans collecte créée et préparée pour GitHub Pages.
**Contenu :**
- D-35 : publication d'une vitrine statique sans formulaire, compte, liste d'attente, analytics ni cookie de mesure ; D-34 reste en vigueur pour toute collecte.
- Vitrine Astro en français : accueil, mentions légales, politique de confidentialité et accessibilité.
- Identité visuelle ivoire, vert, terracotta, sauge et sable ; Fraunces + Inter auto-hébergées ; illustration SVG originale.
- Aucun formulaire, aucun analytics, aucun cookie de mesure ; contact par e-mail uniquement.
- Accessibilité : lien d'évitement, navigation clavier, menu mobile avec `aria-expanded`, FAQ native, contrastes renforcés, `prefers-reduced-motion` et ancres avec décalage d'en-tête.
- Audit Lighthouse mobile du 1er décembre 2026 : 100/100 en accessibilité, 100/100 en bonnes pratiques et 100/100 en SEO. Contrôle automatisé, ne remplace pas un audit manuel.
- Workflow GitHub Actions, `landing/README.md` et `.nojekyll` ajoutés.
- Adresse `contact@laviequibouscule.fr` centralisée dans `landing/src/config.ts` ; boîte à créer avant diffusion.
- Brief passé en version 0.9 : note de révision D-35, porte de publication et checklist alignées.
**Statut :** vitrine prête à déployer ; mentions légales provisoires ; collecte et liste d'attente suspendues.
**Prochaine étape :** activer GitHub Pages, créer le domaine et la boîte e-mail, compléter les mentions légales, puis reprendre la liste d'attente après décision juridique.

---

## Version 0.23 — 1er décembre 2026

**Documents :** `DECISIONS.md`, `LANDING_PAGE_BRIEF_ET_TEXTES.md`
**Modification :** publication suspendue jusqu'au cadre juridique.
**Contenu :**
- D-34 : aucune mise en ligne, aucun formulaire et aucune collecte d'e-mails avant le choix de la structure juridique et la validation des mentions légales.
- Porte de publication ajoutée au cadre juridique du brief.
- Ordre de développement, checklist et journal de validation mis à jour.
- Maquettes et code possibles en local, sans déploiement.
- Aucun code produit.
**Statut :** brief en version 0.8, à valider.
**Prochaine étape :** maquettes desktop et mobile, puis reprise de la publication après décision juridique.

---

## Version 0.22 — 1er décembre 2026

**Documents :** `DECISIONS.md`, `LANDING_PAGE_BRIEF_ET_TEXTES.md`
**Modification :** domaine principal retenu.
**Contenu :**
- D-33 : `laviequibouscule.fr` comme domaine principal ; `.com` et `.eu` non réservés à ce stade.
- URL canonique ajoutée au brief SEO.
- Questions ouvertes, journal de validation et prochaines étapes mis à jour.
- Aucun code produit.
**Statut :** brief en version 0.7, à valider.
**Prochaine étape :** réserver le domaine, valider les mentions légales, puis produire les maquettes.

---

## Version 0.21 — 1er décembre 2026

**Documents :** `DECISIONS.md`, `LANDING_PAGE_BRIEF_ET_TEXTES.md`
**Modification :** choix techniques de la landing page validés.
**Contenu :**
- D-32 : Astro + Decap CMS, aucun analytics au lancement, GitHub Pages pour le pré-lancement puis migration européenne avant l'ouverture.
- Brief technique mis à jour : stack, CMS, formulaires, analytics, sécurité et limites de GitHub Pages.
- Transparence ajoutée sur l'hébergement du site de pré-lancement (GitHub Pages, États-Unis) et sur le stockage européen des données de liste d'attente.
- Footer, FAQ, méta-description, checklist et journal de validation alignés.
- Aucun code produit.
**Statut :** brief en version 0.6, à valider.
**Prochaine étape :** choisir le domaine, valider les mentions légales, puis produire les maquettes desktop et mobile.

---

## Version 0.20 — 30 novembre 2026

**Documents :** `DECISIONS.md`, `LANDING_PAGE_BRIEF_ET_TEXTES.md`
**Modification :** direction artistique de la landing page validée.
**Contenu :**
- D-29 : ajout de la direction artistique (palette, Fraunces + Inter, photos sous licence, exemple fictif).
- Typographie retenue : Fraunces pour les titres, Inter pour le texte.
- Imagerie : photos de familles sous licence avec autorisations, illustrations originales, aucun faux témoignage.
- Journal de validation mis à jour.
- Aucun code produit.
**Statut :** brief en version 0.5, à valider.
**Prochaine étape :** choix techniques (CMS, analytics, domaine, hébergement), puis mentions légales et maquettes.

---

## Version 0.19 — 30 novembre 2026

**Documents :** `DECISIONS.md`, `LANDING_PAGE_BRIEF_ET_TEXTES.md`
**Modification :** alignement du quatrième pilier et du constat.
**Contenu :**
- D-29 : quatrième pilier « Raconter » (au lieu de « Se souvenir »).
- Constat : « Combien de voix n'ont jamais été enregistrées ? » (au lieu de « se sont éteintes »).
- Aucun code produit.
**Statut :** brief en version 0.4, à valider.
**Prochaine étape :** valider la FAQ, le footer et les mentions légales.

---

## Version 0.18 — 30 novembre 2026

**Documents :** `DECISIONS.md`, `LANDING_PAGE_BRIEF_ET_TEXTES.md`
**Modification :** IA incluse dans Premium avec quotas ; liste des engagements simplifiée.
**Contenu :**
- D-31 : IA incluse dans Premium, quota d'usage raisonnable, pas de facturation à l'usage au lancement.
- Carte Premium : transcription, recherche et résumé inclus ; nouvelles fonctions ajoutées progressivement.
- FAQ IA mise à jour.
- Liste « Ce que nous ne ferons jamais » : retrait de la ligne notaire, renvoyée vers la FAQ et les mentions légales.
- Registre des affirmations complété.
- Aucun code produit.
**Statut :** brief en version 0.3, à valider.
**Prochaine étape :** valider la FAQ, le footer et les mentions légales, puis le design et le développement.

---

## Version 0.17 — 30 novembre 2026

**Documents :** `DECISIONS.md`, `LANDING_PAGE_BRIEF_ET_TEXTES.md`
**Modification :** phase de pré-lancement retenue et cascade éditoriale.
**Contenu :**
- D-30 : première landing page en pré-lancement, liste d'attente, engagements opérationnels au futur.
- Tous les CTA de conversion renvoient à la liste d'attente ; les CTA de compte et d'abonnement sont réservés au lancement.
- Bandeau de transparence sur les engagements non encore opérationnels.
- Continuité reformulée au futur : fonds de dotation, comité à trois, kit détenu par l'avocat.
- Export des messages différés présenté avec la formule simple « validation juridique renforcée » ; le quorum 4-de-4 reste dans le centre de confiance.
- Registre des affirmations mis à jour avec les statuts « non contractualisé », « fonds non créé » et « non opérationnel ».
- Hero et confidentialité validés : H1 « L'espace privé des souvenirs de famille », signature en sur-titre, version équilibrée de la confidentialité.
- Aucun code produit.
**Statut :** brief en version 0.2, à valider.
**Prochaine étape :** valider les sections restantes, puis les maquettes et le développement de la landing page quand le code sera autorisé.

---

## Version 0.16 — 30 novembre 2026

**Document :** `LANDING_PAGE_BRIEF_ET_TEXTES.md`
**Modification :** création du brief complet et des textes de la landing page.
**Contenu :**
- Positionnement, audiences, personas, objections et architecture narrative.
- Textes complets en français : hero, constat, quatre piliers, parcours, confidentialité, transmission, continuité, tarifs, exemple, FAQ, CTA et footer.
- Microcopy, SEO, direction artistique, brief technique, cadre juridique, registre des affirmations, assets, mesure, gouvernance et checklist de publication.
- Aucun code produit.
**Statut :** proposition à valider.
**Prochaine étape :** validation du brief, des textes et des affirmations ; puis maquettes et développement de la landing page, en premier, quand le code sera autorisé.

---

## Version 0.15 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-29 (landing page et discours de confiance).
**Contenu :**
- D-29 : la landing page est le premier livrable codé ; discours centré sur la confidentialité, la sécurité, la livraison aux proches et l'export exceptionnel vers une famille ou une autorité, sans lecture administrateur.
- Messages autorisés et formulations interdites ; structure de page ; preuves vérifiables ; aucune certification inventée.
**Statut :** validée sur l'ordre et les principes ; copy et design à produire.
**Prochaine étape :** conception détaillée, puis landing page en premier lors du développement.

---

## Version 0.14 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-28 (assurance et continuité) et clôture du socle de décisions.
**Contenu :**
- D-28 : assurance cyber + responsabilité civile professionnelle, garantie dirigeants et hommes-clés si budget, plan de continuité avec succession, procédures, communication de crise, articulation avec le fonds et le kit, test annuel.
- Mise en cohérence : D-13 renvoie à l'IA auto-hébergée (D-27) et D-17 renvoie au kit détenu par l'avocat (D-22).
- Passage de « Points restant à décider » à « Points ouverts » : les décisions structurantes sont prises ; les sujets restants relèvent de la mise en œuvre.
**Statut :** validée par le propriétaire.
**Prochaine étape :** conception détaillée (modèle de données, RLS, parcours, tests), sans code applicatif tant que le propriétaire ne l'a pas autorisé.

---

## Version 0.13 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-27b (périmètre IA au lancement).
**Contenu :**
- D-27b : phase 1 au lancement avec dictée, transcription, recherche sémantique et résumé extractif ; phase 2 avec rédaction assistée, analyse d'images et suggestions de timeline. Tout reste auto-hébergé, avec validation humaine et sans accès aux messages différés.
**Statut :** validée par le propriétaire.
**Prochaine étape :** D-28 (assurance et continuité).

---

## Version 0.12 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-27 (approvisionnement IA).
**Contenu :**
- D-27 : IA auto-hébergée sur GPU dédiés, modèles open source, aucune donnée envoyée à un fournisseur externe. Isolation, sécurité, évaluation des hallucinations, plafond de coût, dégradation gracieuse, pas d'accès aux messages différés, validation humaine.
**Statut :** validée sur le principe ; périmètre au lancement à préciser.
**Prochaine étape :** D-27b (périmètre IA), D-28 (assurance et continuité).

---

## Version 0.11 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-26b (seuil de contrôle avant lancement).
**Contenu :**
- D-26b : décision reportée par le propriétaire, déconseillée par l'architecte. Les quatre contrôles recommandés restent : DPIA, revue juridique, audit cryptographique indépendant et test d'intrusion.
**Statut :** reporté par le propriétaire.
**Prochaine étape :** D-27 (IA), D-28 (assurance et continuité).

---

## Version 0.10 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-26 (budget juridique, DPIA et audits).
**Contenu :**
- D-26 : budget reporté par le propriétaire, déconseillé par l'architecte. Points minimum avant ouverture publique : DPIA, revue juridique, audit cryptographique, test d'intrusion, procédure de violation. Budget minimal recommandé avant lancement : 30 000 € à 60 000 €, à confirmer.
**Statut :** reporté par le propriétaire ; seuil et date à décider.
**Prochaine étape :** D-26b (seuil avant lancement), D-27 (IA), D-28 (assurance et continuité).

---

## Version 0.9 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-25 (sauvegardes et restauration).
**Contenu :**
- D-25 : RPO 1 heure pour la base, 24 heures pour les médias ; RTO 24 heures pour le critique, 72 heures pour une restauration complète ; règle 3-2-1, fournisseur indépendant, chiffrement, object lock, tests trimestriels et exercice annuel.
**Statut :** validée par le propriétaire.
**Prochaine étape :** D-26 (budget juridique et audit), prestataire IA, assurance et continuité.

---

## Version 0.8 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-24 (export et droit à l'image).
**Contenu :**
- D-24 : export de ses propres contenus toujours possible ; export de cercle selon permissions ; téléchargement régi par D-20 ; retrait pour droit à l'image avec masquage immédiat et examen sous 30 jours ; destinataires de messages différés limités à ce qu'ils ont reçu.
**Statut :** validée par le propriétaire.
**Prochaine étape :** D-25 (sauvegardes), D-26 (budget juridique).

---

## Version 0.7 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-23 (notifications).
**Contenu :**
- D-23 : trois niveaux de notification ; alertes critiques non désactivables ; aucun contenu sensible dans les notifications ; heures calmes pour le courant ; escalade en cas d'échec.
**Statut :** validée par le propriétaire.
**Prochaine étape :** D-24 (export et droit à l'image), D-25 (sauvegardes), D-26 (budget juridique).

---

## Version 0.6 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-22 (kit de continuité).
**Contenu :**
- D-22 : kit détenu par l'avocat de la société, copie en coffre bancaire, clé 2-de-2 entre les deux contacts, libération après 90 jours d'indisponibilité et document officiel, test annuel.
**Statut :** validée par le propriétaire.
**Prochaine étape :** D-23 (notifications), D-24 (export et droit à l'image), D-25 (sauvegardes), D-26 (budget juridique).

---

## Version 0.5 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-21b (véhicule et gouvernance du fonds).
**Contenu :**
- D-21b : fonds de dotation français, comité à trois (plateforme, familles, expert indépendant), décisions à 2 sur 3, changement de mission à l'unanimité, audit annuel public.
**Statut :** validée par le propriétaire.
**Prochaine étape :** D-22 (kit de continuité), D-23 (notifications), D-24 (export et droit à l'image), D-25 (sauvegardes), D-26 (budget juridique).

---

## Version 0.4 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-21 (taux du fonds de conservation).
**Contenu :**
- D-21 : 3 % des revenus encaissés hors TVA, après frais de paiement, versés chaque mois à un fonds juridiquement séparé, avec audit annuel et révision après étude actuarielle.
**Statut :** validée sur le taux ; véhicule et gouvernance à préciser.
**Prochaine étape :** D-21b (véhicule et gouvernance du fonds), D-22 (kit de continuité), D-23 (notifications), D-24 (export et droit à l'image), D-25 (sauvegardes), D-26 (budget juridique).

---

## Version 0.3 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-18d.
**Contenu :**
- D-18d : les messages différés ne peuvent être exportés que sur réquisition judiciaire ou obligation légale, avec 4 approbations sur 4, validation juridique externe, alerte famille sauf interdiction légale, journal et revue du DPO. La libération normale reste soumise au coffre 2-de-3.
**Statut :** validée par le propriétaire.
**Prochaine étape :** D-21 (fonds de conservation), D-22 (kit de continuité), D-23 (notifications), D-24 (export et droit à l'image), D-25 (sauvegardes), D-26 (budget juridique).

---

## Version 0.2 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout de D-18b et D-18c ; révision de D-18.
**Contenu :**
- D-18b : alerte automatique à l'auteur, au payeur et aux deux contacts lors d'un accès administrateur à un contenu privé.
- D-18c : coffre de conformité 3-de-4, export aveugle vers un destinataire vérifié, sans accès visuel administrateur.
- D-18 : « accès complet » remplacé par « capacité d'export encadrée » ; la formulation publique est corrigée.
**Statut :** validée par le propriétaire.
**Prochaine étape :** D-18d (messages différés), D-21 (fonds de conservation), D-22 (kit de continuité), D-23 (notifications), D-24 (export et droit à l'image), D-25 (sauvegardes), D-26 (budget juridique).

---

## Version 0.1 — 30 novembre 2026

**Document :** `DECISIONS.md`
**Modification :** ajout des décisions D-01 à D-20 validées avec le propriétaire du projet.
**Contenu :**
- Modèle de coffre 2-de-3 sans notaire, avec deux contacts de confiance et secours famille.
- Seuils d'activité 30/60/90 jours, sans conclusion automatique de décès.
- Preuve de décès par acte officiel, vérification et confirmation d'un contact.
- Grâce de 14 jours.
- Politique protectrice pour les destinataires particuliers.
- Fonds de conservation des legs, plancher 30 ans.
- Stockage 250 Go en usage raisonnable, archivage froid et extensions.
- Mineurs dès 15 ans, legs réservés aux 18 ans et plus.
- Paiement Stripe + Stripe Tax.
- IA opt-in, fournisseurs UE, coûts plafonnés.
- Timeline manuelle au lancement.
- Landing page statique séparée, backend Supabase Cloud UE.
- Fermeture de compte : 12 mois + 3 ans.
- Kit de continuité scellé.
- Accès administrateur complet journalisé, décision du propriétaire déconseillée par l'architecte.
- Admin de cercle limité à la gestion des membres.
- Téléchargement gratuit interdit par défaut.

**Justification :** figer le socle de décisions avant la phase de conception détaillée et de développement.

**Statut :** validée par le propriétaire, sauf D-18 (validée par le propriétaire, déconseillée par l'architecte).

**Fichiers concernés :** `DECISIONS.md`, `AUDIT_ARCHITECTURAL_V0.1.md`.

**Prochaine étape :** compléter les points restants (fonds de conservation, kit de continuité, conséquences de D-18, politique de notifications, sauvegardes, budget juridique et audit cryptographique).
