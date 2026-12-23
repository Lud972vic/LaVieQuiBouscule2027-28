# La vie qui bouscule

> L'espace privé des souvenirs de famille — pour les transmettre, pas pour les perdre.

<p align="center">
  <a href="https://lud972vic.github.io/LaVieQuiBouscule2027-28/">
    <img src="landing/public/images/noel-2026.webp" alt="Carte de vœux 2026 de La vie qui bouscule : à Noël et au Nouvel An, les souvenirs se gardent et les mots se transmettent." width="900">
  </a>
</p>

Application familiale (Flutter + Supabase) pour rassembler photos, vidéos, audios, histoires
et **messages différés** : des mots scellés remis à la date choisie, ou après un décès
documenté et 14 jours de grâce. Pas de réseau social, pas de publicité, pas de revente de
données.

**Vitrine en ligne :** <https://lud972vic.github.io/LaVieQuiBouscule2027-28/>
*(domaine prévu : laviequibouscule.fr — ouverture de l'application prévue en 2027/28)*

## Structure du dépôt

| Dossier | Contenu |
|---|---|
| `Docs/` | Documentation officielle : vision, cahier des charges, architecture, base de données, transmission, design system, roadmap, décisions (`MD/DECISIONS.md.md`, `MD/CHANGELOG.md.md`) et checklist avant mise en production (`AVANT_MISE_EN_PRODUCTION.md`) |
| `landing/` | Vitrine statique Astro (pas de collecte de données), déployée sur GitHub Pages |
| `supabase/` | Configuration Supabase locale (Auth, PostgreSQL, Storage, Edge Functions, Cron) |

## Modèle économique

- **Gratuit** : consulter et recevoir.
- **Premium 10 €/mois** (engagement 12 mois) : participer, publier, préparer la transmission,
  250 Go de stockage familial, IA incluse avec quotas raisonnables.

## État du projet

Phase de pré-lancement : documentation et vitrine en place.

L'application couvre :
- les **fondations** : authentification, profils, notifications ;
- les **familles** : cercles, invitations, rôles, modération ;
- la **communication** : messagerie, médias, messages vocaux ;
- les **documents familiaux** en texte riche (Quill) ;
- les **souvenirs** : albums photo/vidéo, « Notre histoire » datée, favoris,
  commentaires, recherche et export ZIP avec chat HTML ;
- la **transmission** : contacts de confiance, messages différés chiffrés
  (texte, photo, vidéo, audio, document Quill), libération à date fixe,
  libération au décès avec acte officiel et grâce de 14 jours, boîte de
  réception des messages reçus ;
- le **kit de continuité 2-de-2** : deux parts PDF, archive chiffrée, test
  annuel des parts ;
- les **e-mails de notification** via Mailpit en local ;
- la **vérification d'activité** à 30/60/90 jours et la **revue humaine**
  de l'acte de décès ;
- l'**onboarding** et les **visites guidées dynamiques** (spotlight sur les
  éléments réels), automatiques ou à la demande, désactivables dans le profil ;
- **Premium** : Stripe Checkout en mode test, 15 jours offerts puis
  10 €/mois avec engagement 12 mois. La résiliation est possible pendant
  l'essai ou après les 12 mois ; elle est refusée avant l'échéance.
  Le gratuit reste en lecture seule ; les écritures de contenu sont
  réservées à Premium, avec upsell dans l'application, quota de 250 Go
  appliqué côté base et rappel annuel du kit.
- **Exploitation** : journal d'audit des décisions et consultations d'actes,
  export CSV, séparation admin/propriétaire,
  e-mails Mailpit en local / Resend en production (clé dans Vault),
  surveillance de la délivrabilité Resend et runbooks d'incident.
- **IA locale** : assistant LM Studio (`/v1`), Whisper optionnel, quota
  quotidien, aucune donnée envoyée à un fournisseur cloud.
- **Sécurité** : MFA TOTP obligatoire pour les décisions admin, sauvegarde
  locale scriptée et runbooks d'incident.

Plan de recette complet : `Docs/TEST/DEMO_TEST_PLAN.md`.

Les décisions structurantes sont enregistrées dans `Docs/MD/DECISIONS.md.md` — toute
proposition n'est pas une décision tant qu'elle n'y est pas validée.

En développement local, l'accueil propose **« Créer la démo »** et **« Purger »** :
5 familles de test avec invités, messages, photos, vidéos, documents et notifications.
Ces outils ne sont jamais exposés en production (garde-fou localhost dans `supabase/seed.sql`).
