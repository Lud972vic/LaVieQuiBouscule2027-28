# AUDIT ARCHITECTURAL — LA VIE QUI BOUSCULE

**Version :** 0.1
**Date :** 30 novembre 2026
**Statut :** Proposition soumise à validation. Aucune décision validée. Aucun code applicatif produit.
**Objet :** audit de la documentation officielle (fichiers 00 à 11), architecture cible, modèle de données, stockage, chiffrement, transmission posthume, timeline, risques et coûts.
**Règle de lecture :** ce document est un document de travail. Il ne remplace aucun document officiel et ne vaut pas validation.

---

## 0. SYNTHÈSE EXÉCUTIVE

Le projet est cohérent dans son intention : un espace familial privé, gratuit en consultation, Premium pour contribuer, conçu pour conserver des souvenirs et transmettre des mots après la mort. La documentation est solide sur les principes, l'accessibilité, la séparation des droits et la conservation des originaux. Elle est en revanche incomplète sur les mécanismes qui conditionnent la promesse à long terme.

### Les quatre décisions bloquantes

| # | Sujet | Constat | Décision à prendre |
|---|---|---|---|
| 1 | Conservation des messages différés après résiliation | Le cahier des charges prévoit une purge à 3 ans, alors que les messages peuvent être destinés à un décès survenant des décennies plus tard | Créer un régime de conservation dédié, financé, distinct de l'abonnement actif |
| 2 | Modèle de confidentialité | Le chiffrement de bout en bout absolu est incompatible avec le déclenchement posthume, la récupération de compte et l'IA | Choisir entre chiffrement géré avec coffre-fort à quorum et E2EE avec limites explicites |
| 3 | Autorité de vérification du décès | Aucun acteur, aucune preuve, aucune juridiction ne sont définis | Désigner un processus documenté, un relecteur indépendant et un partenaire juridique |
| 4 | Économie du stockage | 250 Go par utilisateur à 10 €/mois n'est pas viable si le remplissage moyen est élevé | Définir un usage raisonnable, une politique de archivage froid et des extensions payantes |

### Recommandation générale

Construire l'application comme un **monolithe modulaire Flutter + Supabase Cloud UE**, avec des Edge Functions comme couche BFF, PostgreSQL avec RLS, un stockage S3-compatible, un KMS/HSM externe pour les clés sensibles, une sauvegarde indépendante et des workers asynchrones. Concevoir dès le départ pour la portabilité, la migration et la cryptographie agile.

**Ne pas mettre en production le module de transmission posthume sans :**
- revue juridique française et européenne ;
- audit cryptographique indépendant ;
- plan de continuité d'activité et de reprise ;
- financement dédié à la conservation longue durée.

### Ce qui est solide et doit être conservé

- La vision et la signature du projet.
- Le principe gratuit = lecture seule, Premium = participation, avec contrôle serveur.
- L'indépendance entre abonnement et permissions de cercle.
- La conservation des originaux avec empreinte SHA-256.
- La séparation de deux domaines cryptographiques : messagerie classique et messages différés.
- L'interdiction de considérer l'inactivité comme une preuve de décès.
- La validation humaine et la traçabilité avant toute transmission.
- Les trois environnements et l'objectif WCAG 2.2 AA.
- La gouvernance documentaire et l'obligation de tests.

---

## 1. REFORMULATION DE LA COMPRÉHENSION DU PROJET

### 1.1 La promesse

« Les liens d'aujourd'hui. Les mots pour demain. »

La vie qui bouscule est un espace numérique familial privé qui réunit quatre fonctions :

1. **Communiquer** au quotidien entre membres autorisés.
2. **Conserver** des photos, vidéos, audios, documents et récits, avec les originaux.
3. **Organiser** la mémoire familiale : albums, souvenirs, Notre histoire, timeline.
4. **Transmettre** des messages personnels à une date programmée ou après un décès documenté et validé.

L'application n'est ni un réseau social public, ni un service funéraire, ni un notaire. Elle doit rester centrée sur la vie, les liens et la transmission, sans esthétique funéraire.

### 1.2 Les acteurs

| Acteur | Rôle | Accès aux contenus |
|---|---|---|
| Visiteur | Découvre la landing page | Public uniquement |
| Utilisateur gratuit | Consulte les contenus autorisés | Lecture seule |
| Utilisateur Premium | Contribue, publie, crée des messages différés | Selon permissions du cercle |
| Membre de cercle | Participe à un cercle | Selon rôle et permissions |
| Administrateur de cercle | Gère membres, invitations, permissions | Pas d'accès aux messages privés des autres |
| Contact de confiance | Signale, confirme, reçoit des alertes | Aucun accès général aux contenus |
| Destinataire de legs | Reçoit un message après transmission | Uniquement les contenus qui le concernent |
| Officier de legs (plateforme) | Instruit un dossier de décès | Accès procédural encadré, pas de lecture libre |
| Relecteur indépendant | Contrôle la décision de transmission | Accès aux preuves, pas aux contenus |
| Héritier / ayant droit | Exerce des droits sur les données du défunt | Selon directives et loi applicable |
| Tiers représenté | Personne sur une photo, un audio, une vidéo | Droit à l'image, retrait, contestation |
| DPO / sécurité / support | Exploitation | Accès minimal, tracé, jamais libre |
| Prestataires | Paiement, IA, notifications, sauvegarde, KMS | Sous-traitants encadrés par contrat |

### 1.3 Les domaines fonctionnels

| Domaine | Promesse | Contrainte structurante |
|---|---|---|
| Authentification et appareils | Connexion simple et sûre | Biométrie locale, jamais stockée ; récupération de clé distincte du mot de passe |
| Cercles familiaux | Plusieurs espaces privés par utilisateur | Permissions indépendantes de l'abonnement |
| Messagerie | Échanges texte, photos, vidéos, audio | Accès limité aux membres de la conversation |
| Médias et albums | Conservation et organisation | Originaux immuables, dérivés régénérables, quota par contributeur |
| Souvenirs et Notre histoire | Récits, anecdotes, documents | Contributeur identifié, droits des personnes représentées |
| Mes mots pour demain | Messages différés | Chiffrement dédié, déclenchement contrôlé, traçabilité |
| Timeline | Chronologie personnelle, familiale, mémorielle | Provenance, consentement, validation humaine |
| IA et voix | Rédaction, dictée, lecture, recherche, organisation | Opt-in, pas d'invention, pas d'accès aux legs non transmis |
| Notifications | Information et alertes | Pas de contenu sensible dans les push et e-mails |
| Abonnements et paiements | Financement du service | Droits vérifiés côté serveur, TVA, factures, résiliation |
| Administration | Exploitation de la plateforme | Pas d'accès libre aux contenus privés, break-glass tracé |
| Export et suppression | Maîtrise des données | Portabilité, délais, preuves, sauvegardes purgées |
| Landing page | Présentation et acquisition | SEO, tarifs, CGU/CGV, FAQ, contact |

### 1.4 Ce que le projet n'est pas

- Un réseau social public ou un moteur de découverte.
- Un service de testament authentique ou de liquidation de succession.
- Une autorité étatique de constatation de décès.
- Un espace de stockage illimité.
- Un système d'urgence médicale ou de surveillance de personnes.
- Un service « zéro connaissance » tant que ce choix n'est pas explicitement validé.
- Un clone de voix sans consentement explicite.

### 1.5 Les invariants non négociables

1. Le gratuit est en lecture seule ; le Premium autorise l'écriture ; le contrôle est serveur.
2. Les permissions de cercle et le statut d'abonnement sont deux axes indépendants.
3. Aucun administrateur ne dispose d'un accès libre aux contenus privés.
4. L'inactivité ne déclenche jamais une transmission ; elle déclenche une vérification.
5. Aucune transmission sans preuve documentée, validation humaine, délai de grâce et procédure de contestation.
6. Les originaux sont conservés octet pour octet ; les dérivés sont régénérables.
7. Les messages différés utilisent un domaine cryptographique distinct de la messagerie classique.
8. Aucune clé secrète dans le code Flutter ni dans le client.
9. Toute action sensible est journalisée et attribuable.
10. L'export et la suppression sont des fonctions de premier rang, pas des options.
11. L'accessibilité est une exigence de conception, pas une phase finale.
12. Aucune fonctionnalité n'est déclarée terminée sans tests et sans documentation.

---

## 2. CONTRADICTIONS ET INCOHÉRENCES

### 2.1 Contradictions critiques

| ID | Contradiction | Pourquoi c'est grave | Résolution proposée | Statut |
|---|---|---|---|---|
| C-01 | Les messages différés peuvent viser un décès lointain, mais les contenus sont purgés 3 ans après la fin de l'abonnement (CDC 11.5, 11.7) | La promesse centrale peut être détruite par une simple résiliation | Créer un régime « coffre de legs » financé séparément : conservation longue durée, fonds dédié, contrat distinct, export garanti | À valider |
| C-02 | Le CDC 7 liste l'inactivité comme mode de déclenchement ; le document 06 dit qu'elle n'est jamais une preuve de décès | Risque de transmission prématurée et de conflit juridique | L'inactivité ouvre une « vérification de bien-être », jamais un dossier de décès ; seul un décès documenté ouvre un dossier | À valider |
| C-03 | Le CDC parle de « décès confirmé » sans définir l'autorité, la preuve, la juridiction ni le responsable | La plateforme ne peut pas se substituer à l'état civil ; risque de faux positif et de responsabilité | Parler de « décès documenté et validé selon procédure » ; acte officiel + registre ou relecteur indépendant ; dual control ; pays couverts limités au départ | À valider |
| C-04 | Confidentialité forte des messages vs transmission posthume, récupération de compte, multi-appareils et IA | Un E2EE absolu rend la transmission impossible si l'auteur perd sa clé ; un chiffrement serveur pur contredit la promesse de confidentialité | Choisir un modèle explicite : enveloppe client + coffre-fort de libération à quorum (recommandé), ou E2EE strict avec conséquences documentées | À valider |
| C-05 | « IA intégrée dans toute l'application » vs confidentialité, coût de transcription et interdiction d'inventer | Accès massif aux contenus, coûts imprévisibles, risque de hallucinations | IA optionnelle par fonction, fournisseurs UE, pas d'entraînement, provenance obligatoire, validation humaine, quotas et plafonds | À valider |
| C-06 | 250 Go inclus à 10 €/mois vs stockage, sauvegardes, egress et conservation 3 ans | Marge négative si remplissage élevé ; les gros consommateurs de vidéo peuvent couler le modèle | Traiter 250 Go comme plafond d'usage raisonnable, cible moyenne < 80 Go, archivage froid, extensions payantes, surveillance des coûts | À valider |
| C-07 | Engagement 12 mois, paiement mensuel, résiliation, rétractation et renouvellement ne sont pas juridiquement cadrés | Risque de clause abusive, de remboursement et de litige | Faire rédiger les CGV par un juriste français/européen ; prévoir rétractation 14 jours, résiliation anticipée, TVA et factures | À valider |
| C-08 | Public « enfants et adultes selon les conditions légales », avec un profil de 16 ans, sans règle d'âge ni consentement parental | Risque RGPD, stores, image rights et accès aux legs | Définir l'âge minimum, le consentement parental sous 15 ans en France, les restrictions et la majorité pour recevoir un legs | À valider |

### 2.2 Contradictions secondaires

| ID | Contradiction | Résolution proposée |
|---|---|---|
| C-09 | Le gratuit peut « consulter les messages » mais ne peut pas envoyer ; son appartenance aux conversations n'est pas définie | Rôle `read_only` explicite dans les conversations ; accès uniquement aux conversations dont il est membre |
| C-10 | Landing page indispensable au SEO vs « Flutter/Dart partout » | Exception validée : site public statique (Astro/Next) sur Cloudflare/o2switch, application Flutter séparée |
| C-11 | o2switch est évoqué pour l'hébergement, mais Supabase ne peut pas tourner sur un hébergement mutualisé | Supabase Cloud UE pour le backend ; o2switch uniquement pour la landing page, l'e-mail ou le DNS si utile |
| C-12 | Albums, souvenirs, Notre histoire, timeline et patrimoine se recouvrent | Un seul référentiel de médias ; albums = collections ; souvenirs = récits ; Notre histoire = récits longs ; timeline = index chronologique avec provenance |
| C-13 | Timeline personnelle dans le CDC, timeline familiale dans les tests, timeline posthume dans le document 06 | Trois types explicites : personnelle, familiale, mémorielle ; consentements et modération distincts |
| C-14 | Les contacts de confiance peuvent « signaler », « confirmer », « recevoir », mais on ne sait pas s'ils lisent les messages | Rôles limités : témoin, signaleur, contact d'urgence ; jamais de lecture des contenus ; consentement et vérification d'identité |
| C-15 | Biométrie quotidienne + PIN de secours vs récupération de clé chiffrée | La biométrie déverrouille une clé locale ; le PIN n'est jamais un facteur cryptographique unique ; prévoir clé de récupération et récupération sociale |
| C-16 | La liste des tables est incomplète (pas de paiements, quotas, consentements, ACL, enveloppes de clés, exports, preuves) | Le modèle de données ci-dessous complète et normalise |
| C-17 | « Les administrateurs n'ont pas d'accès libre » mais `service_role` contourne la RLS | `service_role` uniquement côté Edge Functions ; admins sans SELECT direct ; break-glass à double validation, limité dans le temps et audité |
| C-18 | Les sauvegardes Supabase couvrent la base, pas nécessairement tous les objets Storage | Sauvegarde indépendante 3-2-1, object lock, tests de restauration, fournisseur distinct |
| C-19 | « Conserver systématiquement l'original » vs droit à l'effacement, droit à l'image et droits d'auteur | Conservation seulement si licite ; procédure de retrait, restriction, suppression ; crypto-shredding ; dérogations documentées |
| C-20 | Vérification après 30 jours d'inactivité | Seuil configurable 30/60/90 jours ; messages neutres, jamais le mot « décès » ; contacts prévenus uniquement avec consentement |
| C-21 | Destinataire décédé, indisponible, mineur ou injoignable | Règles de substitution, report de majorité, relance, conservation, contestation |
| C-22 | Un message différé peut ressembler à un testament | Clause explicite : ce n'est pas un acte notarié ; interdiction de contenu illégal ; conseil juridique ; procédure de contestation |
| C-23 | Le prestataire de paiement, la TVA, les factures et les échecs de paiement ne sont pas spécifiés | Stripe ou Merchant of Record ; TVA/OSS ; factures ; relances ; droits Premium vérifiés côté serveur |
| C-24 | L'administration peut changer les tarifs sans règle de maintien des conditions | Versions de plans, préavis, consentement, grandfathering, droit applicable |

### 2.3 Interprétations de cohérence proposées

Pour lever les ambiguïtés sans modifier les documents officiels, je propose les lectures suivantes, à valider :

