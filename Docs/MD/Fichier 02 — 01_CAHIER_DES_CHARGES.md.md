# CAHIER DES CHARGES FONCTIONNEL

## Application de mémoire familiale et de transmission des souvenirs

**Version : Cahier des charges fonctionnel complet**

---

# 1. AUTHENTIFICATION

L'application doit proposer un système d'authentification simple, sécurisé et adapté à tous les utilisateurs.

### Fonctionnalités

- Inscription simple.
- Connexion sécurisée.
- Authentification biométrique quotidienne.
- Face ID ou empreinte digitale.
- Code PIN de secours.
- Récupération de compte.
- Gestion des appareils connectés.

La biométrie doit utiliser exclusivement les mécanismes natifs des appareils Apple et Android.

Les données biométriques ne doivent jamais être collectées ni stockées sur Supabase ou sur les serveurs de l'application.

L'application doit uniquement recevoir le résultat de la vérification effectuée par le système natif de l'appareil.

# 2. INTERFACE ADAPTATIVE

L'application doit proposer trois modes d'affichage :

- Classique.
- Confort.
- Facilité.

L'utilisateur choisit librement son interface depuis les paramètres de son compte.

Chaque mode doit adapter la présentation, la taille des éléments, les boutons et la navigation afin de répondre aux différents besoins des utilisateurs.

Le mode Facilité doit notamment être pensé pour les personnes âgées ou ayant des difficultés avec les interfaces numériques.

# 3. CERCLES FAMILIAUX

L'application doit permettre de créer et de gérer plusieurs espaces familiaux.

### Fonctionnalités

- Création de cercles familiaux.
- Invitations de membres.
- Gestion des membres.
- Gestion des administrateurs.
- Attribution des permissions.
- Plusieurs cercles par utilisateur.
- Gestion des accès aux contenus.
- Possibilité de quitter un cercle.
- Gestion des invitations et des demandes d'adhésion.

Chaque cercle doit disposer de ses propres membres, contenus et règles de partage.

Les droits d'administration doivent être indépendants du statut d'abonnement.

# 4. MESSAGERIE

L'application doit intégrer une messagerie permettant aux membres autorisés de communiquer entre eux.

### Fonctionnalités

- Messages texte.
- Envoi de photos.
- Envoi de vidéos.
- Messages audio.
- Réponses aux messages.
- Réactions.
- Notifications.
- Recherche dans les conversations.
- Historique des échanges.

Les utilisateurs Premium peuvent envoyer et publier des messages.

Les utilisateurs gratuits peuvent uniquement consulter les conversations auxquelles ils ont accès.

# 5. ALBUMS ET SOUVENIRS

Créer un espace permettant de conserver et de partager les souvenirs familiaux.

### Fonctionnalités

- Albums privés ou partagés.
- Classement chronologique.
- Ajout de photographies.
- Ajout de vidéos.
- Ajout de fichiers audio.
- Commentaires.
- Favoris.
- Recherche.
- Gestion des droits d'accès.
- Identification du contributeur de chaque média.

Les utilisateurs Premium peuvent créer et alimenter les albums.

Les utilisateurs gratuits peuvent uniquement consulter les contenus auxquels ils sont autorisés à accéder.

# 6. NOTRE HISTOIRE

Créer un espace de mémoire familiale permettant de conserver et de transmettre l'histoire d'une famille.

Cet espace doit permettre de rassembler :

- Les récits familiaux.
- Les anecdotes.
- Les photographies.
- Les documents.
- Les événements importants.
- Les témoignages.
- Les souvenirs de différentes générations.

L'objectif est de construire progressivement une mémoire familiale consultable et transmissible.

Les utilisateurs Premium peuvent enrichir cet espace.

Les utilisateurs gratuits peuvent consulter les contenus autorisés.

# 7. MES MOTS POUR DEMAIN

