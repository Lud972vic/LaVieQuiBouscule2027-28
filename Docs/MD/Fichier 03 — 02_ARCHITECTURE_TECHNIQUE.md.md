# Architecture technique

## 1. Stack imposée

Frontend :
- Flutter
- Dart

Backend :
- Supabase
- PostgreSQL
- Supabase Auth
- Supabase Storage
- Supabase Realtime
- Supabase Edge Functions
- Supabase Cron

Gestion d'état :
- Riverpod

Navigation :
- GoRouter

## 2. Architecture générale

Flutter communique avec Supabase par des interfaces
sécurisées et des services métier.

Les opérations sensibles doivent être vérifiées
côté serveur.

## 3. Modules Flutter

- authentication
- profile
- circles
- messaging
- media
- memories
- family_history
- life_timeline
- legacy_messages
- trusted_contacts
- ai_assistant
- voice_services
- notifications
- settings

## 4. Principes

- Architecture modulaire.
- Séparation des responsabilités.
- Services réutilisables.
- Gestion centralisée des erreurs.
- Tests unitaires.
- Tests d'intégration.
- Documentation technique.

## 5. Environnements

Trois environnements obligatoires :

- Développement.
- Préproduction.
- Production.

Aucune donnée réelle de production ne doit
être utilisée librement en développement.

## 6. Services externes

L'IA, la transcription, la synthèse vocale,
les notifications et l'archivage pourront utiliser
des fournisseurs spécialisés.

L'architecture doit permettre de remplacer
un fournisseur sans reconstruire l'application.

## 7. Travail demandé à l'IA

Avant le développement, produire :

- Diagrammes d'architecture.
- Flux de données.
- Description des services.
- Responsabilités de chaque composant.
- Analyse des risques.
- Estimation des coûts.
- Stratégie de migration.