1. **« Décès confirmé »** signifie « décès documenté par une preuve officielle et validé par la procédure interne », et non « décès constaté juridiquement par la plateforme ».
2. **« Inactivité »** est un signal de vérification, jamais un déclencheur de transmission.
3. **« Date programmée »** est une livraison planifiée, indépendante du décès ; l'auteur peut l'annuler jusqu'à la livraison.
4. **« Utilisateur gratuit »** est un membre en lecture seule, pas un visiteur anonyme.
5. **« 250 Go »** est un plafond d'usage raisonnable, pas une garantie de remplissage moyen.
6. **« Administrateur »** sans précision désigne l'administration de la plateforme ; l'administrateur de cercle est un rôle familial distinct.
7. **« Transmission »** désigne la remise d'un message à un destinataire vérifié, pas la publication publique d'un contenu.

---

## 3. COHÉRENCE DES DÉCISIONS

### 3.1 Décisions cohérentes à conserver

| Décision | Justification |
|---|---|
| Flutter/Dart + Supabase/PostgreSQL | Stack adaptée au multi-plateforme et au temps réel ; à condition de prévoir la portabilité |
| Riverpod + GoRouter | Séparation état/navigation testable et standard |
| Gratuit lecture seule / Premium participatif | Modèle économique lisible et contrôlable côté serveur |
| Permissions de cercle indépendantes de l'abonnement | Évite de vendre l'administration d'une famille |
| Originaux + dérivés + miniature + sauvegarde | Bonne pratique patrimoniale |
| SHA-256 sur les originaux | Intégrité vérifiable et contrôle des restaurations |
| Deux domaines cryptographiques | Limite la propagation d'une compromission |
| Inactivité ≠ décès | Réduction du risque le plus grave |
| Validation humaine + grâce + contestation | Contrôle indispensable avant libération |
| Trois environnements | Évite les données réelles en développement |
| WCAG 2.2 AA et trois modes d'interface | Accessibilité crédible pour les publics visés |
| Documentation et tests obligatoires | Condition de maintien sur plusieurs décennies |

### 3.2 Décisions manquantes ou insuffisamment précisées

- Autorité et preuve de décès.
- Conservation des legs après résiliation.
- Modèle de clef et de coffre-fort de libération.
- Récupération de compte et de clé.
- Sauvegarde des objets Storage.
- Prestataire de paiement, TVA et facturation.
- Gestion des mineurs et du consentement parental.
- Politique d'usage raisonnable du stockage.
- Gouvernance IA et fournisseurs.
- Procédure de retrait pour droit à l'image.
- Continuité d'activité et sortie de la plateforme.
- Règles de succession des cercles et de nomination d'un steward.
- Sort des messages programmés après le décès.
- Définition exacte du contenu «私 » et des conversations.
- Politique de sauvegarde et de purge des sauvegardes.
- Niveau de service (RPO/RTO) et astreinte.

### 3.3 Registre de décisions proposées (ADR)

Ces décisions sont **proposées**, pas validées. Elles seront à reporter dans `DECISIONS.md` après accord.

| ID | Décision proposée | Justification | Statut |
|---|---|---|---|
| ARCH-001 | Monolithe modulaire Flutter + Edge Functions BFF, pas de microservices au lancement | Réduit la complexité, facilite les tests et la migration | Proposée |
| ARCH-002 | PostgreSQL source de vérité, RLS deny-by-default, `service_role` interdit côté client | Sécurité et cohérence | Proposée |
| ARCH-003 | Chiffrement par enveloppe ; domaines de clés séparés messagerie/legs | Limite la compromission et permet la libération contrôlée | Proposée |
| ARCH-004 | Coffre-fort de libération à quorum (plateforme + relecteur indépendant + récupération auteur) | Empêche un admin seul de lire ou libérer | Proposée |
| ARCH-005 | Pipeline média asynchrone avec worker externe, originaux immuables, dérivés régénérables | Vidéo/transcodage hors Edge Functions | Proposée |
| ARCH-006 | Machine à états de dossier de décès, double validation, grâce, contestation | Réduit le risque de transmission erronée | Proposée |
| ARCH-007 | Timeline avec provenance, statut proposé/validé, consentement | Empêche l'IA d'inventer et protège les personnes | Proposée |
| ARCH-008 | Landing page statique séparée de l'application Flutter | SEO et performance | Proposée |
| ARCH-009 | Supabase Cloud UE + KMS/HSM externe + sauvegarde indépendante | Sécurité, résidence UE, réversibilité | Proposée |
| ARCH-010 | Paiement via Stripe ou Merchant of Record, droits vérifiés côté serveur | Conformité et simplicité fiscale | Proposée |
| ARCH-011 | Conservation des legs financée par un fonds/contrat distinct | Protège la promesse pluriannuelle | Proposée |
| ARCH-012 | Politique d'usage raisonnable du stockage et archivage froid | Viabilité économique | Proposée |

### 3.4 État de la gouvernance documentaire

- `DECISIONS.md` et `CHANGELOG.md` sont présents mais vides.
- Les documents officiels ne portent pas tous un numéro de version, une date et un statut.
- Certains intitulés sont dupliqués (`Fichier 02 — 01_...md.md`).
- Le README liste 00 à 09, alors que les fichiers 10 et 11 existent.
- La règle « une proposition de l'IA n'est pas une décision validée » est claire et doit être appliquée à ce document.

**Recommandation :** après validation, créer une version 1.1 de la documentation, remplir `DECISIONS.md` avec les ADR acceptés, `CHANGELOG.md` avec la date et la nature des changements, et ajouter un index unique des documents.

---

## 4. ARCHITECTURE TECHNIQUE PROPOSÉE

### 4.1 Principes directeurs

1. **Monolithe modulaire** au lancement : un seul backend logique, des modules découplés par domaine, pas de microservices prématurés.
2. **Deny-by-default** : aucune table, aucun bucket, aucune fonction n'est accessible sans politique explicite.
3. **Le client n'est jamais une autorité** : les droits, les quotas, les transitions de legs et les paiements sont validés côté serveur.
4. **Asynchrone par défaut** pour tout ce qui est long : upload, transcodage, export, IA, sauvegarde, purge.
5. **Portabilité** : PostgreSQL standard, stockage S3-compatible, formats ouverts, infrastructure décrite as code, plan de sortie documenté.
6. **Séparation des secrets** : clés de chiffrement dans un KMS/HSM, jamais dans le code, les logs ou les Analytics.
7. **Traçabilité** : toute action sensible produit un événement d'audit immuable.
8. **Accessibilité et sobriété** : interfaces testées avec des personnes âgées et des lecteurs d'écran, pas de dépendance à une seule plateforme.

### 4.2 Vue d'ensemble

```
┌─────────────────────────────────────────────────────────────────────┐
│                        CLIENTS FLUTTER                              │
│  iOS / Android / Web / Windows / macOS                             │
│  Riverpod · GoRouter · Drift/SQLCipher · Secure Storage · Design    │
└───────────────────────────────┬─────────────────────────────────────┘
                                │ HTTPS · JWT · TLS 1.3
┌───────────────────────────────▼─────────────────────────────────────┐
│                     SUPABASE CLOUD — RÉGION UE                      │
│                                                                     │
│  Auth  ──  Postgres (RLS)  ──  Storage (S3)  ──  Realtime           │
│    │            │                  │                │               │
│    └──────► Edge Functions (BFF) ◄─┴────────────────┘               │
│                 │                                                   │
│                 ├── Validation JWT, permissions, quotas             │
│                 ├── Paiements / webhooks / entitlements             │
│                 ├── Dossiers de legs / autorisations                │
│                 ├── URLs signées / exports                          │
│                 └── Proxy IA / notifications                        │
│                                                                     │
│  Queues / pg_cron : jobs, relances, purges, vérifications           │
└───────┬──────────────────┬──────────────────┬───────────────────────┘
        │                  │                  │
┌───────▼────────┐ ┌───────▼────────┐ ┌───────▼───────────────────────┐
│ WORKERS        │ │ KMS / HSM UE   │ │ SERVICES EXTERNES             │
│ Média, export, │ │ Clés, scellés, │ │ Paiement, e-mail, push, IA,   │
│ IA, sauvegarde │ │ libération     │ │ sauvegarde indépendante       │
└───────┬────────┘ └────────────────┘ └───────────────────────────────┘
        │
┌───────▼─────────────────────────────────────────────────────────────┐
│ SAUVEGARDE INDÉPENDANTE — 3-2-1, objet lock, test de restauration   │
└─────────────────────────────────────────────────────────────────────┘
```

### 4.3 Composants et responsabilités

| Composant | Responsabilité | Ne fait pas |
|---|---|---|
| Application Flutter | UI, accessibilité, cache local chiffré, files d'attente hors ligne, déverrouillage biométrique local | Ne détient pas de clé serveur, ne décide pas des permissions |
| Supabase Auth | Identité, sessions, MFA, fournisseurs, JWT | Ne gère pas les clés de contenu |
| Edge Functions (BFF) | Commandes sensibles, validation, orchestration, webhooks, quotas, autorisations | Ne stockent pas de secret en clair, ne contournent pas l'audit |
| PostgreSQL | Source de vérité, RLS, contraintes, historique | Ne contient pas de clés privées en clair |
| Supabase Storage | Objets chiffrés au repos, URLs signées | Ne décide pas des droits ; ne remplace pas une sauvegarde indépendante |
| Realtime | Messages, présence, mises à jour autorisées | Ne diffuse pas de contenu à un non-membre |
| Workers | Transcodage, miniatures, analyse antivirus, export, IA, vérification de sauvegarde | Pas d'accès direct au rôle `service_role` sans scoping |
| KMS/HSM | Génération, protection, rotation et libération des clés | Ne stocke pas les contenus |
| Paiement | Abonnements, factures, TVA, relances | Ne stocke pas de numéro de carte dans l'application |
| IA | Rédaction, transcription, résumé, recherche | Ne déclare pas un décès, ne publie pas seule, n'invente pas |
| Admin | Support, finance, legs, sécurité | Pas de lecture libre des contenus |
| Sauvegarde | Copies indépendantes, intégrité, restauration | N'est pas un moyen de conserver indéfiniment des données supprimées |

### 4.4 Architecture Flutter

**Organisation feature-first :**

```
lib/
  app/                 démarrage, routeur, thème, configuration
  core/                erreurs, réseau, stockage sécurisé, crypto, audit
  design_system/       tokens, composants, modes Classique/Confort/Facilité
  features/
    authentication/
    profile/
    circles/
    messaging/
    media/
    albums/
    memories/
    family_history/
    life_timeline/
    legacy_messages/
    trusted_contacts/
    ai_assistant/
    voice_services/
    notifications/
    settings/
    billing/
    export/
  shared/              modèles, widgets, extensions
```

**Règles :**

- Chaque feature expose une interface publique et cache son implémentation.
- `presentation` ne dépend pas directement de Supabase ; elle passe par un repository.
- `domain` contient les entités et les règles ; `data` contient les implémentations.
- Riverpod pour l'injection et l'état ; GoRouter pour la navigation profonde et les liens.
- Drift + SQLCipher pour le cache local chiffré et la file d'envoi hors ligne.
- `flutter_secure_storage` pour les secrets de session ; clés de contenu protégées par le Keystore/Keychain.
- Aucune clé `service_role`, aucun secret de paiement, aucun secret IA dans l'application.
- Web : les clés non exportables passent par WebCrypto ; les opérations de legs sensibles peuvent être réservées au mobile.
- Tests : unitaires sur les règles, widgets sur les trois modes, intégration sur les parcours critiques, tests RLS côté serveur.

### 4.5 Backend et BFF

**Edge Functions à créer (par domaine) :**

| Fonction | Rôle |
|---|---|
| `auth-hooks` | Validation d'inscription, âge, consentements, anti-abus |
| `circle-invite` | Création, envoi, acceptation, révocation d'invitation |
| `circle-member` | Ajout, retrait, changement de rôle, contrôle des permissions |
| `media-init` | Réservation de quota, création d'URL d'upload signée |
| `media-finalize` | Vérification, SHA-256, mise en quarantaine, lancement du pipeline |
| `message-send` | Idempotence, permissions, pièces jointes, notification |
| `legacy-seal` | Scellement d'un message, enveloppes de clés, immutabilité |
| `legacy-case` | Ouverture, preuve, transition, grâce, contestation |
| `legacy-release` | Autorisation, quorum, libération de clé, journal |
| `export-create` | Génération d'archive, manifeste, URL signée |
| `billing-webhook` | Paiement, facture, échec, résiliation, entitlement |
| `ai-proxy` | Consentement, rédaction, transcription, quota, journal minimal |
| `notification-send` | Push/e-mail sans contenu sensible |
| `admin-breakglass` | Demande, double validation, expiration, audit |

**Règles :**

- Chaque fonction valide le JWT, le rôle, la permission et le quota.
- Chaque commande accepte une clé d'idempotence.
- Chaque fonction a un timeout, un rate limit et un plafond de coût.
- Les erreurs ne révèlent jamais l'existence d'un contenu ou d'un compte.
- Les fonctions n'utilisent `service_role` que dans un périmètre explicite et audité.

### 4.6 Traitements asynchrones

| Job | Déclencheur | Garantie |
|---|---|---|
| Analyse antivirus / type MIME | Upload finalisé | Quarantaine avant publication |
| Miniature / preview / transcodage | Média validé | Dérivés régénérables, original intact |
| Extraction métadonnées | Média validé | EXIF nettoyé sur les dérivés, original conservé |
| Transcription / résumé IA | Demande utilisateur consentie | Plafond de coût, suppression des données fournisseur |
| Export ZIP | Demande utilisateur | Découpage, manifeste, checksums, expiration |
| Vérification d'inactivité | Cron quotidien | Message neutre, jamais de conclusion de décès |
| Relances de legs | Cron et machine à états | Idempotence, pas de double envoi |
| Purge / suppression | Politique de rétention | Préavis, journal, purge des sauvegardes selon calendrier |
| Sauvegarde / test de restauration | Cron | Rapport, alerte, conservation |

**File d'attente :** `pgmq` ou table `jobs` avec verrouillage (`FOR UPDATE SKIP LOCKED`), priorité, tentatives, backoff, dead-letter queue. Les workers sont des conteneurs séparés, pas des Edge Functions pour les tâches longues.

### 4.7 Environnements

| Environnement | Usage | Données | Clés | Paiement |
|---|---|---|---|---|
| Développement | Développement local et CI | Fictives uniquement | KMS de test | Mode test |
| Préproduction | Recette, tests de charge, RLS, restauration | Fictives réalistes | KMS de préprod | Mode test |
| Production | Utilisateurs réels | Réelles | KMS de production | Réel |

**Règles :**
- Projets Supabase distincts, buckets distincts, secrets distincts.
- Aucune donnée de production en développement.
- Jeux de données reproductibles avec graine identifiée.
- Interdiction de charger les données de démonstration en production.
- Migrations versionnées et testées sur une copie anonymisée.

### 4.8 Hébergement et réversibilité

**Proposition :**