Créer une fonctionnalité permettant à un utilisateur de préparer des messages destinés à ses proches et de programmer leur transmission.

### Formats disponibles

- Texte.
- Audio.
- Vidéo.
- Photos.
- Lettres personnelles.

### Destinataires possibles

- Une personne.
- Plusieurs personnes.
- Un cercle familial.
- Plusieurs cercles familiaux.

### Modes de déclenchement

- Date de remise : obligatoire pour tout message.
- Décès confirmé : en option par message, avec date butoir.
- Quatre relances avant la date de remise ;
  sans réponse, livraison à la date prévue.

La procédure d'inactivité ouvre une vérification
de présence et ne déclenche jamais de transmission.

Un bouton « En vie » permet aux proches de suspendre
une remise lorsqu'ils savent que l'auteur est vivant.

La transmission en cas de décès doit faire l'objet d'une procédure sécurisée et documentée permettant d'éviter les déclenchements accidentels.

### 7.1. Procédure de transmission après décès

Prévoir :

- La possibilité pour l'utilisateur de désigner un ou plusieurs contacts de confiance.
- L'identification des personnes habilitées à signaler un décès.
- La collecte d'un acte de décès ou d'un document officiel équivalent.
- La vérification des informations par la plateforme.
- Une période de grâce de 14 jours avant toute libération.
- Le bouton « En vie » permettant de suspendre une remise.
- La traçabilité de chaque étape.
- Une procédure de contestation en cas de signalement erroné.

Aucun message ne doit être transmis sur la seule base d'une déclaration non vérifiée d'un membre de la famille, ni sur la seule absence de signe de vie.

La transmission doit uniquement être déclenchée lorsque les conditions prévues par l'utilisateur sont remplies et que le décès a été suffisamment vérifié.

Les modalités doivent être définies avec un professionnel du droit afin de garantir le respect de la volonté de l'utilisateur et des droits des destinataires.

La création et la modification des messages différés sont réservées aux utilisateurs Premium.

# 8. TIMELINE PERSONNELLE

Créer une fonctionnalité permettant de construire automatiquement une chronologie de la vie d'un utilisateur.

La timeline doit pouvoir être alimentée et organisée avec l'assistance de l'intelligence artificielle.

Elle pourra notamment intégrer :

- Les événements importants.
- Les dates marquantes.
- Les photographies.
- Les souvenirs.
- Les récits personnels.
- Les moments familiaux.

L'intelligence artificielle doit aider à organiser les informations, sans inventer des événements ou des faits personnels.

L'utilisateur doit pouvoir vérifier, corriger et valider les informations proposées.

Les utilisateurs gratuits peuvent consulter les timelines auxquelles ils ont accès.

Les utilisateurs Premium peuvent les enrichir.

# 9. NOTIFICATIONS

Prévoir un système de notifications pour informer les utilisateurs des événements importants.

### Types de notifications

- Nouveaux messages.
- Invitations.
- Nouveaux contenus partagés.
- Rappels.
- Vérifications de présence.
- Informations relatives aux transmissions.
- Informations relatives aux abonnements.
- Rappels de récupération des médias.
- Informations relatives à la suppression des contenus.

Les utilisateurs doivent pouvoir gérer leurs préférences de notification.

# 10. ADMINISTRATION

Prévoir une interface d'administration sécurisée pour la gestion technique et opérationnelle de la plateforme.

### Fonctionnalités

- Gestion des utilisateurs.
- Gestion des abonnements.
- Gestion des paiements.
- Gestion des cercles.
- Gestion des signalements.
- Suivi du stockage.
- Suivi des performances.
- Suivi des erreurs.
- Gestion des paramètres techniques.
- Gestion des contenus de la landing page.
- Suivi des demandes de suppression et d'exportation.

Les administrateurs ne doivent pas disposer d'un accès libre aux contenus privés des utilisateurs.

Les opérations exceptionnelles nécessitant un accès technique doivent être strictement encadrées, autorisées et tracées.

