# PHASE 11 — ENVIRONNEMENT DE TEST
# LA VIE QUI BOUSCULE

## 1. Objectif

Créer un environnement de test complet permettant
de simuler l'utilisation réelle de l'application.

Les données doivent être fictives, mais réalistes,
cohérentes et suffisamment riches pour tester
tous les modules.

Aucune donnée personnelle réelle ne doit être
utilisée sans autorisation.

## 2. Familles fictives

Créer plusieurs familles avec des profils variés :

- Famille Martin : grands-parents, parents,
  enfants et petits-enfants.
- Famille Bernard : famille recomposée.
- Famille Moreau : famille géographiquement éloignée.
- Famille Dubois : utilisateurs âgés nécessitant
  une interface simplifiée.
- Famille Petit : famille avec plusieurs cercles
  et différents niveaux de confidentialité.

Utiliser exclusivement des identités fictives.

## 3. Données à générer

Générer des données fictives pour :

- Utilisateurs.
- Profils.
- Cercles familiaux.
- Invitations.
- Conversations.
- Messages.
- Photos de démonstration.
- Audios de démonstration.
- Vidéos de démonstration.
- Albums.
- Souvenirs.
- Timeline.
- Messages différés.
- Destinataires.
- Contacts de confiance.
- Notifications.
- Interactions IA.

## 4. Scénarios de messagerie

Tester :

- Conversation individuelle.
- Conversation familiale.
- Envoi de photos.
- Envoi de vidéos.
- Messages vocaux.
- Réponses.
- Réactions.
- Suppression.
- Modification.
- Perte de connexion.
- Reconnexion.
- Notifications.

## 5. Scénarios de transmission

Tester notamment :

- Message programmé avec date de remise obligatoire.
- Message destiné à une personne.
- Message destiné à plusieurs personnes.
- Message destiné à un cercle.
- Modification des destinataires.
- Annulation d'un message.
- Les quatre relances avant la date de remise.
- Livraison à la date prévue sans réponse aux relances.
- Option « au décès » avec date butoir.
- Signalement d'un décès par un contact de confiance.
- Inactivité de 30 jours.
- Période de grâce de 14 jours.
- Utilisateur qui confirme sa présence.
- Clic sur le bouton « En vie » par un destinataire ou un contact.
- Décès non confirmé.
- Déclaration erronée.
- Décès confirmé avec acte de décès.
- Transmission autorisée.
- Transmission bloquée.
- Tentative de livraison sur le seul silence : doit être refusée.
- Destinataire indisponible.
- Clé de déchiffrement indisponible.
- Tentative de double transmission.
- Conservation d'un message scellé après résiliation
  dans la limite du plancher de 5 ans.
- Libération par les contacts de confiance après
  fermeture simulée de la plateforme (kit de continuité).

L'inactivité et le silence ne doivent jamais déclencher
automatiquement une transmission.

## 6. Scénarios de sécurité

Tester :

- Accès non autorisé à un message privé.
- Accès à un autre cercle familial.
- Tentative de contournement RLS.
- Accès administrateur interdit.
- Perte d'un appareil.
- Révocation d'une session.
- Perte de clé.
- Récupération de compte.
- Suppression accidentelle.
- Restauration d'une sauvegarde.

## 7. Scénarios IA

Tester :

- Rédaction assistée.
- Correction de texte.
- Dictée vocale.
- Transcription audio.
- Lecture vocale.
- Recherche de souvenirs.
- Résumé d'une conversation.
- Création d'une timeline.
- Mauvaise transcription.
- Demande ambiguë.
- Refus d'une action non autorisée.

L'IA ne doit jamais inventer un souvenir
ou modifier les volontés d'un utilisateur.

## 8. Tests d'accessibilité

Tester avec des profils fictifs :

- Personne âgée.
- Personne ayant des difficultés de lecture.
- Personne ayant des difficultés d'écriture.
- Personne malvoyante.
- Utilisateur préférant la commande vocale.

Vérifier les contrastes, tailles de texte,
boutons et parcours simplifiés.

## 9. Environnements

Prévoir trois environnements distincts :

- Développement.
- Préproduction.
- Production.

Les données fictives doivent être utilisées
uniquement en développement et préproduction.

Interdire le chargement automatique de données
de démonstration en production.

## 10. Générateur de données

Développer un outil permettant de :

- Créer des familles fictives.
- Générer des utilisateurs.
- Générer des conversations.
- Générer des souvenirs.
- Générer des timelines.
- Simuler des événements.
- Réinitialiser l'environnement.
- Rejouer les scénarios.

Les données doivent être reproductibles
grâce à des jeux de données identifiés.

## 11. Tests automatisés

Prévoir :

- Tests unitaires Flutter.
- Tests d'intégration.
- Tests Supabase.
- Tests RLS.
- Tests de sécurité.
- Tests de charge.
- Tests de restauration.
- Tests de bout en bout.

## 12. Critères de validation

Aucun module ne doit être considéré terminé
sans tests documentés.

Les résultats doivent être enregistrés.

Chaque anomalie doit avoir :
- Un identifiant.
- Une description.
- Un niveau de gravité.
- Une procédure de reproduction.
- Un statut de correction.

## 13. Règle fondamentale

Les tests de transmission posthume doivent
être réalisés uniquement avec des comptes,
des clés et des données fictifs.

Aucun véritable message personnel ne doit
être transmis pendant les tests.

## 14. Famille fictive de référence — Famille Martin

Créer une famille de démonstration permanente
pour tester l'ensemble de l'application.

Cette famille comprend trois générations :

### Henri — 78 ans
- Grand-père.
- Utilise principalement la voix.
- Bénéficie de l'assistance IA.
- Enregistre des messages pour ses proches.

### Marie — 75 ans
- Grand-mère.
- Partage des albums photos.
- Consulte les souvenirs familiaux.
- Utilise la lecture vocale.

### Sophie — 48 ans
- Fille.
- Organise les albums.
- Participe à la timeline familiale.

### Thomas — 45 ans
- Gendre.
- Membre du cercle familial.
- Participe aux conversations autorisées.

### Emma — 22 ans
- Petite-fille.
- Partage des vidéos.
- Reçoit des messages différés.

### Lucas — 16 ans
- Petit-fils.
- Utilise un profil adapté à son âge.
- Dispose de permissions spécifiques.

### Scénarios de référence

1. Henri enregistre une lettre audio pour Emma.
2. Marie crée un album familial.
3. Sophie organise la timeline.
4. Thomas partage une vidéo.
5. Emma retrouve un souvenir grâce à l'IA.
6. Lucas consulte les contenus autorisés.
7. Henri prépare plusieurs messages différés.
8. Simulation d'une période d'inactivité.
9. Simulation d'un décès non confirmé.
10. Simulation d'une transmission fictive autorisée.

### Règles

- Toutes les identités sont fictives.
- Tous les médias sont des exemples.
- Aucun véritable décès n'est simulé.
- Aucune véritable transmission n'est déclenchée.
- Les scénarios doivent être reproductibles.
- Cette famille constitue le jeu de référence
  pour les tests de non-régression.