- **Supabase Cloud, région UE** (Paris si disponible) pour Auth, Postgres, Storage, Realtime, Edge Functions.
- **Cloudflare** pour DNS, WAF, CDN et protection DDoS.
- **o2switch** uniquement pour la landing page statique, les e-mails ou le DNS si l'offre le permet ; jamais pour le backend Supabase.
- **KMS/HSM UE** externe (AWS KMS, GCP KMS ou équivalent) pour les clés de legs et de sauvegarde.
- **Sauvegarde indépendante** chez un fournisseur distinct (Backblaze B2, Wasabi, OVH Object Storage ou équivalent), en UE.
- **Workers** sur un fournisseur de conteneurs UE (Fly.io, Scaleway, Clever Cloud, Render ou équivalent).

**Plan de sortie :**
- Dump PostgreSQL standard + schéma versionné.
- Objets S3-compatibles avec manifeste et checksums.
- Formats ouverts : JPEG, PNG, HEIC conservé, MP4/MOV, M4A/AAC/MP3/WAV, PDF, JSON, CSV.
- Documentation de migration vers un PostgreSQL managé + stockage S3 + Auth alternative.
- Test de restauration complet au moins deux fois par an.

### 4.9 Sécurité applicative

| Couche | Mesures |
|---|---|
| Identité | Mot de passe fort, MFA/passkey pour les actions sensibles, biométrie locale, sessions révocables, appareils nommés |
| Autorisation | RLS, rôles, permissions, contrôle serveur, tests négatifs |
| Données | TLS 1.3, chiffrement au repos, enveloppes de clés, KMS/HSM, rotation |
| Médias | URLs signées courtes, contrôle MIME, antivirus, quarantaine, en-têtes de sécurité |
| API | Rate limit, idempotence, validation stricte, erreurs génériques, anti-énumération |
| Admin | SSO, MFA, RBAC, double validation, break-glass temporaire, audit |
| Chaîne logicielle | Dépendances verrouillées, SAST, DAST, secrets scanning, signature des builds |
| Exploitation | Journalisation, alertes, sauvegardes, tests de restauration, plan d'incident |
| Vie privée | Minimisation, consentements, DPA, registre des traitements, DPIA, droits des personnes |

### 4.10 Architecture IA

- **Abstraction fournisseur** : une interface unique, plusieurs fournisseurs interchangeables.
- **UE par défaut** : hébergement et traitement dans l'Union européenne lorsque disponible.
- **Opt-in par fonction** : rédaction, dictée, transcription, résumé, recherche, timeline.
- **Pas d'entraînement** sur les données utilisateurs ; conservation fournisseur minimale ou nulle.
- **Minimisation** : envoyer le strict nécessaire, masquer les données personnelles, éviter les pièces jointes inutiles.
- **Provenance** : chaque suggestion IA est liée à ses sources et marquée « proposée ».
- **Validation humaine** : aucune publication automatique dans Notre histoire ou la timeline.
- **Interdictions** : déclarer un décès, déclencher une transmission, modifier des permissions, inventer un souvenir, envoyer un message sensible seule.
- **Legs** : aucun accès de l'IA aux messages différés avant leur libération.
- **Coûts** : plafond par utilisateur, quota mensuel, alerte, dégradation gracieuse.

### 4.11 Administration

- Application Flutter Web séparée, URL distincte, SSO + MFA.
- Rôles : support, finance, officier de legs, sécurité, DPO, superadmin.
- Aucun SELECT direct sur les contenus privés.
- Les actions de support passent par des fonctions `security definer` limitées et auditées.
- Break-glass : demande écrite, double validation, durée limitée, périmètre minimal, notification au DPO, journal immuable.
- Les administrateurs ne peuvent pas lire les messages différés, même en break-glass, sans procédure exceptionnelle et accord du relecteur indépendant.

### 4.12 Observabilité et exploitation

- Sentry ou équivalent UE pour les erreurs, avec scrubbing des données personnelles.
- Logs structurés, identifiants de requête, pas de contenu sensible.
- Métriques : uploads, erreurs, latence, files d'attente, coûts IA, stockage, egress, sauvegardes.
- Alertes : échec de sauvegarde, retard de job, pic d'erreurs, quota, paiement, dossier de legs en attente.
- Tableau de bord de coûts par utilisateur et par organisation.
- Astreinte définie même à petite échelle ; procédure d'incident et de communication.

### 4.13 CI/CD et qualité

- GitHub Actions : analyse, tests, migrations, build Android/iOS/Web, déploiement des fonctions.
- Tests RLS obligatoires dans la CI : chaque table, chaque rôle, chaque action négative.
- Tests de restauration planifiés, pas seulement des tests unitaires.
- Revue de code obligatoire, pas de déploiement direct en production.
- Versionnement sémantique, CHANGELOG, ADR.
- Builds signés, gestion des secrets via GitHub Environments ou coffre-fort.

### 4.14 Choix explicitement écartés au lancement

| Choix | Raison |
|---|---|
| Microservices | Complexité opérationnelle injustifiée pour une petite équipe |
| Auto-hébergement Supabase dès le départ | Maintenance, sécurité et sauvegardes trop lourdes |
| E2EE sur toute l'application | Incompatible avec la recherche, l'IA, la modération et la récupération |
| Flutter Web pour la landing page | SEO et temps de chargement insuffisants |
| Stockage illimité | Risque financier majeur |
| Transmission automatique sur inactivité | Risque humain et juridique inacceptable |

---

## 5. MODÈLE DE DONNÉES

### 5.1 Conventions

- **Identifiants** : UUID v7 (ordonnés dans le temps) ou `bigint` pour les journaux à forte volumétrie.
- **Temps** : `timestamptz` en UTC ; l'affichage local est calculé côté client.
- **Suppression** : soft delete (`deleted_at`) pour les contenus récupérables ; purge physique selon politique.
- **Multi-tenant** : chaque table métier porte `owner_id` et/ou `circle_id` pour la RLS.
- **Enums** : texte + contrainte `CHECK` ou tables de référence, jamais des entiers opaques.
- **Données sensibles** : jamais en clair dans les colonnes de recherche ; chiffrement applicatif pour l'identité légale, les dates de naissance, les preuves et les contenus de legs.
- **Audit** : toute table sensible possède un déclencheur ou un service qui écrit dans `audit_logs`.
- **Pas de duplication de contenu** : un média est un objet unique, présenté dans plusieurs albums, messages, souvenirs ou timelines.
- **Pas de clé étrangère polymorphe non contrôlée** : les relations polymorphes (commentaires, réactions) sont validées par trigger et par fonctions RLS.

### 5.2 Carte des domaines

```
IDENTITÉ                 CERCLES                  MESSAGERIE
profiles                 circles                  conversations
profile_private          circle_members           conversation_members
devices                  circle_roles             messages
user_keys                role_permissions         message_attachments
recovery_methods         circle_invitations       message_reactions
consents                 circle_join_requests     message_edits
posthumous_directives    circle_stewards          message_receipts
                         circle_settings          blocked_users

MÉDIAS                   MÉMOIRE                  TIMELINE
media_assets             memories                 timelines
media_derivatives        memory_media             timeline_entries
media_shares             family_stories           timeline_entry_media
media_people             story_revisions          timeline_entry_people
family_people            story_media              timeline_contributions
albums                   story_collaborators      timeline_entry_revisions
album_items
album_shares
comments / reactions
favorites

LEGS                     FACTURATION              IA / NOTIFICATIONS
legacy_policies          billing_customers        ai_features
legacy_messages          plans                    ai_consents
legacy_message_versions  subscriptions            ai_jobs
legacy_message_recipients subscription_events     ai_suggestions
legacy_recipient_snapshots invoices                transcripts
legacy_attachments       payment_methods          embeddings
trusted_contacts         entitlements             notifications
legacy_cases             storage_quota            notification_preferences
legacy_case_events       storage_ledger           push_tokens
legacy_evidence          export_jobs              email_logs
legacy_approvals         export_archives
legacy_release_grants    deletion_requests        AUDIT / ADMIN
legacy_delivery_logs     legal_holds              audit_logs
legacy_contestations     retention_policies       security_events
legacy_claims                                     admin_access_requests
legacy_access_logs                                admin_access_logs
legacy_key_events                                 data_subject_requests
                                                  incident_reports
                                                  backup_runs / restore_tests
                                                  platform_admins
                                                  feature_flags / app_config
```

### 5.3 Identité et accès

| Table | Colonnes clés | Relations / règles |
|---|---|---|
| `profiles` | `id` (= auth.users), `display_name`, `locale`, `timezone`, `avatar_asset_id`, `status` (active, memorial, suspended, deleted), `memorialized_at`, `created_at`, `updated_at` | 1:1 auth.users ; lecture limitée aux cercles communs ; statut `memorial` interdit la connexion |
| `profile_private` | `user_id`, `legal_name_enc`, `birth_date_enc`, `country`, `address_enc`, `identity_verified_at` | Accès self + procédure légale ; jamais exposé dans les vues publiques |
| `user_settings` | `user_id`, `ui_mode`, `theme`, `text_scale`, `reduce_motion`, `language`, `notification_defaults` | 1:1 profil ; les trois modes Classique/Confort/Facilité |
| `devices` | `id`, `user_id`, `name`, `platform`, `app_version`, `public_key`, `push_token`, `last_seen_at`, `trusted_at`, `revoked_at` | 1:N profil ; révocation immédiate ; un appareil = une clé publique |
| `user_keys` | `id`, `user_id`, `device_id`, `key_type` (identity_x25519, signing_ed25519, recovery), `public_key`, `wrapped_private_key`, `key_version`, `created_at`, `revoked_at` | Clé privée jamais en clair ; enveloppe protégée par l'appareil ou la clé de récupération |
| `recovery_methods` | `id`, `user_id`, `type` (recovery_key, trusted_contact, email), `status`, `metadata`, `created_at`, `used_at` | Pas de secret en clair ; une méthode compromise peut être révoquée |
| `consents` | `id`, `user_id`, `purpose` (terms, privacy, ai, image_rights, posthumous, marketing), `document_version`, `granted_at`, `revoked_at`, `evidence` | Preuve de consentement ; versionné ; jamais implicite |
| `posthumous_directives` | `id`, `user_id`, `responsible_person_id`, `scope`, `instructions_enc`, `document_asset_id`, `status`, `created_at`, `updated_at` | Distinction avec les messages différés ; sert aux droits post-mortem RGPD |

### 5.4 Cercles et permissions

| Table | Colonnes clés | Relations / règles |
|---|---|---|
| `circles` | `id`, `name`, `description`, `avatar_asset_id`, `created_by`, `status`, `created_at`, `updated_at` | 1:N membres, albums, conversations, souvenirs, timelines |
| `circle_members` | `circle_id`, `user_id`, `role_id`, `status` (invited, active, suspended, left), `joined_at`, `invited_by`, `left_at` | Unique actif par cercle ; quitter un cercle ne supprime pas ses contributions |
| `circle_roles` | `id`, `circle_id`, `name`, `rank`, `is_system`, `created_at` | Rôles système + rôles personnalisés ; un rôle par membre |
| `role_permissions` | `role_id`, `permission` | Permissions atomiques : inviter, retirer, créer un album, commenter, modérer, etc. |
| `circle_invitations` | `id`, `circle_id`, `inviter_id`, `invitee_email_hash`, `invitee_user_id`, `role_id`, `token_hash`, `status`, `expires_at`, `accepted_at` | Jeton à usage unique, expiration, anti-énumération |
| `circle_join_requests` | `id`, `circle_id`, `user_id`, `message`, `status`, `reviewed_by`, `reviewed_at` | Validation par un admin ; refus silencieux possible |
| `circle_stewards` | `circle_id`, `user_id`, `scope` (memorial, timeline, moderation), `appointed_by`, `status`, `created_at` | Désigné par le créateur ou par directive ; jamais automatique |
| `circle_settings` | `circle_id`, `default_visibility`, `allow_member_invites`, `moderation_level`, `updated_at` | Paramètres par cercle |

**Règles de permissions :**
- Le statut Premium autorise l'écriture ; il ne donne aucun droit sur les contenus des autres.
- Un administrateur de cercle gère les membres et les paramètres, pas les messages privés.
- Un média appartient à son contributeur ; le cercle peut le partager sans transférer la propriété.
- Un steward mémoriel peut modérer les contributions posthumes, pas réécrire les originaux.

### 5.5 Messagerie

| Table | Colonnes clés | Relations / règles |
|---|---|---|
| `conversations` | `id`, `circle_id` nullable, `type` (direct, group, circle), `title`, `created_by`, `status`, `last_message_at`, `created_at` | Une conversation de cercle peut être lue par les membres autorisés ; une conversation directe est privée |
| `conversation_members` | `conversation_id`, `user_id`, `role` (owner, member, read_only), `joined_at`, `left_at`, `last_read_at`, `muted_until` | Le rôle `read_only` couvre les utilisateurs gratuits |
| `messages` | `id`, `conversation_id`, `sender_id`, `type` (text, media, system), `body`, `body_format`, `reply_to_id`, `client_id`, `created_at`, `edited_at`, `deleted_at` | `client_id` assure l'idempotence ; suppression logique |
| `message_attachments` | `message_id`, `media_asset_id`, `caption`, `position` | N:M messages/médias |
| `message_reactions` | `message_id`, `user_id`, `emoji`, `created_at` | Unique par message/utilisateur/emoji |
| `message_edits` | `message_id`, `previous_body`, `edited_by`, `edited_at` | Historique limité, supprimé avec le message |
| `message_receipts` | `message_id`, `user_id`, `delivered_at`, `read_at` | Optionnel pour les groupes ; `last_read_at` suffit souvent |
| `blocked_users` | `user_id`, `blocked_user_id`, `created_at` | Blocage personnel, ne révèle pas le blocage |

**Note :** la messagerie classique utilise un chiffrement serveur au repos et la RLS. Un E2EE optionnel pour les conversations directes pourra être ajouté plus tard, mais il ne doit pas être confondu avec le chiffrement des legs.

### 5.6 Médias, albums et personnes

| Table | Colonnes clés | Relations / règles |
|---|---|---|
| `media_assets` | `id`, `owner_id`, `bucket`, `object_key`, `original_filename`, `mime_type`, `size_bytes`, `sha256`, `encryption_mode`, `encryption_key_id`, `width`, `height`, `duration_ms`, `captured_at`, `captured_at_source`, `status`, `created_at`, `deleted_at` | Objet original immuable ; quota imputé au propriétaire |
| `media_derivatives` | `id`, `asset_id`, `kind` (thumb, preview, transcode, waveform), `bucket`, `object_key`, `mime_type`, `size_bytes`, `sha256`, `status` | Régénérables ; ne comptent pas dans le quota utilisateur |
| `media_shares` | `asset_id`, `circle_id`, `permission` (view, comment, download), `shared_by`, `created_at` | Partage multi-cercles sans duplication |
| `media_people` | `asset_id`, `person_id`, `user_id` nullable, `bounding_box`, `confidence`, `confirmed_by`, `confirmed_at` | Reconnaissance faciale opt-in ; consentement des personnes |
| `family_people` | `id`, `circle_id`, `linked_user_id` nullable, `display_name`, `birth_date`, `death_date`, `relationship`, `photo_asset_id`, `privacy`, `created_by` | Permet de taguer un proche sans compte ; données sensibles |
| `albums` | `id`, `circle_id`, `owner_id`, `title`, `description`, `cover_asset_id`, `visibility`, `created_at`, `updated_at` | Collection curatoriale ; peut être privée ou partagée |
| `album_items` | `album_id`, `asset_id`, `position`, `caption`, `added_by`, `added_at` | Unique album/média ; ordre explicite |
| `album_shares` | `album_id`, `circle_id`, `permission`, `shared_by`, `created_at` | Partage d'album à plusieurs cercles |
| `comments` | `id`, `author_id`, `target_type` (media, album, memory, story, timeline_entry), `target_id`, `body`, `created_at`, `edited_at`, `deleted_at` | Relation polymorphe validée ; RLS via la cible |
| `reactions` | `id`, `user_id`, `target_type`, `target_id`, `reaction`, `created_at` | Unique par cible/utilisateur/réaction |
| `favorites` | `user_id`, `target_type`, `target_id`, `created_at` | Personnel, jamais visible des autres |