---

# 11. ABONNEMENTS, PAIEMENTS, DROITS ET RÉSILIATION

L'application doit intégrer un système d'abonnement payant permettant de financer le stockage, la conservation, la maintenance et le fonctionnement de la plateforme.

Le système doit distinguer deux catégories d'utilisateurs :

- Les utilisateurs gratuits.
- Les utilisateurs Premium.

## 11.1. Offre d'abonnement

Une offre Premium unique est proposée :

- Tarif : 10 € par mois.
- Engagement minimum : 12 mois.
- Montant minimum de l'engagement : 120 €.
- Paiement mensuel.
- Renouvellement selon les conditions contractuelles communiquées à l'utilisateur.

L'utilisateur doit être clairement informé :

- Du prix mensuel.
- Du montant total de son engagement.
- De la durée minimale.
- Des conditions de renouvellement.
- Des modalités de résiliation.

Le système doit permettre de faire évoluer les tarifs et les conditions commerciales depuis l'administration.

## 11.2. Droits des utilisateurs gratuits

Les utilisateurs gratuits disposent d'un accès exclusivement destiné à la consultation.

Ils peuvent :

- Consulter les photographies.
- Regarder les vidéos.
- Écouter les fichiers audio.
- Lire les messages.
- Consulter les albums.
- Découvrir les souvenirs familiaux.
- Consulter Notre histoire.
- Consulter les timelines accessibles.
- Consulter les messages qui leur sont destinés.
- Recevoir les notifications.
- Consulter les contenus partagés avec eux.

Ils ne peuvent pas :

- Ajouter des photographies.
- Ajouter des vidéos.
- Ajouter des fichiers audio.
- Envoyer des messages.
- Créer des albums.
- Ajouter des souvenirs ou des récits.
- Publier dans Notre histoire.
- Commenter.
- Réagir aux publications.
- Modifier les contenus des autres membres.
- Supprimer les contenus des autres membres.
- Télécharger ou exporter les médias sans autorisation spécifique.

Le compte gratuit doit donc fonctionner en lecture seule.

## 11.3. Droits des utilisateurs Premium

Les utilisateurs Premium disposent de toutes les possibilités du compte gratuit, auxquelles s'ajoutent les fonctionnalités participatives.

Tant que leur abonnement est actif, ils peuvent :

- Ajouter des photographies.
- Ajouter des vidéos.
- Ajouter des fichiers audio.
- Envoyer des messages.
- Créer et alimenter des albums.
- Ajouter des souvenirs et des récits.
- Enrichir Notre histoire.
- Commenter et réagir aux publications.
- Créer des messages pour demain.
- Enrichir leur timeline personnelle.
- Modifier et gérer leurs propres publications.
- Participer activement aux cercles familiaux.

L'abonnement est individuel.

Un utilisateur Premium peut participer à plusieurs cercles familiaux sans devoir souscrire plusieurs abonnements.

Un utilisateur Premium ne devient pas automatiquement administrateur d'un cercle.

## 11.4. Gestion des permissions

Les permissions doivent être contrôlées à deux niveaux indépendants :

1. Le statut de l'abonnement.
2. Les permissions attribuées dans chaque cercle.

Le statut Premium autorise la participation active.

Les permissions du cercle déterminent les actions autorisées sur les contenus et les membres.

Un utilisateur Premium ne peut donc pas modifier ou supprimer librement les contenus déposés par les autres membres.

Les administrateurs de cercle conservent leurs responsabilités de gestion, dans les limites de leurs autorisations et des droits des contributeurs.

## 11.5. Résiliation à l'initiative de l'utilisateur

L'utilisateur doit pouvoir demander la résiliation de son abonnement depuis les paramètres de son compte.

La résiliation doit être simple, accessible et accompagnée d'une confirmation.

La demande de résiliation doit être enregistrée et une confirmation doit être envoyée à l'utilisateur.

