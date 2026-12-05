# La vie qui bouscule

> L'espace privé des souvenirs de famille — pour les transmettre, pas pour les perdre.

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

Phase de pré-lancement : documentation et vitrine en place. L'application couvre les
fondations (authentification, profils), les familles (cercles, invitations, rôles),
la communication (messagerie, médias, messages vocaux, notifications), les
**documents familiaux** en texte riche, les **souvenirs** (albums photo/vidéo,
« Notre histoire » datée, favoris, commentaires, stockage et export ZIP), et la
**transmission** : contacts de confiance, messages différés chiffrés avec pièces
jointes (photo, vidéo, audio, document Quill), libération à date fixe, libération
au décès avec acte officiel et grâce de 14 jours, boîte de réception des
messages reçus, **kit de continuité 2-de-2** avec deux parts PDF remises aux
contacts de confiance, **e-mails de notification** via Mailpit en local, et
**vérification d'activité** à 30/60/90 jours, et **revue humaine de l'acte de
décès** avant l'ouverture de la grâce, et **archive chiffrée** incluse dans le
kit de continuité, avec **test annuel des parts** et **introduction guidée** au
premier accueil. L'abonnement **Premium** est branché sur Stripe Checkout en mode
test (15 jours offerts, puis 10 €/mois avec engagement 12 mois), avec des
**visites guidées** automatiques ou à la demande, désactivables dans le profil.

Les décisions structurantes sont enregistrées dans `Docs/MD/DECISIONS.md.md` — toute
proposition n'est pas une décision tant qu'elle n'y est pas validée.

En développement local, l'accueil propose **« Créer la démo »** et **« Purger »** :
5 familles de test avec invités, messages, photos, vidéos, documents et notifications.
Ces outils ne sont jamais exposés en production (garde-fou localhost dans `supabase/seed.sql`).