### 5.7 Souvenirs et Notre histoire

| Table | Colonnes clés | Relations / règles |
|---|---|---|
| `memories` | `id`, `circle_id`, `author_id`, `title`, `body`, `event_date`, `date_precision`, `location`, `visibility`, `status`, `created_at`, `updated_at` | Récit court, anecdote, souvenir daté |
| `memory_media` | `memory_id`, `asset_id`, `position`, `caption` | N:M souvenirs/médias |
| `family_stories` | `id`, `circle_id`, `title`, `summary`, `body`, `cover_asset_id`, `author_id`, `status`, `published_at`, `created_at`, `updated_at` | Récit long, chapitres, publication contrôlée |
| `story_revisions` | `id`, `story_id`, `version`, `title`, `body`, `editor_id`, `created_at` | Historique collaboratif ; restauration possible |
| `story_media` | `story_id`, `asset_id`, `position`, `caption` | Illustrations |
| `story_collaborators` | `story_id`, `user_id`, `role` (reader, contributor, editor), `added_by`, `created_at` | Collaboration explicite |

**Frontière :** un album est une collection de médias ; un souvenir est un récit court ; Notre histoire est un récit long ; la timeline est un index chronologique. Un même média peut apparaître dans les quatre sans être dupliqué.

### 5.8 Timeline

| Table | Colonnes clés | Relations / règles |
|---|---|---|
| `timelines` | `id`, `owner_id` nullable, `circle_id` nullable, `type` (personal, family, memorial), `title`, `description`, `visibility`, `created_by`, `created_at` | Une timeline personnelle a un owner ; une timeline familiale a un circle |
| `timeline_entries` | `id`, `timeline_id`, `title`, `description`, `start_date`, `end_date`, `date_precision` (exact, month, year, decade, circa, before, after), `date_confidence`, `category`, `location`, `source_type`, `source_id`, `status` (proposed, validated, rejected, archived), `confidence`, `visibility`, `created_by`, `validated_by`, `validated_at` | Provenance obligatoire ; aucune entrée IA sans source |
| `timeline_entry_media` | `entry_id`, `asset_id`, `position`, `caption` | Médias liés |
| `timeline_entry_people` | `entry_id`, `person_id` / `user_id`, `role`, `consent_status` | Consentement des personnes vivantes |
| `timeline_contributions` | `id`, `entry_id`, `contributor_id`, `type` (addition, correction, comment), `content`, `status` (pending, accepted, rejected), `reviewed_by`, `reviewed_at` | Contributions familiales séparées des contenus originaux |
| `timeline_entry_revisions` | `entry_id`, `version`, `snapshot`, `editor_id`, `created_at` | Audit et restauration |

### 5.9 Messages différés et transmission

| Table | Colonnes clés | Relations / règles |
|---|---|---|
| `legacy_policies` | `id`, `user_id`, `version`, `status` (draft, active, suspended, revoked, executed), `inactivity_threshold_days`, `grace_period_days`, `allow_family_contributions`, `memorial_visibility`, `directives_id`, `activated_at`, `revoked_at` | Une seule politique active par utilisateur |
| `legacy_messages` | `id`, `policy_id`, `author_id`, `title_enc`, `body_enc`, `content_type`, `scheduled_at`, `trigger_type` (scheduled, death), `status` (draft, sealed, scheduled, releasing, released, cancelled, blocked), `version`, `sealed_at`, `released_at` | Immutable après scellement ; annulation possible avant libération |
| `legacy_message_versions` | `id`, `message_id`, `version`, `ciphertext`, `crypto_suite`, `key_envelope_set_id`, `created_at` | Chaque édition crée une version ; ancienne version crypto-détruite |
| `legacy_message_recipients` | `id`, `message_id`, `recipient_type` (user, circle, external), `recipient_user_id`, `circle_id`, `external_contact_hash`, `display_name_enc`, `status`, `key_envelope`, `claimed_at`, `delivered_at` | Un destinataire ne voit que son enveloppe |
| `legacy_recipient_snapshots` | `message_id`, `recipient_user_id`, `source_circle_id`, `captured_at` | Fige la liste des membres d'un cercle au scellement ; évite les ajouts tardifs |
| `legacy_attachments` | `id`, `message_id`, `asset_id`, `position`, `caption_enc`, `key_envelope` | Médias chiffrés côté client |
| `trusted_contacts` | `id`, `user_id`, `contact_user_id` nullable, `external_name_enc`, `external_email_hash`, `relationship`, `permissions` (report, confirm, notify, recovery_share), `status`, `identity_verified_at` | Jamais de lecture des messages ; consentement du contact |
| `legacy_cases` | `id`, `policy_id`, `user_id`, `status`, `trigger_source`, `opened_by`, `opened_at`, `evidence_due_at`, `grace_ends_at`, `decision_at`, `decision_by`, `release_started_at`, `closed_at` | Machine à états ; une seule procédure active par politique |
| `legacy_case_events` | `id`, `case_id`, `event_type`, `actor_id`, `actor_type`, `payload`, `prev_hash`, `hash`, `created_at` | Chaîne de hachage append-only |
| `legacy_evidence` | `id`, `case_id`, `type`, `asset_id`, `submitted_by`, `verified_by`, `verified_at`, `status`, `sha256`, `retention_until` | Preuves chiffrées, accès restreint, purge après délai |
| `legacy_approvals` | `id`, `case_id`, `action`, `approver_id`, `approver_role`, `approved_at`, `signature`, `reason` | Double validation par deux personnes distinctes |
| `legacy_release_grants` | `id`, `case_id`, `message_id`, `recipient_id`, `grant_token_hash`, `kms_key_id`, `kms_request_id`, `issued_at`, `expires_at`, `used_at`, `status` | Autorisation cryptographique à usage limité |
| `legacy_delivery_logs` | `id`, `case_id`, `message_id`, `recipient_id`, `channel`, `attempt`, `status`, `error_code`, `created_at` | Aucun contenu dans le journal |
| `legacy_contestations` | `id`, `case_id`, `claimant_id` nullable, `claimant_contact`, `reason`, `evidence_asset_id`, `status`, `opened_at`, `resolved_at`, `resolution` | Gèle la libération pendant l'instruction |
| `legacy_claims` | `id`, `recipient_id`, `token_hash`, `channel`, `sent_at`, `expires_at`, `verified_at`, `consumed_at`, `attempts` | Destinataires externes ; lien à usage unique |
| `legacy_access_logs` | `id`, `message_id`, `recipient_id`, `accessed_at`, `ip_hash`, `device_id` | Traçabilité des consultations |
| `legacy_key_events` | `id`, `key_id`, `event_type`, `case_id`, `actor_id`, `created_at` | Aucune matière de clé dans la table |

### 5.10 Facturation, quotas et cycle de vie

| Table | Colonnes clés | Relations / règles |
|---|---|---|
| `plans` | `id`, `code`, `name`, `price_cents`, `currency`, `storage_quota_bytes`, `features`, `version`, `active` | Les prix changent par version, jamais en écrasant l'historique |
| `billing_customers` | `user_id`, `provider`, `provider_customer_id`, `tax_id`, `country` | Aucune donnée de carte complète |
| `subscriptions` | `id`, `user_id`, `plan_id`, `provider_subscription_id`, `status`, `current_period_start`, `current_period_end`, `commitment_start`, `commitment_end`, `cancel_at_period_end`, `ended_at` | Source de vérité des droits Premium |
| `subscription_events` | `id`, `subscription_id`, `type`, `provider_event_id`, `payload`, `created_at` | Idempotence des webhooks |
| `invoices` | `id`, `subscription_id`, `provider_invoice_id`, `number`, `amount_cents`, `tax_cents`, `currency`, `status`, `issued_at`, `paid_at`, `pdf_url` | Conservation comptable légale |
| `payment_methods` | `id`, `user_id`, `provider_payment_method_id`, `brand`, `last4`, `exp_month`, `exp_year`, `is_default` | Jamais de PAN/CVV |
| `entitlements` | `user_id`, `feature`, `value`, `source`, `valid_from`, `valid_until` | Vérification serveur ; peut être calculé ou matérialisé |
| `storage_quota` | `user_id`, `plan_quota_bytes`, `used_bytes`, `reserved_bytes`, `updated_at` | Réconciliation nocturne avec `storage_ledger` |
| `storage_ledger` | `id`, `user_id`, `asset_id`, `delta_bytes`, `reason` (upload, delete, restore, purge), `created_at` | Audit du quota |
| `export_jobs` | `id`, `user_id`, `status`, `requested_at`, `started_at`, `completed_at`, `expires_at`, `total_bytes`, `archive_count`, `manifest_asset_id` | Export asynchrone, URL signée |
| `export_archives` | `id`, `job_id`, `part_number`, `bucket`, `object_key`, `size_bytes`, `sha256`, `download_expires_at` | ZIP64, découpage, checksums |
| `deletion_requests` | `id`, `user_id`, `scope`, `status`, `requested_at`, `scheduled_for`, `completed_at`, `legal_basis` | Préavis, preuve, purge des sauvegardes |
| `legal_holds` | `id`, `user_id`, `scope`, `reason`, `authority`, `starts_at`, `ends_at` | Bloque la purge |
| `retention_policies` | `id`, `name`, `entity`, `duration_days`, `action`, `legal_basis`, `active` | Documentée et testée |

### 5.11 IA, notifications et audit

| Table | Colonnes clés | Relations / règles |
|---|---|---|
| `ai_features` | `code`, `name`, `provider`, `model`, `enabled`, `consent_required`, `cost_per_unit` | Catalogue des fonctions IA |
| `ai_consents` | `user_id`, `feature_code`, `provider`, `scope`, `granted_at`, `revoked_at` | Consentement par fonction et par fournisseur |
| `ai_jobs` | `id`, `user_id`, `feature_code`, `target_type`, `target_id`, `status`, `provider_job_id`, `input_tokens`, `output_tokens`, `cost_cents`, `created_at` | Aucun contenu brut dans le journal |
| `ai_suggestions` | `id`, `job_id`, `target_type`, `target_id`, `suggestion_type`, `content`, `confidence`, `source_refs`, `status`, `reviewed_by` | Statut proposé/accepté/refusé ; sources obligatoires |
| `transcripts` | `id`, `asset_id`, `language`, `text`, `segments`, `confidence`, `provider`, `status` | Données sensibles ; RLS stricte |
| `embeddings` | `id`, `owner_id`, `target_type`, `target_id`, `chunk_index`, `embedding`, `model`, `created_at` | Optionnel ; opt-in ; pas de legs avant libération |
| `notifications` | `id`, `user_id`, `type`, `title`, `body`, `data`, `priority`, `read_at`, `created_at`, `expires_at` | Pas de contenu sensible dans le titre/corps |
| `notification_preferences` | `user_id`, `type`, `channel`, `enabled` | Préférences par type et canal |
| `push_tokens` | `id`, `user_id`, `device_id`, `token`, `platform`, `created_at`, `revoked_at` | Révocation à la déconnexion |
| `email_logs` | `id`, `user_id`, `template`, `provider_id`, `status`, `created_at` | Pas de contenu personnel |
| `audit_logs` | `id`, `occurred_at`, `actor_id`, `actor_type`, `action`, `target_type`, `target_id`, `circle_id`, `ip_hash`, `request_id`, `metadata`, `prev_hash`, `hash` | Append-only, partitionné par mois, chaîne de hachage |
| `security_events` | `id`, `user_id`, `type`, `severity`, `metadata`, `created_at` | Détection d'abus, de fraude, de tentatives d'accès |
| `admin_access_requests` | `id`, `admin_id`, `reason`, `scope`, `target_user_id`, `approved_by_1`, `approved_by_2`, `status`, `starts_at`, `expires_at` | Break-glass à double validation |
| `admin_access_logs` | `id`, `request_id`, `admin_id`, `action`, `target`, `created_at` | Traçabilité de chaque accès |
| `data_subject_requests` | `id`, `user_id`, `type`, `status`, `requested_at`, `due_at`, `completed_at`, `evidence` | Délais RGPD |
| `incident_reports` | `id`, `type`, `severity`, `status`, `started_at`, `resolved_at`, `summary` | Notification CNIL si nécessaire |
| `backup_runs` | `id`, `type`, `started_at`, `completed_at`, `status`, `size_bytes`, `checksum`, `location` | Preuve de sauvegarde |
| `restore_tests` | `id`, `backup_run_id`, `tested_at`, `result`, `notes` | Test de restauration daté |
| `platform_admins` | `user_id`, `role`, `status`, `created_at` | Rôles plateforme séparés des rôles de cercle |
| `feature_flags` | `key`, `description`, `enabled`, `rollout`, `updated_at` | Déploiement progressif |
| `app_config` | `key`, `value`, `updated_at` | Configuration non secrète |

### 5.12 Relations structurantes

- `auth.users` 1:1 `profiles` ; 1:N `devices`, `user_keys`, `consents`, `subscriptions`.
- `circles` 1:N `circle_members`, `circle_invitations`, `albums`, `conversations`, `memories`, `family_stories`, `timelines`.
- `media_assets` N:M `circles` via `media_shares` ; N:M `albums` via `album_items` ; N:M `messages` via `message_attachments` ; N:M `timelines` via `timeline_entry_media`.
- `legacy_policies` 1:N `legacy_messages` ; `legacy_messages` N:M `recipients` via `legacy_message_recipients` ; `legacy_cases` 1:N `legacy_evidence`, `legacy_approvals`, `legacy_release_grants`, `legacy_delivery_logs`, `legacy_contestations`.
- `timelines` 1:N `timeline_entries` ; `timeline_entries` N:M `media_assets` et `family_people` ; 1:N `timeline_contributions`, `timeline_entry_revisions`.

### 5.13 RLS — matrice cible