La date effective de fin de l'abonnement doit être clairement communiquée.

Lorsqu'une résiliation devient effective :

1. La possibilité de publier de nouveaux médias est désactivée.
2. Le compte passe en mode consultation.
3. L'utilisateur conserve l'accès aux contenus auxquels il est autorisé à accéder.
4. Une période de récupération d'une durée de 12 mois commence.
5. L'utilisateur peut récupérer les médias et souvenirs dont il est le contributeur.
6. Un système d'exportation permet de télécharger les contenus dans une ou plusieurs archives ZIP.
7. Les contenus concernés restent conservés jusqu'à trois ans après la date effective de fin de l'abonnement.

La procédure doit également prendre en compte les obligations légales applicables à la résiliation et aux abonnements avec engagement.

## 11.6. Exportation et récupération des médias

L'application doit proposer un outil d'exportation permettant de récupérer les contenus concernés.

### Données à récupérer

- Photographies.
- Vidéos.
- Fichiers audio.
- Albums.
- Souvenirs et récits.
- Documents personnels.
- Métadonnées associées aux contenus, lorsque cela est possible.

L'exportation doit être regroupée dans une ou plusieurs archives ZIP selon le volume de données.

Le système doit :

- Générer les archives automatiquement.
- Sécuriser les téléchargements.
- Vérifier l'identité de l'utilisateur.
- Informer l'utilisateur lorsque les archives sont disponibles.
- Permettre plusieurs téléchargements pendant la période de récupération.
- Gérer les fichiers volumineux en plusieurs archives si nécessaire.

L'exportation doit conserver une organisation compréhensible des fichiers, notamment par albums, dates et catégories.

## 11.7. Conservation et suppression définitive

La date de fin effective de l'abonnement constitue le point de départ du délai de conservation.

### Première période : récupération pendant 12 mois

- Les contenus concernés sont conservés.
- L'utilisateur peut récupérer ses médias.
- Les nouveaux dépôts sont désactivés.
- Des rappels sont envoyés pour éviter la perte des données.

### Deuxième période : conservation jusqu'à trois ans

- Les médias non récupérés restent conservés.
- L'utilisateur ne dispose plus de la possibilité de publier de nouveaux contenus.
- La conservation est limitée aux contenus concernés par la résiliation.
- Une information préalable à la suppression définitive est envoyée.

### À l'expiration des trois années

- Suppression définitive des médias concernés.
- Suppression des fichiers associés.
- Suppression des références correspondantes dans la base de données.
- Purge des fichiers temporaires.
- Purge des copies techniques et sauvegardes selon leur cycle de rétention documenté.

Les données qui doivent légalement être conservées font l'objet d'un traitement distinct et ne doivent pas être conservées pour une durée indéterminée.

Les demandes légitimes d'effacement de données personnelles doivent être traitées conformément à la réglementation applicable.

## 11.8. Notifications de récupération

Prévoir des notifications automatiques :

- À la confirmation de la résiliation.
- Au début de la période de récupération.
- Après 6 mois.
- Après 10 mois.
- 30 jours avant la fin de la première année.
- Avant la suppression définitive à trois ans.

Chaque notification doit rappeler :

- Les contenus concernés.
- Les possibilités de récupération.
- La date limite de récupération.
- La date prévue de suppression définitive.

## 11.9. Propriété des médias et droits de contribution

Le fonctionnement de l'application repose sur un principe de contribution individuelle.

Chaque média doit être associé à la personne qui l'a déposé.

### Contribution et gestion des contenus

- Chaque utilisateur Premium est identifié comme le contributeur du média qu'il dépose.
- Le contributeur conserve le contrôle de ses publications dans les limites des permissions et des règles de partage.
- Les utilisateurs gratuits disposent uniquement d'un droit de consultation des contenus auxquels ils sont autorisés à accéder.
- La consultation d'un média ne donne aucun droit de modification ou de suppression.
- Un utilisateur gratuit ne peut pas supprimer ou modifier les contenus d'un autre membre.

