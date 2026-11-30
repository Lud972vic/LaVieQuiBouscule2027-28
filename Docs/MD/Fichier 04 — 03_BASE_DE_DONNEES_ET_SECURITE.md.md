# Base de données et sécurité

## 1. Base de données

PostgreSQL via Supabase.

Tables principales à étudier :

- profiles
- devices
- circles
- circle_members
- invitations
- conversations
- conversation_members
- messages
- media_assets
- albums
- memories
- family_stories
- timeline_events
- legacy_messages
- legacy_recipients
- legacy_policies
- trusted_contacts
- legacy_cases
- legacy_evidence
- legacy_delivery_logs
- notifications
- ai_interactions
- audit_logs

## 2. Sécurité

Mettre en place :

- Row Level Security.
- Contrôle des permissions.
- Authentification sécurisée.
- Chiffrement des données sensibles.
- Gestion des clés.
- Journaux d'audit.
- Protection des sessions.
- Sauvegardes.
- Procédures de restauration.

## 3. Séparation des accès

Les droits doivent être contrôlés individuellement.

Un administrateur familial ne doit pas pouvoir
consulter les messages privés d'un autre membre.

Les contacts de confiance ne disposent pas
d'un accès général au compte.

## 4. Chiffrement

Deux domaines cryptographiques distincts :

A. Messagerie classique.
B. Messages différés.

Les mécanismes de récupération et de transmission
doivent être étudiés par un spécialiste indépendant.

## 5. Protection des données

Prévoir :

- RGPD.
- Gestion des consentements.
- Droit d'accès.
- Droit de suppression.
- Portabilité.
- Gestion des données après décès.
- Analyse d'impact si nécessaire.

## 6. Exigences

Aucune clé secrète dans le code Flutter.

Aucune clé de service Supabase dans l'application.

Aucune confiance accordée uniquement
à l'interface utilisateur.

Les permissions doivent être contrôlées côté serveur.