| Groupe de tables | SELECT | INSERT / UPDATE / DELETE | Points d'attention |
|---|---|---|---|
| `profiles` | Self + membres de cercles communs (champs limités) | Self uniquement | Ne jamais exposer `profile_private` |
| `circles` | Membres actifs | Admin du cercle ; création par tout Premium | Un admin ne lit pas les messages privés |
| `circle_members` | Membres du cercle | Admin ; self pour quitter | Empêcher l'auto-promotion |
| `conversations` | Membres actifs | Créateur / admin selon type | Vérifier le type direct/group/circle |
| `messages` | Membres de la conversation | Auteur ; suppression logique | Un `read_only` ne peut pas écrire |
| `media_assets` | Propriétaire + partages + albums/conversations autorisés | Propriétaire ; admin selon permission | Le partage ne transfère pas la propriété |
| `albums` | Membres du cercle / partages | Owner + permission `create_album` | Un album privé reste privé |
| `timelines` | Owner / membres du cercle / partages | Owner + stewards | Une timeline mémorielle est modérée |
| `legacy_messages` | Auteur avant scellement ; destinataire après libération | Auteur avant scellement ; service de libération uniquement après | Aucun admin ne lit le contenu |
| `legacy_evidence` | Officier de legs + relecteur indépendant | Service de dossier uniquement | Preuves chiffrées, purge après délai |
| `legacy_cases` | Auteur, contacts autorisés (statut), officiers | Service de dossier + double validation | Pas de modification manuelle du statut |
| `subscriptions` | Self + finance | Webhook paiement uniquement | Droits calculés côté serveur |
| `audit_logs` | Sécurité / DPO | Append-only via service | Pas de suppression |
| `ai_suggestions` | Self | Self + service IA | Aucune publication automatique |
| `notifications` | Self | Service + self pour `read_at` | Pas de contenu sensible |
| Storage | Politiques par préfixe de chemin | Propriétaire / service | URLs signées courtes |

**Fonctions RLS à créer :** `is_circle_member`, `has_circle_permission`, `is_conversation_member`, `can_view_asset`, `can_view_album`, `can_view_timeline`, `is_legacy_author`, `is_legacy_recipient_released`, `is_platform_admin`. Toutes en `security definer`, `search_path` fixé, `EXECUTE` révoqué du public.

### 5.14 Index, partitions et performance

- `messages (conversation_id, created_at desc)`, `messages (sender_id, created_at desc)`.
- `audit_logs` partitionné par mois ; index sur `(actor_id, occurred_at)`.
- `notifications (user_id, read_at, created_at desc)`.
- `media_assets (owner_id, created_at desc)`, index partiel sur `sha256` pour l'intégrité.
- `timeline_entries (timeline_id, start_date)`, index GIN sur la recherche plein texte.
- `legacy_cases (status, evidence_due_at)`, `legacy_delivery_logs (case_id, created_at)`.
- `jobs (status, run_at)` avec `SKIP LOCKED`.
- Recherche : `tsvector` + trigrammes ; embeddings séparés et optionnels.
- Pagination par curseur, jamais `OFFSET` sur les grandes tables.

### 5.15 Cycle de vie des données

| Catégorie | Conservation active | Après résiliation | Suppression |
|---|---|---|---|
| Profil | Tant que compte actif | 12 mois de récupération | Purge après délais légaux |
| Médias | Tant que compte actif | 12 mois récupération + 3 ans conservation | Préavis, export, purge, sauvegardes selon calendrier |
| Messages classiques | Tant que compte actif | Selon politique | Suppression logique puis physique |
| Messages différés | Jusqu'à libération ou révocation | **Régime dédié à définir (C-01)** | Crypto-shredding après purge |
| Preuves de décès | Durée du dossier + délai légal | — | Purge sécurisée |
| Factures | Durée comptable légale | — | Conservation obligatoire |
| Audit | 5 à 10 ans selon sensibilité | — | Agrégation/anonymisation |
| Sauvegardes | 30/90/365 jours | — | Purge selon calendrier documenté |

### 5.16 Points de modèle à trancher

1. **Comments/réactions polymorphes** : trigger de validation ou tables séparées par cible. Recommandation : table unique + trigger + vues par cible.
2. **Snapshot des cercles pour les legs** : figer les membres au scellement ou à la libération. Recommandation : snapshot au scellement, avec possibilité de rafraîchir avant scellement.
3. **Média multi-cercles** : partage par `media_shares`, propriété unique. Recommandation retenue.
4. **Téléchargement gratuit** : permission distincte de la lecture. Recommandation : `download` explicite, refusée par défaut aux gratuits.
5. **Personnes non utilisatrices** : `family_people` avec consentement et droit de retrait.
6. **Identité légale** : `profile_private` chiffré, accessible uniquement pour les obligations légales et la vérification de décès.

---

## 6. SYSTÈME DE STOCKAGE

### 6.1 Principe fondateur

Le stockage est un **patrimoine**, pas un simple CDN. Il doit garantir :

1. **Intégrité** : l'original est conservé octet pour octet, avec empreinte SHA-256.
2. **Durabilité** : plusieurs copies, dont une indépendante du fournisseur principal.
3. **Confidentialité** : buckets privés, URLs signées, chiffrement au repos, RLS sur les métadonnées.
4. **Réversibilité** : objets extractibles, manifeste, formats ouverts, pas de dépendance à une API propriétaire.
5. **Économie** : différenciation chaud/froid, dérivés optimisés, maîtrise de l'egress.

### 6.2 Buckets

| Bucket | Contenu | Accès | Particularités |
|---|---|---|---|
| `media-originals` | Fichiers originaux | Privé, URLs signées | Versioning, object lock, immuable |
| `media-derivatives` | Miniatures, previews, transcodages | Privé, CDN signé | Régénérable, cache long |
| `avatars` | Photos de profil | Privé, URLs signées | Dérivés uniquement |
| `legacy-sealed` | Messages et médias différés chiffrés | Privé, aucun accès direct | Object lock, chiffrement client, accès via service de libération |
| `case-evidence` | Preuves de décès, pièces d'identité | Privé, accès nominatif | Chiffrement, purge après délai, journal d'accès |
| `quarantine` | Fichiers en cours de vérification | Aucun accès utilisateur | Antivirus, analyse MIME, expiration |
| `exports` | Archives ZIP générées | Privé, URL signée | TTL 30 jours, purge automatique |
| `backups` | Copies de sauvegarde | Hors Supabase | Fournisseur indépendant, chiffrement, object lock |

### 6.3 Convention de chemin

```
{env}/{bucket}/{owner_type}/{owner_id}/{asset_id}/original/{filename}
{env}/{bucket}/{owner_type}/{owner_id}/{asset_id}/derivatives/{kind}/{filename}
{env}/legacy-sealed/{policy_id}/{message_id}/{version}/{asset_id}.enc
{env}/case-evidence/{case_id}/{evidence_id}.enc
{env}/exports/{user_id}/{job_id}/part-{n}.zip
```

**Règles :**
- Aucune donnée personnelle dans le chemin (pas de nom, e-mail, date de naissance).
- UUID uniquement, préfixe d'environnement obligatoire.
- Les politiques Storage s'appuient sur les préfixes et les fonctions RLS.
- Le nom d'origine est conservé en base et dans le manifeste d'export, pas dans le chemin.

### 6.4 Pipeline d'upload

| Étape | Acteur | Action | Échec |
|---|---|---|---|
| 1 | Client | Demande d'initialisation : taille, type MIME, SHA-256, cercle, visibilité | Refus si quota, permission ou type interdit |
| 2 | Edge Function | Vérifie entitlement, permission, quota ; réserve les octets ; crée `media_assets` en `pending` | Erreur générique, pas de fuite d'information |
| 3 | Edge Function | Retourne une URL d'upload signée, courte durée, vers `quarantine` | Expiration, nouvelle demande |
| 4 | Client | Upload direct, reprise possible, checksum | Nouvelle tentative, idempotence |
| 5 | Edge Function | Finalisation : objet présent, taille, checksum, type réel | Mise en quarantaine, notification |
| 6 | Worker | Antivirus, sniffing MIME, protection contre les bombes d'image, validation vidéo | Rejet, purge, quota libéré |
| 7 | Worker | Calcul SHA-256 serveur, comparaison avec le client | Rejet si divergence |
| 8 | Worker | Extraction des métadonnées (date, dimensions, durée, EXIF) | Valeurs nulles, pas de blocage |
| 9 | Worker | Génération des dérivés : miniature, preview, transcodage compatible | Original conservé, dérivé régénérable |
| 10 | Worker | Copie vers `media-originals`, object lock, versioning | Retry, alerte |
| 11 | Service | Mise à jour `media_assets` en `active`, quota définitif, audit | Réconciliation |
| 12 | Service | Notification aux ayants droit, indexation recherche | Retry |

**Garanties :**
- Aucun fichier n'est visible avant la fin de l'étape 10.
- Un upload interrompu ne consomme pas définitivement le quota.
- Les opérations sont idempotentes par `asset_id` et `client_request_id`.
- Les fichiers rejetés sont conservés en quarantaine le temps de l'analyse, puis purgés.

### 6.5 Originaux, dérivés et intégrité

**Originaux :**
- Conservation octet pour octet, sans réencodage.
- SHA-256 calculé côté client et côté serveur ; conservation des deux valeurs.
- Objet lock ou bucket versionné pour empêcher l'écrasement.
- Contrôle d'intégrité périodique (scrub) : recalcul mensuel par échantillon, annuel complet.
- Aucune modification, aucun recadrage, aucun filtre sur l'original.

**Dérivés :**
- Miniature : WebP/AVIF, 320 px et 1280 px.
- Preview : JPEG/WebP raisonnable pour l'affichage.
- Vidéo : MP4 H.264/AAC pour compatibilité, conservation du MOV/MP4 original.
- Audio : AAC/MP3 pour streaming, conservation du M4A/WAV original.
- Documents : preview PDF/image, original conservé.
- Les dérivés sont régénérables à partir de l'original ; ils ne comptent pas dans le quota utilisateur.

**Déduplication :**
- Déduplication **par propriétaire** uniquement, via SHA-256.
- Pas de déduplication globale entre utilisateurs : elle révélerait l'existence d'un fichier identique chez autrui.
- Référencement interne pour éviter de stocker deux fois le même original du même propriétaire.

### 6.6 Sauvegardes et reprise

| Élément | Fréquence | Rétention | Localisation | Test |
|---|---|---|---|---|
| PostgreSQL PITR | Continu | 7 à 30 jours | Région UE | Restauration trimestrielle |
| Dump logique | Quotidien | 90 jours | Région UE + objet froid | Restauration mensuelle |
| Archive mensuelle | Mensuel | 1 an | Fournisseur indépendant | Restauration semestrielle |
| Objets médias | Réplication continue ou quotidienne | Selon politique | Fournisseur indépendant | Vérification par checksum |
| Configuration / secrets | À chaque changement | Versionné | Coffre-fort | Exercice de restauration |
| Preuves de legs | Quotidien | Durée du dossier + délai légal | Chiffré, accès restreint | Contrôle d'intégrité |

**Objectifs :**
- **RPO base de données** : ≤ 1 heure (PITR).
- **RPO médias** : ≤ 24 heures.
- **RTO service critique** : ≤ 24 heures.
- **RTO restauration complète** : ≤ 72 heures.
- **Test de restauration** : au moins deux fois par an, avec rapport signé.

**Règle 3-2-1 :** trois copies, deux supports/fournisseurs, une copie hors site. Les sauvegardes sont chiffrées avec une clé distincte, conservée dans le KMS. La purge des sauvegardes suit un calendrier documenté : une donnée supprimée n'est pas conservée indéfiniment par les backups.

### 6.7 Cycle de vie et archivage

| Classe | Âge / usage | Stockage | Accès |
|---|---|---|---|
| Hot | Contenus récents ou consultés | Stockage standard + CDN | Immédiat |
| Warm | 12 à 36 mois, consultation occasionnelle | Stockage moins coûteux | Quelques secondes |
| Cold | Plus de 3 ans, archive | Archivage objet | Restauration ≤ 24 h |
| Legacy | Messages différés non libérés | `legacy-sealed`, object lock | Uniquement via procédure |
| Legal hold | Litige, contestation, obligation | Stockage standard chiffré | Accès nominatif |

**Règles :**
- Les métadonnées et les miniatures restent chaudes pour permettre la navigation.
- Les originaux peuvent passer en froid ; la restauration est transparente pour l'utilisateur, avec un délai annoncé.
- Les contenus de legs ne sont jamais indexés ni prévisualisés avant libération.
- Le passage en froid ne change ni les droits ni le quota.

### 6.8 Quotas

- Quota **par compte Premium**, indépendant du nombre de cercles.
- Le quota compte les **octets d'originaux** ; les dérivés, miniatures et sauvegardes sont des coûts plateforme.
- Les médias partagés sont comptés chez le contributeur, une seule fois.
- La consultation par un autre membre ne consomme pas son quota.
- Seuils d'alerte : 80 %, 90 %, 100 %.
- À 100 %, les nouveaux uploads sont bloqués ; la consultation reste possible.
- Réservation de quota avant upload, réconciliation nocturne, journal `storage_ledger`.
- Extensions payantes possibles : packs de 100 Go, 500 Go, 1 To, ou palier supérieur.
- Politique d'usage raisonnable : pas de revente de stockage, pas de compte partagé, pas d'archivage professionnel massif.

### 6.9 Export

- Archive ZIP64, découpée en parties de 10 Go par défaut.
- Manifeste JSON : identifiants, noms d'origine, dates, SHA-256, Albums, cercles, métadonnées.
- Arborescence compréhensible : `Albums/`, `Souvenirs/`, `Notre histoire/`, `Timeline/`, `Messages/`, `Documents/`.
- Fichier `README.txt` expliquant l'organisation et les formats.
- Checksums vérifiables.
- URL signée de courte durée, renouvelable pendant 30 jours.
- Option de chiffrement de l'archive avec un mot de passe fort, jamais transmis par e-mail.
- Export des legs uniquement après libération et pour le destinataire concerné.
- Export familial soumis aux permissions individuelles ; un admin ne peut pas exporter les contenus privés des autres.

### 6.10 Suppression

1. Demande ou expiration de la rétention.
2. Vérification des obligations légales et des `legal_holds`.
3. Suppression logique immédiate : le contenu n'est plus accessible.
4. Préavis si la loi l'exige.
5. Purge physique des objets et des dérivés.
6. Purge ou crypto-shredding des clés de legs.
7. Purge des sauvegardes selon le calendrier documenté.
8. Certificat de suppression et journal d'audit.

**Cas particulier des legs :** la suppression d'un message non libéré doit être une décision de l'auteur ou une conséquence d'une politique de rétention validée. Elle ne doit jamais être un effet de bord d'une suppression de compte non confirmée.

### 6.11 Sécurité du stockage

- Buckets privés par défaut, aucun listing public.
- URLs signées de 5 minutes pour les médias, 24 heures pour les exports.
- Support des requêtes `Range` pour la vidéo.
- Contrôle du type MIME réel, pas seulement de l'extension.
- Antivirus et analyse des fichiers avant publication.
- En-têtes de sécurité, CSP, protection contre le hotlinking.
- Journalisation des accès aux preuves et aux legs.
- Aucun accès administrateur direct aux objets ; accès via fonctions et justificatifs.