### Identification des médias

Chaque média doit comporter des informations permettant d'identifier :

- Son contributeur d'origine.
- Sa date de publication.
- Son album ou son cercle de rattachement.
- Ses autorisations de partage.
- Son statut de conservation.

### En cas de résiliation

- Les médias déposés par l'utilisateur sont associés à sa procédure de récupération.
- Il dispose de 12 mois pour les exporter.
- Ils restent conservés jusqu'à trois ans après la fin effective de son abonnement.
- Au terme de cette période, les contenus concernés sont supprimés selon la politique de conservation définie.

La résiliation d'un utilisateur ne doit pas entraîner automatiquement la suppression des contenus déposés par d'autres membres.

Les droits des personnes représentées dans les photographies et vidéos, ainsi que les droits des auteurs et des tiers, doivent être respectés indépendamment du statut Premium ou gratuit.

## 11.10. Maîtrise du stockage

L'application doit intégrer un système de contrôle des volumes de stockage.

### 11.10.1. Capacité de stockage incluse

Chaque utilisateur Premium bénéficie d'un espace de stockage personnel de 250 Go inclus dans son abonnement de 10 € par mois.

Cette capacité comprend :

- Les photographies.
- Les vidéos.
- Les fichiers audio.
- Les documents.
- Les autres médias déposés sur la plateforme.

Le quota de 250 Go est attribué par compte Premium, indépendamment du nombre de cercles familiaux auxquels participe l'utilisateur.

Les médias déposés par un utilisateur sont comptabilisés dans son propre espace de stockage, même lorsqu'ils sont partagés avec plusieurs cercles.

La consultation d'un média par un utilisateur gratuit ou par un autre membre ne consomme pas son propre quota de stockage.

### 11.10.2. Gestion des quotas

L'application doit afficher :

- Le volume total disponible.
- Le volume utilisé.
- Le volume restant.
- Un indicateur visuel de consommation.

Prévoir des notifications lorsque l'utilisateur atteint :

- 80 % de son quota.
- 90 % de son quota.
- 100 % de son quota.

Lorsque le quota est atteint, l'utilisateur ne peut plus ajouter de nouveaux médias.

Les autres fonctionnalités de consultation restent accessibles.

Prévoir la possibilité de proposer ultérieurement des extensions de stockage payantes.

### 11.10.3. Conservation après résiliation

Les médias concernés par une résiliation restent soumis aux délais de récupération et de conservation définis au point 11.7.

Le coût de cette conservation doit être pris en compte dans le modèle économique de la plateforme.

Prévoir, lorsque cela est techniquement possible, un stockage d'archivage moins coûteux pour les contenus qui ne sont plus activement utilisés, sans empêcher leur récupération pendant les délais prévus.

## 11.11. Sécurité du système de paiement

Prévoir :

- Paiement sécurisé par carte bancaire.
- Gestion des renouvellements.
- Gestion des paiements refusés.
- Gestion des moyens de paiement.
- Historique des transactions.
- Factures ou justificatifs.
- Notifications d'échéance.
- Gestion des demandes de résiliation.

Les informations bancaires sensibles ne doivent pas être stockées directement dans la base de données de l'application.

Le système doit s'appuyer sur un prestataire de paiement sécurisé.

Les droits Premium doivent être vérifiés côté serveur avant chaque opération nécessitant un abonnement actif.

La désactivation d'un bouton dans l'interface ne constitue pas une protection suffisante.

## 11.12. Conditions contractuelles de l'abonnement

Les modalités de souscription doivent être clairement présentées avant tout paiement.

Prévoir :

- L'engagement minimum de 12 mois.
- Le montant total de l'engagement : 120 €.
- Le prélèvement mensuel de 10 €.
- Les modalités de renouvellement.
- Les conditions de résiliation.
- Les conséquences d'un paiement refusé.
- Les conditions applicables en cas de résiliation anticipée.
- Les éventuels droits de rétractation.

