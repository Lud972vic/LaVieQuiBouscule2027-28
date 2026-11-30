# Roadmap et critères de validation

## Phase 1 : Fondations

- Architecture.
- Design System.
- Authentification.
- Base de données.
- Sécurité.

## Phase 2 : Familles

- Profils.
- Cercles.
- Invitations.
- Permissions.

## Phase 3 : Communication

- Messagerie.
- Photos.
- Audios.
- Vidéos.
- Notifications.

## Phase 4 : Souvenirs

- Albums.
- Notre histoire.
- Stockage.
- Export.

## Phase 5 : Intelligence artificielle

- Assistant.
- Dictée.
- Lecture.
- Transcription.
- Recherche.

## Phase 6 : Patrimoine

- Timeline.
- Organisation des souvenirs.
- Contributions familiales.

## Phase 7 : Transmission

- Messages différés.
- Contacts de confiance.
- Vérification.
- Autorisation.
- Transmission.

## Phase 8 : Lancement

- Audit.
- Tests.
- RGPD.
- Préproduction.
- Déploiement.

## Critères de réception

Chaque module doit posséder :

- Code fonctionnel.
- Tests unitaires.
- Tests d'intégration.
- Documentation.
- Gestion des erreurs.
- Vérification des permissions.
- Scénarios de sécurité.

## Tests critiques

- Perte de connexion.
- Perte d'un appareil.
- Récupération de compte.
- Perte de clé.
- Suppression accidentelle.
- Restauration.
- Décès non confirmé.
- Fausse déclaration.
- Double transmission.
- Mauvais destinataire.
- Accès non autorisé.

Aucune mise en production du module
de transmission sans audit indépendant.

## GESTION DES DÉCISIONS ET DES VERSIONS

Les fichiers CHANGELOG.md et DECISIONS.md
sont obligatoires et constituent les registres
officiels du projet.

### CHANGELOG.md
Enregistrer chaque évolution importante :
- Nouvelle fonctionnalité.
- Correction importante.
- Modification technique.
- Modification de sécurité.
- Modification du design.

### DECISIONS.md
Enregistrer chaque décision structurante :
- Identifiant unique (ARCH-001, ARCH-002...).
- Date.
- Contexte.
- Décision proposée.
- Justification.
- Alternatives étudiées.
- Statut de validation.

### Règle absolue

Une proposition de l'IA n'est pas une décision validée.

Toute modification d'une décision validée nécessite
l'accord explicite du propriétaire du projet.

Avant chaque livraison, vérifier :
- La cohérence du code.
- La cohérence de la documentation.
- Le CHANGELOG.
- Le DECISIONS.
- Les tests associés.