### 6.12 Maîtrise des coûts

| Levier | Effet |
|---|---|
| Archivage froid | Réduit le coût des originaux anciens |
| Dérivés optimisés | Réduit l'egress et améliore l'expérience |
| CDN | Réduit le coût et la latence |
| Plafond d'usage raisonnable | Évite les abus |
| Extensions payantes | Aligne le prix sur la consommation |
| Surveillance par utilisateur | Détecte les comptes anormaux |
| Compression des miniatures | Coût minime, impact fort |
| Politique de purge | Évite la conservation indéfinie |

### 6.13 Risques spécifiques au stockage

- **Perte silencieuse** : objet absent ou corrompu, détecté trop tard. Mitigation : scrub, checksums, alertes.
- **Coût d'egress explosif** : vidéos regardées en boucle. Mitigation : CDN, cache, qualité adaptative, fair use.
- **Sauvegarde non restaurée** : backup présent mais inutilisable. Mitigation : tests réels.
- **Fuite par URL signée** : lien partagé. Mitigation : TTL court, liaison au compte, watermark optionnel.
- **Objet orphelin** : fichier sans métadonnées. Mitigation : réconciliation bucket/base.
- **Métadonnée orpheline** : ligne sans objet. Mitigation : job de cohérence.
- **Lock-in** : API propriétaire. Mitigation : S3-compatible, manifeste, export.

---

## 7. CHIFFREMENT DES MESSAGES DIFFÉRÉS

### 7.1 Modèle de menace

| Menace | Scénario | Réponse attendue |
|---|---|---|
| Administrateur curieux | Un employé veut lire un message avant libération | Aucun accès direct ; clés dans KMS/HSM ; double contrôle ; audit |
| Compromission base | Fuite de PostgreSQL | Contenus chiffrés ; métadonnées minimales ; pas de clé en base |
| Compromission stockage | Fuite des objets | Ciphertext uniquement ; clés séparées |
| Compromission client | Téléphone volé ou malveillant | Clé protégée par Keystore/Keychain ; biométrie locale ; révocation d'appareil |
| Destinataire malveillant | Un destinataire diffuse le message | Impossible à empêcher techniquement ; filigrane, conditions, recours |
| Libération prématurée | Erreur ou fraude | Preuve, double validation, grâce, contestation, quorum |
| Perte de clé | Appareil perdu, auteur décédé | Clé de récupération, coffre-fort à quorum, procédure de secours |
| Compromission KMS | Insider ou attaque | HSM, séparation des rôles, quorum, rotation, audit |
| Contrainte légale | Réquisition judiciaire | Minimisation, coffre à quorum, transparence, contestation juridique |
| Obsolescence cryptographique | Algorithme cassé dans 20 ans | Agilité, versions, migration, hybridation post-quantique |
| Suppression incomplète | Données restant en backup | Crypto-shredding, purge des clés, calendrier de backups |

### 7.2 Deux domaines distincts

| Domaine | Messagerie classique | Messages différés |
|---|---|---|
| Objectif | Confidentialité des échanges courants | Confidentialité jusqu'à libération conditionnelle |
| Chiffrement | TLS + chiffrement au repos + RLS | Chiffrement côté client par enveloppe + coffre de libération |
| Clés | KMS plateforme, rotation annuelle | CEK par message, enveloppes destinataires, clé de libération à quorum |
| Accès serveur | Possible dans un cadre d'exploitation encadré | Interdit avant libération ; accès de libération contrôlé |
| Recherche | Serveur possible | Interdite avant libération ; locale après |
| IA | Optionnelle, consentie | Interdite avant libération |
| Sauvegarde | Chiffrée au repos | Ciphertext + enveloppes ; clés sauvegardées séparément |
| Suppression | Suppression logique puis physique | Crypto-shredding + purge |

**Règle :** aucune clé, aucun algorithme, aucun bucket ni rôle IAM ne doit être partagé entre les deux domaines.

### 7.3 Hiérarchie de clés

```
RACINE DE CONFIANCE (KMS/HSM, UE)
│
├── media-root ............. enveloppe des DEK de médias classiques
├── backup-root ............ chiffrement des sauvegardes
├── legacy-release ......... autorité de libération des legs
│     └── quorum 2-de-3 : plateforme + custodian indépendant + récupération auteur
│
├── CLÉS UTILISATEUR
│     ├── identity_x25519 .. réception des enveloppes de CEK
│     ├── signing_ed25519 .. signature des manifestes
│     └── recovery ......... récupération de compte et de contenu
│
└── CLÉS DE CONTENU
      └── CEK 256 bits par message/version
            ├── enveloppe destinataire 1
            ├── enveloppe destinataire 2
            ├── enveloppe auteur (prévisualisation/récupération)
            └── enveloppe de libération (KMS/quorum)
```

**Principes :**
- La clé racine ne quitte jamais le HSM.
- Les clés privées utilisateur ne sont jamais stockées en clair.
- Chaque message a sa propre CEK ; une compromission ne contamine pas les autres.
- Les enveloppes sont liées au destinataire, au message et à la version.
- La clé de libération est distincte de la clé de messagerie classique.

### 7.4 Schéma d'enveloppe

**Algorithmes proposés (suite v1) :**

| Fonction | Algorithme | Justification |
|---|---|---|
| Chiffrement de contenu | XChaCha20-Poly1305 ou AES-256-GCM | AEAD, nonces étendus, performant |
| Gros fichiers | SecretStream (libsodium) ou AES-GCM par chunks | Streaming sans charger tout le fichier |
| Échange de clés | X25519 + HKDF-SHA256 | Standard, rapide, disponible |
| Signature | Ed25519 | Signatures courtes, vérifiables hors ligne |
| Empreinte | SHA-256 | Intégrité, compatibilité |
| Dérivation | HKDF-SHA256 | Séparation des usages |

**Structure logique d'une enveloppe :**

- `version` : version du schéma.
- `suite` : identifiant des algorithmes.
- `message_id`, `message_version`, `recipient_id`.
- `ephemeral_public_key` : clé publique éphémère X25519.
- `nonce` : nonce du chiffrement de la CEK.
- `ciphertext` : CEK chiffrée.
- `aad_hash` : empreinte des données contextuelles.
- `signature` : signature Ed25519 de l'émetteur.

**Données authentifiées (AAD) :** identifiant du message, version, auteur, destinataire, date de création, suite cryptographique. Cela empêche de déplacer une enveloppe d'un message ou d'un destinataire à un autre.

**Signature du manifeste :** à chaque scellement, l'auteur signe la liste des contenus, des destinataires et des empreintes. Le destinataire peut vérifier que le message n'a pas été altéré et qu'il provient bien de l'auteur.

### 7.5 Création et scellement

1. L'auteur crée un message en clair sur son appareil.
2. Le client génère une CEK aléatoire de 256 bits.
3. Le contenu est chiffré localement : texte, audio, vidéo, photos, documents.
4. La CEK est enveloppée pour :
   - la clé publique `identity_x25519` de chaque destinataire connu ;
   - la clé de récupération de l'auteur ;
   - la clé de libération `legacy-release` (KMS/quorum).
5. Les destinataires sans compte reçoivent une enveloppe de réclamation : un secret à usage unique, chiffré pour le KMS, libéré après vérification d'identité.
6. Le client envoie le ciphertext, les enveloppes et le manifeste signé.
7. Le serveur vérifie la signature, la taille, les types, l'absence de doublon, puis stocke dans `legacy-sealed`.
8. Le message passe en `sealed` ; toute modification crée une nouvelle version et de nouvelles enveloppes.
9. L'ancienne version est crypto-détruite après un délai de sécurité.

**Règles :**
- Aucun titre, texte, nom de destinataire ou légende en clair dans les métadonnées.
- Les listes de destinataires sont chiffrées ou hachées ; le serveur ne connaît que les identifiants nécessaires à la livraison.
- Le brouillon peut rester local ; le scellement est explicite et confirmé.
- Une période de réflexion de 7 jours avant scellement définitif est recommandée.

### 7.6 Libération

#### Cas A — Date programmée

1. Un cron vérifie les messages `scheduled` arrivés à échéance.
2. Le service vérifie que le message n'est pas annulé, suspendu ou bloqué.
3. Il crée un `release_grant` limité au message et au destinataire.
4. Le destinataire est notifié ; il se connecte, vérifie son identité si nécessaire.
5. Le service libère l'enveloppe ; le client déchiffre localement.
6. Le journal enregistre l'heure, le destinataire, le canal et le résultat.
7. Une double livraison est empêchée par contrainte unique et machine à états.

**Annulation :** l'auteur peut annuler jusqu'à la libération. Après libération, aucun rappel n'est techniquement possible ; l'interface doit l'expliquer clairement.

#### Cas B — Décès documenté

1. Un dossier `legacy_case` est ouvert par un contact de confiance, un proche ou une autorité, avec preuve.
2. Le dossier passe en `evidence_review` ; un officier de legs vérifie les pièces.
3. Un relecteur indépendant confirme la décision.
4. Une période de grâce est ouverte ; l'auteur est alerté par tous les canaux disponibles.
5. En l'absence d'annulation ou de contestation, le dossier passe en `release_approved`.
6. Le service de libération crée un `release_grant` par message et par destinataire.
7. Le KMS/HSM vérifie le quorum, la signature du grant et l'état du dossier.
8. La CEK est déchiffrée ou ré-enveloppée vers la clé publique du destinataire, dans un environnement durci.
9. Le destinataire télécharge le ciphertext, déchiffre localement, vérifie la signature et l'empreinte.
10. Le journal et le KMS enregistrent l'opération ; le grant expire.

**Quorum recommandé :**
- **Option A — coffre géré renforcé** : KMS/HSM avec double contrôle, officier de legs + relecteur indépendant, audit, rotation. La plateforme a techniquement la capacité de déchiffrer ; ce n'est pas du zéro-connaissance.
- **Option B — coffre à quorum cryptographique** : clé de libération répartie 2-de-3 entre la plateforme, un custodian indépendant (notaire/association) et la récupération de l'auteur. Aucune partie seule ne peut libérer. Plus complexe, plus coûteux, plus sûr.
- **Recommandation** : option B pour le lancement du module de legs, ou option A avec custodian indépendant et audit externe si le budget ne permet pas B.

### 7.7 Récupération et perte de clé

| Situation | Procédure | Conséquence |
|---|---|---|
| Auteur change d'appareil | Transfert de clé approuvé par l'ancien appareil, ou clé de récupération | Les messages restent accessibles |
| Auteur perd son appareil | Révocation, nouvelle paire de clés, ré-enveloppement des CEK | Les anciennes enveloppes sont ré-enveloppées |
| Auteur perd sa clé de récupération | Récupération sociale avec contacts + délai + double validation | Possible mais encadrée ; jamais silencieuse |
| Destinataire perd son appareil | Vérification d'identité, nouvelle clé, ré-enveloppement | Le message reste livrable |
| Destinataire décède | Substitution selon directive ou héritiers, vérification | Pas de libération automatique à un tiers |
| KMS indisponible | Clé multi-région, sauvegarde HSM, plan de reprise | Service de libération suspendu, pas de perte |
| Clé compromise | Révocation, rotation, ré-enveloppement, notification | Audit et décision de sécurité |

**Règle d'or :** une perte de clé ne doit jamais devenir une perte de souvenir silencieuse. L'application doit détecter, alerter et proposer une procédure avant que l'auteur ne disparaisse.

### 7.8 Ce que le système garantit — et ce qu'il ne garantit pas

**Garanties :**
- Le contenu n'est pas lisible par un administrateur seul.
- Le contenu n'est pas lisible depuis la base ou le stockage sans les clés.
- Un destinataire ne peut pas lire l'enveloppe d'un autre.
- Une altération du ciphertext est détectée.
- Une libération prématurée est empêchée par la procédure et le quorum.
- Une suppression peut rendre les données définitivement illisibles (crypto-shredding).

**Limites à documenter publiquement :**
- Un destinataire autorisé peut copier ou diffuser un message après réception.
- Un appareil compromis peut exposer les contenus déchiffrés.
- Une autorité judiciaire peut contraindre la plateforme ou le custodian ; le quorum réduit ce risque mais ne l'annule pas.
- Une faille dans le client, le KMS ou le HSM peut compromettre la confidentialité.
- La perte simultanée de toutes les clés de récupération rend les messages illisibles.
- Le système n'est pas « zéro connaissance » si la plateforme détient une part de libération.

**Communication :** ne jamais promettre « inviolable », « impossible à lire » ou « zéro connaissance » sans preuve technique et audit. Utiliser une formulation vérifiable : « chiffré de bout en bout, avec coffre-fort de transmission à quorum indépendant » uniquement si c'est exact.

### 7.9 Agilité cryptographique et post-quantique

- Champ `crypto_suite` versionné sur chaque message et chaque enveloppe.
- Support de plusieurs suites en parallèle pendant les migrations.
- Rotation annuelle des clés KMS ; rotation des clés utilisateur à la demande.
- Ré-enveloppement progressif des messages lors des migrations.
- Veille ANSSI/NIST ; plan de migration post-quantique.
- Suite v2 envisagée : X25519 + ML-KEM-768 pour l'échange, AES-256-GCM pour le contenu, Ed25519 + ML-DSA pour les signatures.
- Les anciennes versions restent déchiffrables tant que la migration n'est pas terminée.
- Aucune suppression de clé sans migration préalable ou décision de crypto-shredding.

### 7.10 Cérémonie des clés et exploitation

- Génération des clés racines lors d'une cérémonie documentée, avec témoins.
- Séparation des rôles : sécurité, legs, DPO, direction.
- Accès au KMS par rôle IAM minimal, MFA, IP restreinte.
- Journalisation de chaque opération KMS, conservation légale.
- Sauvegarde des clés racines selon procédure HSM, pas dans un simple coffre-fort logiciel.
- Exercice annuel de perte de clé et de restauration.
- Audit externe du code cryptographique et des procédures.
- Bug bounty ou test d'intrusion avant lancement du module de legs.

### 7.11 Décisions à valider pour le chiffrement

1. **Option A ou B** pour le coffre de libération.
2. **Qui est le custodian indépendant** : notaire, association, prestataire spécialisé ?
3. **Politique de récupération** : clé de récupération seule, récupération sociale, ou les deux ?
4. **Sort des messages programmés après le décès** : livraison automatique à la date prévue ou suspension jusqu'à instruction ?
5. **Niveau de confidentialité promis publiquement** : « chiffré avec coffre à quorum » ou « E2EE » ?
6. **Accès de l'IA** : strictement aucun avant libération, ou résumé local sur l'appareil de l'auteur uniquement ?
7. **Audit cryptographique** : budget et cabinet indépendant.
8. **Conservation des enveloppes** : durée, rotation, purge.

---

## 8. DROITS DE TRANSMISSION POSTHUME

### 8.1 Acteurs et droits