Les conditions générales de vente et les modalités de renouvellement doivent être validées par un professionnel du droit, conformément à la réglementation française et européenne applicable.

Aucune ambiguïté ne doit exister entre la durée d'engagement, la périodicité du paiement et la date effective de résiliation.

---

# 12. LANDING PAGE – PRÉSENTATION DU PROJET ET FINANCEMENT

L'application doit disposer d'une landing page publique, accessible sans inscription ni connexion.

Cette page est essentielle pour expliquer le projet, présenter ses valeurs et faire comprendre pourquoi son fonctionnement nécessite un financement régulier.

## 12.1. Objectif de la landing page

Créer une page de présentation permettant à toute personne de comprendre :

- Le concept de l'application.
- La raison d'être du projet.
- Les valeurs humaines et familiales.
- Les fonctionnalités proposées.
- L'intérêt de conserver et transmettre les souvenirs.
- La différence entre les comptes gratuits et Premium.
- Le fonctionnement de l'abonnement.
- La nécessité du financement pour assurer la pérennité du service.

La page doit donner envie de découvrir le projet, de s'inscrire et de participer à cette aventure humaine.

## 12.2. Présentation et philosophie du projet

Mettre en avant la dimension humaine du projet.

L'application n'a pas uniquement vocation à être un réseau social ou un espace de stockage de photographies.

Elle a pour objectif de permettre aux familles de :

- Conserver leurs souvenirs.
- Partager leur histoire.
- Transmettre leurs récits et leurs expériences.
- Garder une trace des générations.
- Préserver les messages et les témoignages destinés à leurs proches.
- Maintenir un lien familial à travers le temps.

Le projet doit être présenté comme une initiative personnelle et humaine, construite dans l'intérêt des familles et des générations futures.

## 12.3. Présentation des fonctionnalités

Présenter les principales fonctionnalités avec des illustrations et des explications simples :

- Les cercles familiaux.
- La messagerie.
- Les albums et souvenirs.
- Notre histoire.
- Mes mots pour demain.
- La timeline personnelle.
- Les notifications et la sécurité.

Prévoir des captures d'écran ou des illustrations de l'application.

## 12.4. Transparence sur le financement

Créer une section dédiée expliquant clairement pourquoi l'application nécessite un financement.

Expliquer que le projet est porté par une initiative personnelle, mais que son fonctionnement entraîne des dépenses réelles et permanentes.

L'abonnement ne constitue pas simplement le paiement d'un accès à une application.

Il contribue directement au maintien d'un service durable, sécurisé et disponible pour les familles.

Présenter notamment les dépenses suivantes :

- Location et renouvellement du nom de domaine.
- Hébergement et location des serveurs.
- Stockage des photographies, vidéos et fichiers audio.
- Sauvegardes régulières et sécurisées.
- Réseau et bande passante nécessaires aux échanges de médias.
- Électricité et infrastructures nécessaires au fonctionnement des serveurs.
- Maintenance technique.
- Corrections des anomalies et mises à jour.
- Amélioration et développement de nouvelles fonctionnalités.
- Sécurité informatique et protection des données.
- Frais liés aux services techniques et aux prestataires externes.

Expliquer que ces dépenses sont indispensables pour garantir la continuité du service et éviter la disparition des souvenirs conservés sur la plateforme.

## 12.5. Présentation des abonnements

Afficher clairement les deux types de comptes.

### Compte gratuit – 0 €

Accès en consultation :

- Voir les photographies.
- Regarder les vidéos.
- Écouter les fichiers audio.
- Lire les messages.
- Consulter les albums et les souvenirs.
- Découvrir Notre histoire.
- Consulter les timelines accessibles.

Aucune possibilité de publier, d'ajouter des médias, de commenter ou de réagir.