| Acteur | Peut | Ne peut pas |
|---|---|---|
| Auteur | Créer, modifier, sceller, suspendre, annuler, désigner, révoquer, exporter | Se libérer lui-même d'une obligation légale |
| Contact de confiance | Signaler, témoigner, confirmer l'identité, recevoir des alertes | Lire les messages, modifier les destinataires, décider seul |
| Destinataire | Recevoir, consulter, exporter ce qui le concerne, contester | Accéder aux messages des autres |
| Officier de legs | Instruire, vérifier les preuves, proposer une décision | Décider seul, lire les contenus |
| Relecteur indépendant | Contrôler, confirmer, bloquer | Accéder aux contenus, modifier les volontés |
| Héritier / ayant droit | Exercer les droits prévus par la loi, demander accès/effacement | Accéder automatiquement aux messages privés |
| Tiers représenté | Demander retrait/restriction pour droit à l'image | Accéder aux messages |
| Administration plateforme | Support, sécurité, conformité | Accès libre aux contenus |
| Autorité judiciaire | Requérir, selon la loi | Contourner le quorum sans procédure |

### 8.2 Cycle de vie d'une politique de legs

```
draft → active → suspended → revoked
                 │
                 └── exécutée après un dossier de décès validé
```

**Règles :**
- Une seule politique active par utilisateur.
- La politique contient les volontés, les destinataires, les seuils, la grâce, les directives et les contacts.
- Toute modification après scellement crée une nouvelle version ; les messages déjà scellés ne sont pas modifiés silencieusement.
- La révocation est possible tant qu'aucune libération n'a eu lieu.
- L'auteur peut désigner un steward mémoriel et un responsable posthume des données.

### 8.3 Machine à états d'un dossier de décès

```
wellbeing_check (inactivité)
        │  jamais un dossier de décès
        ▼
case_opened → evidence_pending → under_review → grace_period
                                                   │
                    ┌──────────────────────────────┼──────────────┐
                    ▼                              ▼              ▼
                contested                      approved        rejected
                    │                              │
                    ▼                              ▼
                suspended                      releasing → released
                                                   │
                                                   └── partially_released
```

**États :**
- `case_opened` : un signalement recevable est enregistré.
- `evidence_pending` : pièces demandées, délai de dépôt.
- `under_review` : vérification par l'officier de legs et le relecteur indépendant.
- `grace_period` : délai de sécurité avant libération.
- `contested` : contestation reçue, libération gelée.
- `suspended` : suspension pour enquête, incapacité ou doute.
- `approved` : décision de libération.
- `releasing` : libération en cours, par destinataire.
- `released` / `partially_released` : livraison effectuée.
- `rejected` : dossier rejeté, motivé.
- `cancelled` : annulation par l'auteur ou retrait du signalement.

**Règles :**
- Une seule procédure active par politique.
- Chaque transition est motivée, horodatée, signée et journalisée.
- Aucune transition automatique de `under_review` vers `released` sans double validation.
- L'inactivité ne crée jamais un `case_opened` ; elle crée un `wellbeing_check`.

### 8.4 Preuves et vérification

**Preuves acceptées (à valider juridiquement) :**
- Acte de décès officiel, avec identité complète et date de naissance correspondantes.
- Vérification dans un registre officiel ou un service habilité (INSEE, matchID ou équivalent), si accessible légalement.
- Certificat de décès, avis d'obsèques, lettre de notaire, jugement ou document d'état civil.
- Pièce d'identité du déclarant et vérification de son identité.
- Pour les ressortissants hors France : documents consulaires ou équivalents, avec conseil local.

**Exigences :**
- Au moins une preuve officielle primaire.
- Une seconde source indépendante pour les dossiers à risque (destinataire mineur, somme importante, conflit familial connu).
- Correspondance stricte nom/prénom/date de naissance ; pas de correspondance approximative.
- Vérification de l'authenticité du document (autorité émettrice, métadonnées, cohérence).
- Déclarant non intéressé au premier chef, ou contrôle renforcé s'il est destinataire.
- Conservation chiffrée des preuves, accès nominatif, purge après délai.

**Ce que la plateforme ne fait pas :**
- Elle ne « constate » pas juridiquement un décès.
- Elle ne délivre pas d'acte de décès.
- Elle ne se substitue pas à un notaire ou à un juge.
- Elle ne libère pas sur une simple déclaration familiale.

### 8.5 Délai de grâce et contestation

- **Grâce minimale :** 14 jours après acceptation des preuves, configurable jusqu'à 30 jours.
- **Notification de l'auteur :** tous les canaux disponibles (push, e-mail, SMS, contact de confiance), message neutre et non anxiogène.
- **Annulation par l'auteur :** possible jusqu'à la libération, avec authentification forte.
- **Contestation :** toute personne ayant un intérêt légitime peut contester ; la libération est immédiatement gelée.
- **Instruction de la contestation :** vérification, échanges, décision motivée, recours.
- **Incident :** si un doute subsiste, la libération reste suspendue ; le doute profite à la vie.

### 8.6 Libération et livraison

**Par destinataire, pas en bloc :**
- Chaque destinataire a son propre grant, sa propre vérification et son propre journal.
- Un destinataire indisponible ne bloque pas les autres.
- Un destinataire peut refuser ; le message reste archivé selon la politique.
- Un destinataire décédé est remplacé selon la directive de l'auteur, sinon selon la procédure des héritiers.
- Un destinataire mineur attend sa majorité, sauf directive contraire et accord du représentant légal.
- Un destinataire externe reçoit un lien à usage unique, sans contenu dans l'e-mail, avec vérification d'identité.
- Un lien non utilisé expire après 30 jours ; il peut être réémis après vérification.
- Une double livraison est empêchée par contrainte unique et idempotence.
- Le contenu n'est jamais envoyé en pièce jointe d'e-mail ou de SMS.

**Après livraison :**
- Le destinataire peut consulter et exporter ce qui le concerne.
- Il ne peut pas modifier, supprimer ou transférer l'accès à un tiers.
- La diffusion reste possible techniquement ; les conditions d'utilisation et le filigrane sont les seules protections.
- L'auteur ne peut plus rappeler le message ; l'interface doit l'expliquer avant scellement.

### 8.7 Droits de l'auteur, des héritiers et des tiers

- **Directives post-mortem :** l'auteur peut définir qui exerce les droits sur ses données après son décès, dans les limites du droit applicable.
- **Héritiers :** ils peuvent exercer les droits prévus par la loi, mais ne disposent pas d'un accès automatique aux messages privés ; les volontés de l'auteur et les droits des tiers priment.
- **Tiers représentés :** droit à l'image, droit à la voix, droit d'auteur ; procédure de retrait, de restriction ou de suppression.
- **Contenus illicites :** signalement, retrait, conservation des preuves, autorités compétentes.
- **Contestation d'un message :** un destinataire ou un tiers peut demander une revue ; le message peut être suspendu sans être supprimé.
- **Succession des cercles :** un steward désigné prend le relais ; à défaut, le cercle passe en lecture seule et la plateforme ne nomme pas arbitrairement un administrateur.

### 8.8 Journalisation, audit et preuve

- Chaîne de hachage des événements du dossier : chaque événement contient le hash du précédent.
- Journal des preuves : hash, auteur du dépôt, vérificateur, date, décision.
- Journal des approbations : deux personnes distinctes, signatures, motifs.
- Journal des requêtes KMS : identifiant de requête, clé utilisée, résultat, jamais la clé.
- Journal des livraisons : destinataire, canal, tentative, statut, erreur.
- Export du dossier pour un juge, un notaire ou un héritier, avec vérification d'intégrité.
- Conservation : durée du dossier + délai légal ; purge sécurisée.

### 8.9 Niveaux de service et organisation

| Étape | Délai cible |
|---|---|
| Accusé de réception d'un signalement | 2 jours ouvrés |
| Demande de pièces | 2 jours ouvrés |
| Décision après dossier complet | 15 jours calendaires |
| Ouverture de la grâce | Immédiate après décision |
| Libération après grâce | 24 heures |
| Traitement d'une contestation | 48 heures pour le gel, 15 jours pour la décision |
| Réponse à un destinataire | 2 jours ouvrés |

**Organisation minimale :**
- Un officier de legs formé, distinct du support.
- Un relecteur indépendant (notaire, association, prestataire) pour les décisions sensibles.
- Une astreinte pour les contestations et incidents.
- Une procédure d'escalade juridique.
- Une assurance responsabilité civile professionnelle et cyber.

### 8.10 Ce que la plateforme ne doit jamais faire

- Libérer sur la seule inactivité.
- Libérer sur une déclaration unique non vérifiée.
- Laisser un administrateur seul décider.
- Lire les messages pour « vérifier » leur contenu.
- Modifier les destinataires après le décès.
- Publier un message dans un cercle sans autorisation.
- Considérer un message comme un testament.
- Conserver indéfiniment des preuves ou des données sans base légale.
- Facturer la libération d'un message à un destinataire.
- Utiliser l'IA pour déclarer un décès ou décider d'une libération.

### 8.11 Cadre juridique à faire valider

- **RGPD** : base légale, minimisation, durée, droits, DPIA, sous-traitants, transferts.
- **Loi Informatique et Libertés** : droits des personnes décédées, directives post-mortem, responsable désigné.
- **Droit à l'image et droit à la voix** : consentement, retrait, exceptions.
- **Droit d'auteur** : contenus déposés, citations, œuvres collectives.
- **Droit de la consommation** : abonnement, engagement, rétractation, résiliation, renouvellement.
- **Droit des successions** : ne pas créer de testament irrégulier ; distinguer legs de messages.
- **Responsabilité** : erreur de libération, diffamation, contenu illicite, données de tiers.
- **Assurance** : couverture des risques de libération erronée et de violation de données.

**Recommandation :** consulter un avocat français spécialisé en numérique/successions et un DPO externe avant l'ouverture du module de legs. Pour les utilisateurs hors France, limiter le service ou adapter la procédure.

### 8.12 Décisions à valider pour le posthume

1. Qui est l'autorité de validation : plateforme + relecteur indépendant, notaire, association ?
2. Quelles preuves sont acceptées, et dans quels pays ?
3. Quelle grâce minimale : 14, 21 ou 30 jours ?
4. Que devient un message programmé si l'auteur décède avant la date ?
5. Que devient un message si le destinataire est mineur, décédé ou injoignable ?
6. Les héritiers peuvent-ils consulter les messages non destinés ? (Recommandation : non, sauf obligation légale.)
7. Qui paie la conservation longue durée ?
8. Quel niveau d'assurance et de garantie financière ?

---

## 9. TIMELINE FAMILIALE

### 9.1 Trois timelines distinctes

| Type | Propriétaire | Usage | Modération |
|---|---|---|---|
| Personnelle | Un utilisateur | Chronologie de sa vie, privée par défaut | L'utilisateur |
| Familiale | Un cercle | Histoire partagée, contributions des membres | Steward du cercle |
| Mémorielle | Un cercle + steward désigné | Timeline d'une personne décédée, contenus autorisés | Steward + règles posthumes |

**Principe :** une timeline n'est pas un album. C'est un **index chronologique d'événements**, chacun relié à des sources (médias, souvenirs, récits, messages autorisés). Un même média peut apparaître dans plusieurs timelines sans duplication.

### 9.2 Modèle et provenance

Chaque entrée porte :
- une date ou une période, avec précision (`exact`, `month`, `year`, `decade`, `circa`, `before`, `after`) ;
- une source (`manual`, `media`, `memory`, `story`, `message`, `ai`, `import`) ;
- un identifiant de source et des références vérifiables ;
- un statut (`proposed`, `validated`, `rejected`, `archived`) ;
- un niveau de confiance ;
- un contributeur et un validateur ;
- une visibilité et un statut de consentement des personnes citées.

**Règle absolue :** aucune entrée ne peut être publiée sans source. L'IA peut proposer, jamais valider.

### 9.3 Sources et pipeline IA

```
Médias (dates, lieux, personnes)
Souvenirs et récits
Messages autorisés
Documents et transcriptions
        │
        ▼
Extraction → déduplication → regroupement → proposition d'événement
        │
        ▼
File de validation humaine (proposé / corrigé / refusé)
        │
        ▼
Timeline validée → export, recherche, livre
```

**Fonctions IA autorisées :**
- Extraire des dates, lieux et personnes à partir de métadonnées et de textes.
- Regrouper des médias en événements probables.
- Proposer un titre, un résumé, une catégorie.
- Détecter les doublons et les incohérences.
- Transcrire les audios/vidéos avec consentement.
- Rechercher dans les contenus autorisés.

**Fonctions interdites :**
- Inventer un événement, une date ou une personne.
- Attribuer une photo à une personne sans validation.
- Publier automatiquement.
- Modifier une entrée validée sans trace.
- Accéder aux messages différés non libérés.
- Utiliser les contenus pour entraîner un modèle.

### 9.4 Consentement et vie privée

- Les personnes vivantes taguées doivent pouvoir accepter, refuser ou demander le retrait.
- Les mineurs sont protégés : pas de tag public, consentement parental.
- Les lieux précis peuvent être masqués (domicile, école, santé).
- Chaque entrée a une visibilité : privée, cercle, partagée, mémorielle.
- Le droit à l'image et le droit à la voix priment sur le désir de complétude.
- Les données de santé, de religion, d'orientation sexuelle ou d'opinion politique ne sont pas inférées.
- L'IA ne déduit pas de caractéristiques sensibles.

### 9.5 Timeline posthume

- L'auteur choisit ce qui peut être publié après son décès : timeline, albums, souvenirs, messages.
- Le steward désigné modère les contributions familiales.
- Les contributions sont **identifiées séparément** des contenus originaux : « ajout familial », « correction », « souvenir ».
- Les originaux ne sont jamais réécrits ; les ajouts sont des couches.
- Les personnes vivantes représentées peuvent demander un retrait.
- La timeline mémorielle est en lecture seule pour les contenus originaux, collaborative pour les ajouts.
- Un bandeau indique clairement le statut mémoriel et la date de dernière mise à jour.

### 9.6 Expérience utilisateur et accessibilité

- Chronologie verticale, groupée par décennie/année.
- Filtres : personne, lieu, thème, type de média, source.
- Recherche plein texte et recherche par date approximative.
- « À cette date » et « il y a X ans ».
- Mode Confort : texte plus grand, moins d'éléments par écran.
- Mode Facilité : navigation vocale, boutons larges, lecture audio, parcours simplifié.
- Réduction des animations, contrastes WCAG 2.2 AA, lecteurs d'écran.
- Export « livre de famille » en PDF, avec mise en page lisible et images.

### 9.7 Export et portabilité

- JSON structuré : timeline, entrées, sources, médias, consentements.
- CSV pour les tableurs.
- PDF livre de famille.
- Médias avec sidecars de métadonnées.
- Manifeste et checksums.
- Un export ne contient que ce que l'utilisateur a le droit de voir.

### 9.8 Risques spécifiques