### Compte Premium – 10 € par mois

Engagement minimum de 12 mois, soit 120 € sur la période minimale.

Stockage personnel inclus : 250 Go.

Accès complet aux fonctionnalités participatives :

- Ajouter des photographies et vidéos.
- Publier des messages.
- Créer des albums.
- Ajouter des souvenirs.
- Participer à Notre histoire.
- Commenter et réagir.
- Créer des messages pour demain.
- Enrichir les contenus familiaux.

Préciser que chaque abonnement contribue au financement collectif de l'infrastructure et à la conservation des souvenirs.

## 12.6. Message de transparence et de confiance

La page doit comporter un message expliquant que le projet n'a pas pour objectif de générer des profits à tout prix.

Son ambition première est de proposer un espace familial durable, accessible et fiable.

Cependant, sa pérennité dépend d'un financement régulier permettant de couvrir les coûts techniques et humains nécessaires à son fonctionnement.

Il est important que chaque utilisateur comprenne que derrière chaque photographie conservée, chaque vidéo partagée et chaque souvenir transmis, il existe une infrastructure qui a un coût.

## 12.7. Inscription et accès

La landing page doit comporter :

- Un bouton de création de compte.
- Un bouton de connexion.
- Une présentation des abonnements.
- Une FAQ.
- Les conditions générales d'utilisation.
- Les conditions générales de vente.
- La politique de confidentialité.
- Les informations relatives à la protection des données personnelles.
- Un formulaire de contact.

## 12.8. Administration de la landing page

Prévoir la possibilité de modifier les textes, les illustrations, les tarifs et les informations de présentation depuis une interface d'administration, sans intervention technique sur le code de l'application.

## 12.9. Texte de présentation à intégrer sur la landing page

### Parce que les souvenirs n'ont pas de prix, mais leur conservation a un coût.

Nous avons tous des photographies, des vidéos, des messages et des histoires que nous aimerions conserver pour toujours.

Des instants de bonheur, des souvenirs de famille, des voix, des anecdotes, des événements et des moments de vie que nous ne voulons pas voir disparaître.

Ce projet est né d'une idée simple : créer un espace où chaque famille peut construire, conserver et transmettre sa propre histoire.

Un endroit où les générations peuvent se retrouver, découvrir leur passé, partager leur présent et laisser une trace pour demain.

**Ce projet est avant tout une aventure humaine.**

Il n'a pas été imaginé pour devenir un réseau social de plus, mais pour répondre à quelque chose de beaucoup plus profond : le besoin de garder une mémoire familiale.

### Pourquoi un abonnement de 10 € par mois ?

Parce qu'un tel service ne peut pas fonctionner durablement sans financement.

Derrière chaque photo, chaque vidéo, chaque message et chaque souvenir conservé, il y a des serveurs, du stockage, des sauvegardes, du réseau, de l'électricité, de la maintenance, des mises à jour et de la sécurité informatique.

Ces infrastructures ont un coût réel et permanent.

Les 10 € mensuels permettent de participer à ces dépenses et de contribuer au maintien et à l'évolution de la plateforme.

Notre ambition est simple : construire un service qui puisse durer dans le temps, protéger les souvenirs des familles et continuer à évoluer.

**Nous ne voulons pas simplement créer une application. Nous voulons construire un lieu où les histoires de famille pourront continuer à vivre et à être transmises.**

### Votre abonnement ne finance pas seulement une application. Il contribue à préserver une mémoire familiale.

### Comment sont protégés vos souvenirs ?

Chaque membre Premium est identifié comme le contributeur des médias qu'il ajoute à la plateforme.

Les autres membres autorisés peuvent consulter les souvenirs partagés, même s'ils disposent d'un compte gratuit.

En cas d'arrêt de l'abonnement, le contributeur dispose d'un délai d'un an pour récupérer ses médias. Les contenus concernés sont ensuite conservés jusqu'à trois ans après la fin effective de l'abonnement, avant leur suppression définitive, sous réserve des obligations légales applicables.