| Risque | Mitigation |
|---|---|
| Hallucination IA | Source obligatoire, statut proposé, validation humaine |
| Fausse association de personne | Confirmation explicite, opt-in, retrait |
| Date erronée | Précision déclarée, confiance, correction |
| Conflit familial | Rôles clairs, steward, contestation, médiation |
| Vie privée | Visibilité par entrée, consentement, minimisation |
| Surcharge visuelle | Mode Confort, pagination, regroupement |
| Coût IA | Quotas, traitement par lot, fournisseur UE |
| Perte de contexte | Sidecars, sources, historique des révisions |

### 9.9 Périmètre MVP de la timeline

1. Création manuelle d'événements.
2. Association de médias existants.
3. Date précise ou approximative.
4. Validation par l'utilisateur.
5. Timeline personnelle privée.
6. Partage à un cercle.
7. Export JSON/PDF simple.
8. Pas d'IA au lancement, ou IA limitée à la proposition de dates à partir des métadonnées.

L'IA de regroupement, la timeline familiale collaborative et la timeline mémorielle viennent ensuite, après validation du modèle de consentement.

---

## 10. RISQUES ET COÛTS

### 10.1 Registre des risques

| ID | Risque | Probabilité | Impact | Mitigation | Propriétaire |
|---|---|---|---|---|---|
| R-01 | Libération prématurée d'un message (faux décès) | Moyenne | Critique | Preuves multiples, double validation, grâce, contestation, assurance | Legs + direction |
| R-02 | Perte de clé rendant les legs illisibles | Moyenne | Critique | Clé de récupération, coffre à quorum, exercices, export | Sécurité |
| R-03 | Arrêt de la plateforme / disparition du porteur | Moyenne | Critique | Fonds de continuité, entité pérenne, code escrow, plan de reprise | Direction |
| R-04 | Accès insider aux contenus | Faible | Critique | KMS/HSM, double contrôle, audit, moindre privilège | Sécurité |
| R-05 | Violation de données (base ou stockage) | Moyenne | Élevé | Chiffrement, RLS, pen test, détection, plan d'incident | Sécurité + DPO |
| R-06 | Non-conformité RGPD / droits post-mortem | Moyenne | Élevé | DPIA, juriste, registre, consentements, procédures | DPO |
| R-07 | Coût de stockage/egress supérieur au revenu | Élevée | Élevé | Fair use, archivage froid, extensions, surveillance | Finance |
| R-08 | Obsolescence cryptographique | Faible à moyen | Élevé | Agilité, versions, migration, veille ANSSI/NIST | Sécurité |
| R-09 | Hallucination IA / faux souvenir | Moyenne | Moyen | Sources obligatoires, validation humaine, statut proposé | Produit + IA |
| R-10 | Verrouillage fournisseur | Moyenne | Moyen | PostgreSQL/S3 standards, IaC, export, plan de sortie | Architecture |
| R-11 | Sauvegarde corrompue ou non restaurable | Moyenne | Élevé | 3-2-1, object lock, tests de restauration | Exploitation |
| R-12 | Fraude au paiement / chargeback | Moyenne | Moyen | Stripe/MoR, 3DS, règles, blocage entitlements | Finance |
| R-13 | Conflit familial / harcèlement | Moyenne | Moyen | Rôles, blocage, signalement, médiation, steward | Support |
| R-14 | Accessibilité insuffisante | Moyenne | Moyen | WCAG 2.2 AA, tests utilisateurs âgés, trois modes | Design |
| R-15 | Protection des mineurs | Moyenne | Élevé | Âge minimum, consentement parental, restrictions, majorité pour les legs | DPO + produit |
| R-16 | Droit à l'image / droit d'auteur | Élevée | Moyen | Consentement, retrait, visibilité, procédure | Juridique |
| R-17 | Dépendance à une seule personne | Élevée | Critique | Documentation, binôme, astreinte, assurance, succession | Direction |
| R-18 | Dérive du périmètre | Élevée | Élevé | Roadmap par phases, MVP, critères de sortie | Produit |
| R-19 | Rejet App Store / Play Store | Moyenne | Moyen | Conformité, politique de contenu, tests, âge | Mobile |
| R-20 | Notification de fin de vie mal comprise | Moyenne | Moyen | Langage neutre, multi-canal, désactivation, support | Produit |

### 10.2 Hypothèses économiques

- Prix Premium : **10 € TTC/mois** (à confirmer ; la TVA réduit le revenu net).
- Engagement : 12 mois, 120 € minimum.
- Stockage inclus : 250 Go, traité comme plafond d'usage raisonnable.
- Stockage moyen observé : 50 Go (scénario de base), 100 Go (prudent), 250 Go (stress).
- Coût stockage Supabase : ordre de 0,02 $/Go/mois.
- Sauvegarde indépendante : ordre de 6 $/To/mois.
- Egress : ordre de 0,09 $/Go, atténué par CDN et cache.
- Change : 1 $ ≈ 0,92 €.
- Les coûts ci-dessous sont des ordres de grandeur, pas des devis.

### 10.3 Coût d'infrastructure mensuel par scénario

**Scénario de base : 50 Go moyens par Premium.**

| Poste | 100 Premium | 1 000 Premium | 10 000 Premium |
|---|---:|---:|---:|
| Stockage (5/50/500 To) | 105 $ | 1 050 $ | 10 500 $ |
| Sauvegarde indépendante | 30 $ | 300 $ | 3 000 $ |
| Egress / CDN | 45 $ | 450 $ | 4 500 $ |
| Supabase + compute + PITR | 150 $ | 400 $ | 1 500 $ |
| KMS/HSM | 50 $ | 100 $ | 300 $ |
| Workers / jobs | 50 $ | 150 $ | 600 $ |
| E-mail / push / SMS | 30 $ | 100 $ | 400 $ |
| IA (plafonnée) | 100 $ | 500 $ | 3 000 $ |
| Monitoring / outils | 100 $ | 200 $ | 500 $ |
| **Total infrastructure** | **≈ 660 $** | **≈ 3 250 $** | **≈ 24 300 $** |
| Revenu brut | 1 000 € | 10 000 € | 100 000 € |
| Marge avant support/juridique | ≈ 40 % | ≈ 70 % | ≈ 76 % |

**Scénario stress : 250 Go moyens par Premium.**

| Poste | 100 Premium | 1 000 Premium | 10 000 Premium |
|---|---:|---:|---:|
| Stockage (25/250/2 500 To) | 525 $ | 5 250 $ | 52 500 $ |
| Sauvegarde indépendante | 150 $ | 1 500 $ | 15 000 $ |
| Egress / CDN (10 %) | 225 $ | 2 250 $ | 22 500 $ |
| Supabase + compute + PITR | 200 $ | 500 $ | 2 000 $ |
| KMS/HSM | 50 $ | 100 $ | 300 $ |
| Workers / jobs | 100 $ | 300 $ | 1 200 $ |
| E-mail / push / SMS | 30 $ | 100 $ | 400 $ |
| IA (plafonnée) | 100 $ | 500 $ | 3 000 $ |
| Monitoring / outils | 100 $ | 200 $ | 500 $ |
| **Total infrastructure** | **≈ 1 480 $** | **≈ 10 700 $** | **≈ 97 400 $** |
| Revenu brut | 1 000 € | 10 000 € | 100 000 € |
| Marge avant support/juridique | **négative** | **quasi nulle** | **négative** |

**Conclusion financière :** le 250 Go ne peut pas être un remplissage moyen. Il doit être un plafond avec usage raisonnable, archivage froid et extensions payantes. Le seuil de viabilité se situe autour de 50 à 80 Go moyens, avec une surveillance par utilisateur.

### 10.4 Coût de développement

**Hypothèse : une équipe de 2 développeurs (Flutter + backend/Supabase), un designer à temps partiel, un QA à temps partiel, un juriste et un auditeur externes.**

| Phase | Durée estimée | Charge |
|---|---|---|
| Fondations, auth, design system | 2 à 3 mois | 3 à 4 mois-homme |
| Cercles, invitations, permissions | 2 mois | 3 mois-homme |
| Messagerie, médias, notifications | 3 à 4 mois | 5 à 6 mois-homme |
| Albums, souvenirs, stockage, export | 3 à 4 mois | 5 à 6 mois-homme |
| IA, voix, recherche | 2 à 3 mois | 3 à 4 mois-homme |
| Timeline | 2 à 3 mois | 3 à 4 mois-homme |
| Legs, contacts, vérification, libération | 4 à 6 mois | 6 à 8 mois-homme |
| Audit, recette, préproduction, lancement | 2 à 3 mois | 3 à 4 mois-homme |
| **Total** | **12 à 18 mois** | **30 à 40 mois-homme** |

**Fourchette budgétaire :**
- Développement : 250 000 € à 500 000 € selon le taux journalier et l'expérience.
- Design, accessibilité, tests : 30 000 € à 60 000 €.
- Juridique, DPIA, CGU/CGV, post-mortem : 15 000 € à 40 000 €.
- Audit cryptographique indépendant : 15 000 € à 40 000 €.
- Test d'intrusion : 8 000 € à 20 000 €.
- Assurance, société, comptabilité : 5 000 € à 15 000 €.
- **Total de lancement : 320 000 € à 675 000 €**, hors coûts d'exploitation et hors salaires internes.

**Version bootstrappée :** un seul développeur très senior, 24 à 36 mois, avec un périmètre réduit et un lancement progressif. Le coût d'opportunité reste élevé, et les risques de dépendance à une personne augmentent.

### 10.5 Coûts récurrents

| Poste | Estimation mensuelle |
|---|---:|
| Infrastructure (1 000 Premium, 50 Go moyens) | 3 000 € à 4 000 € |
| Support / modération | 1 000 € à 3 000 € |
| Juridique / DPO | 1 000 € à 3 000 € |
| Maintenance et évolutions | 3 000 € à 8 000 € |
| Assurance | 200 € à 800 € |
| Audit / pen test (lissé) | 500 € à 1 500 € |
| **Total** | **8 700 € à 20 300 €** |

À 1 000 Premium, le revenu brut est de 10 000 €/mois. La marge est donc très dépendante du stockage, du support et de la maintenance. Le projet n'est pas viable à petite échelle sans maîtrise des coûts ou sans volume.

### 10.6 Coût de l'inaction et de la dette

- **Reporter la décision C-01** expose à devoir reconstruire le modèle de conservation après le lancement.
- **Reporter la décision C-04** expose à promettre une confidentialité impossible à tenir.
- **Reporter la décision C-03** expose à un lancement juridiquement fragile.
- **Reporter la décision C-06** expose à une faillite par egress.
- **Négliger les tests RLS** expose à une fuite entre cercles.
- **Négliger les tests de restauration** expose à une perte définitive de souvenirs.

### 10.7 Recommandations économiques

1. Traiter 250 Go comme un plafond, pas comme une moyenne.
2. Mesurer le stockage et l'egress par utilisateur dès le premier jour.
3. Proposer des packs d'extension et un palier supérieur.
4. Utiliser l'archivage froid pour les contenus anciens.
5. Négocier les engagements de stockage et l'egress avec le fournisseur.
6. Créer un fonds de conservation des legs, séparé du compte d'exploitation.
7. Souscrire une assurance cyber et responsabilité professionnelle.
8. Prévoir un plan de continuité si le porteur du projet disparaît.

---

## 11. VALIDATION DEMANDÉE

### 11.1 Ce que je considère comme acquis

- La vision, la signature et les sept piliers.
- La stack Flutter/Dart + Supabase/PostgreSQL.
- Le gratuit en lecture seule et le Premium participatif.
- La séparation abonnement/permissions.
- La conservation des originaux et l'empreinte SHA-256.
- La séparation des deux domaines cryptographiques.
- L'inactivité comme signal, jamais comme preuve.
- La validation humaine, la grâce et la contestation.
- Les trois environnements et l'accessibilité.

### 11.2 Décisions à prendre avant tout développement

| # | Décision | Options | Recommandation |
|---|---|---|---|
| D-01 | Conservation des legs après résiliation | Purge à 3 ans / fonds de conservation / contrat séparé | Fonds de conservation + contrat distinct |
| D-02 | Modèle de confidentialité | Coffre géré renforcé / coffre à quorum cryptographique | Coffre à quorum 2-de-3 |
| D-03 | Autorité de décès | Plateforme seule / plateforme + relecteur indépendant / notaire | Plateforme + relecteur indépendant, France/UE d'abord |
| D-04 | Stockage | 250 Go fair use / 100 Go + extensions / palier supérieur | 250 Go fair use + extensions + archivage froid |
| D-05 | Landing page | Flutter Web / site statique séparé | Site statique séparé, exception validée |
| D-06 | Hébergement | o2switch / Supabase Cloud UE / auto-hébergé | Supabase Cloud UE + KMS/backup externes |
| D-07 | Mineurs | Interdire / consentement parental / accès encadré | Consentement parental sous 15 ans, restrictions |
| D-08 | Messages programmés après décès | Livraison à la date / suspension | Livraison à la date, sauf directive contraire |
| D-09 | Destinataire mineur | Remise immédiate / majorité / représentant | Majorité, sauf directive contraire |
| D-10 | Budget légal et crypto | Minimal / renforcé | Renforcé avant le module de legs |

### 11.3 Prochaines étapes proposées, après validation

1. Rédiger les ADR définitifs et remplir `DECISIONS.md`.
2. Produire le dictionnaire de données détaillé et les migrations SQL (phase suivante, avec autorisation).
3. Écrire le plan de tests RLS et les scénarios de sécurité.
4. Lancer une preuve de concept cryptographique isolée : enveloppe, scellement, libération, perte de clé.
5. Consulter un avocat français et un DPO.
6. Consulter un cryptographe indépendant.
7. Chiffrer le scénario économique et le plan de continuité.
8. Découper le développement en lots livrables, avec critères de sortie.

### 11.4 Ce que je ne ferai pas sans validation

- Écrire du code applicatif.
- Créer les migrations de production.
- Choisir seul le modèle de clé.
- Promettre une conformité juridique.
- Modifier les documents officiels.
- Lancer le module de transmission.

---

## 12. CONCLUSION

Le projet est ambitieux mais cohérent. Sa difficulté n'est pas l'application de messagerie : c'est la **confiance sur vingt ans**. Cette confiance repose sur quatre fondations qui ne peuvent pas être improvisées :

1. **La conservation** : un financement et un contrat qui survivent à la résiliation et au temps.
2. **La cryptographie** : un coffre de libération à quorum, audité, avec récupération maîtrisée.
3. **La preuve** : une procédure de décès documentée, humaine, contestable et traçable.
4. **L'économie** : un stockage maîtrisé, un prix soutenable et un fonds de continuité.

Si ces quatre points sont validés, l'architecture proposée peut être développée par étapes sans reconstruction majeure. Si l'un d'eux est laissé implicite, le projet risque de promettre plus qu'il ne peut tenir — ce qui, pour une application de mémoire familiale, serait la faute la plus grave.

**Aucun code applicatif n'a été produit. J'attends la validation de ce document et des décisions D-01 à D-10 avant de passer à la phase suivante.**