Cette organisation permet de préserver les souvenirs tout en assurant une gestion responsable des ressources nécessaires à leur conservation.

---

# 13. EXIGENCES TECHNIQUES TRANSVERSALES

L'ensemble des fonctionnalités doit être développé avec une attention particulière à la sécurité, à la confidentialité, à la fiabilité et à la pérennité du service.

## 13.1. Protection des données

- Respect de la réglementation RGPD.
- Gestion des consentements.
- Gestion des droits d'accès.
- Possibilité d'exercer les droits relatifs aux données personnelles.
- Protection des données sensibles.
- Sécurisation des communications.
- Gestion des demandes d'exportation et d'effacement.

## 13.2. Sécurité de la plateforme

- Authentification sécurisée.
- Contrôle des permissions côté serveur.
- Protection contre les accès non autorisés.
- Gestion sécurisée des sessions.
- Journalisation des opérations sensibles.
- Protection des fichiers et des médias.
- Gestion des sauvegardes.

## 13.3. Sauvegardes et continuité du service

Prévoir :

- Des sauvegardes régulières de la base de données.
- Des sauvegardes des médias.
- Une séparation des sauvegardes et des données de production.
- Des procédures de restauration.
- Des tests périodiques de restauration.
- Une politique de conservation des sauvegardes.
- Une surveillance du fonctionnement des serveurs.

Les sauvegardes ne doivent pas être considérées comme un moyen de conserver indéfiniment des données supprimées.

Les procédures de purge doivent également être appliquées aux sauvegardes selon un calendrier documenté.

## 13.4. Architecture évolutive

L'architecture doit permettre :

- L'augmentation du nombre d'utilisateurs.
- L'augmentation du volume de médias.
- L'ajout de fonctionnalités.
- L'évolution des tarifs.
- L'ajout de nouvelles offres.
- L'amélioration des performances.
- Le remplacement ou l'évolution des prestataires techniques.

Le système doit être conçu pour accompagner le développement du projet sans nécessiter une reconstruction complète de l'application.

## 13.5. Protection des souvenirs familiaux et gestion des droits

La plateforme doit intégrer une politique spécifique de gestion des souvenirs impliquant plusieurs personnes.

Elle doit notamment prendre en compte :

- Le droit à l'image.
- Les droits d'auteur.
- Les données personnelles.
- Les demandes d'effacement.
- Les demandes de retrait de contenus.
- Les droits des contributeurs.
- Les droits des personnes représentées.
- Les intérêts des autres membres des cercles familiaux.

L'objectif est de protéger la mémoire familiale sans porter atteinte aux droits individuels des personnes concernées.

Les procédures doivent être conformes au RGPD et à la législation applicable.

Prévoir une procédure permettant de traiter les demandes de retrait, de restriction d'accès ou de suppression.

---

# 14. OBJECTIF GÉNÉRAL DU PROJET

L'objectif de cette application est de créer un espace numérique familial permettant de conserver, partager, organiser et transmettre les souvenirs à travers les générations.

Elle doit réunir dans un même environnement sécurisé :

- La communication familiale.
- Les photographies et les vidéos.
- Les souvenirs.
- Les récits de vie.
- L'histoire familiale.
- Les messages destinés aux générations futures.

Le projet repose sur une dimension humaine et patrimoniale forte.

Sa vocation est de permettre aux familles de construire progressivement leur mémoire collective, dans un espace privé, sécurisé et durable.

Le modèle économique par abonnement doit permettre de financer les infrastructures, le stockage, les sauvegardes, la maintenance et les évolutions nécessaires au maintien du service.

**L'ambition n'est pas simplement de créer une application supplémentaire, mais de construire un véritable patrimoine numérique familial, capable de traverser les générations.**

---

# FIN DU CAHIER DES CHARGES