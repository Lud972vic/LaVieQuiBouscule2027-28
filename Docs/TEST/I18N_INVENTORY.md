# Inventaire i18n — chaînes françaises restantes

Généré par `scripts/i18n-inventory.py`.

- Occurrences détectées : **1123**
- Fichiers concernés : **62**
- Périmètre : chaînes littérales dans `app/lib`, hors fichiers générés `l10n/`.
- Les contenus en base (FAQ, notifications, e-mails) sont listés séparément plus bas.

## Lecture du rapport

- `features/tours/guided_tour.dart` contient le catalogue français **et** sa traduction anglaise par mapping : ses 159 occurrences ne sont pas toutes à traduire.
- Les fichiers `*_repository.dart` contiennent des libellés de repli ou des types de données ; ils sont à traiter au cas par cas.
- Les chemins, commandes, noms de tables et clés techniques sont filtrés.
- Le reste est classé par page dans le détail ci-dessous.

## Par fichier

| Fichier | Occurrences |
|---|---:|
| `features/tours/guided_tour.dart` | 159 |
| `features/messaging/chat_screen.dart` | 87 |
| `features/family/circle_detail_screen.dart` | 81 |
| `features/memories/story_screen.dart` | 46 |
| `features/transmission/legacy_messages_screen.dart` | 46 |
| `features/transmission/trusted_contacts_card.dart` | 46 |
| `features/memories/albums_screen.dart` | 43 |
| `features/premium/premium_screen.dart` | 39 |
| `features/family/circles_screen.dart` | 36 |
| `features/transmission/legacy_death_review_screen.dart` | 34 |
| `features/transmission/continuity_kit_pdf.dart` | 28 |
| `features/transmission/continuity_kit_card.dart` | 26 |
| `features/admin/admin_users_screen.dart` | 22 |
| `features/transmission/legacy_composer_screen.dart` | 22 |
| `features/admin/admin_backup_screen.dart` | 17 |
| `features/transmission/legacy_media_menu.dart` | 17 |
| `features/demo/demo_service.dart` | 16 |
| `features/documents/document_composer_dialog.dart` | 16 |
| `features/home/home_screen.dart` | 16 |
| `features/transmission/legacy_email_monitor_screen.dart` | 16 |
| `features/transmission/legacy_audit_screen.dart` | 15 |
| `features/admin/admin_security_screen.dart` | 14 |
| `features/memories/circle_export_service.dart` | 14 |
| `features/notifications/notifications_screen.dart` | 14 |
| `features/admin/admin_subscriptions_screen.dart` | 13 |
| `features/documents/document_editor_screen.dart` | 13 |
| `features/documents/documents_screen.dart` | 13 |
| `features/onboarding/onboarding_intro.dart` | 13 |
| `features/transmission/legacy_inbox_screen.dart` | 13 |
| `features/admin/admin_moderation_screen.dart` | 12 |
| `features/family/invitations_screen.dart` | 12 |
| `features/profile/profile_screen.dart` | 12 |
| `features/auth/auth_shell.dart` | 11 |
| `features/memories/album_detail_screen.dart` | 10 |
| `features/messaging/conversations_screen.dart` | 10 |
| `features/search/global_search_screen.dart` | 10 |
| `features/ai/faq_screen.dart` | 9 |
| `features/admin/admin_alerts_screen.dart` | 8 |
| `features/documents/document_preview_dialog.dart` | 8 |
| `features/ai/ai_assistant_screen.dart` | 7 |
| `features/messaging/messaging_repository.dart` | 7 |
| `features/demo/demo_tools_card.dart` | 6 |
| `features/search/global_search_repository.dart` | 6 |
| `features/tours/tours_card.dart` | 6 |
| `ui/brand.dart` | 6 |
| `features/admin/admin_hub_screen.dart` | 5 |
| `features/ai/tts_button.dart` | 5 |
| `features/premium/premium_gate.dart` | 5 |
| `ui/app_shell.dart` | 5 |
| `features/family/family_repository.dart` | 4 |
| `features/transmission/continuity_kit_repository.dart` | 4 |
| `features/auth/signup_screen.dart` | 3 |
| `features/transmission/legacy_messages_repository.dart` | 3 |
| `features/admin/admin_ui.dart` | 2 |
| `features/documents/quill_pdf.dart` | 2 |
| `features/memories/memories_repository.dart` | 2 |
| `features/premium/premium_read_only_banner.dart` | 2 |
| `features/transmission/continuity_kit_archive.dart` | 2 |
| `features/documents/quill_markdown.dart` | 1 |
| `features/transmission/legacy_admin_repository.dart` | 1 |
| `features/transmission/trusted_contacts_repository.dart` | 1 |
| `router/app_router.dart` | 1 |

## Détail par fichier

### `features/tours/guided_tour.dart`
- ligne 70 : `Votre point de départ`
- ligne 72 : `Home brings together your circles, pending invitations and unread notifications.`
- ligne 74 : `Tout est à portée`
- ligne 78 : `Les outils de test`
- ligne 82 : `Un cercle par famille`
- ligne 86 : `Invitez vos proches`
- ligne 90 : `Tout le cercle au même endroit`
- ligne 94 : `La conversation du cercle`
- ligne 98 : `Réagir et répondre`
- ligne 102 : `Écrire un document`
- ligne 106 : `Les albums du cercle`
- ligne 110 : `Favoris et commentaires`
- ligne 112 : `Like an album and leave a comment: loved ones see the count and the discussion.`
- ligne 118 : `Une timeline familiale`
- ligne 122 : `Filtrer et chercher`
- ligne 126 : `Faire vivre un souvenir`
- ligne 130 : `Les écrits de la famille`
- ligne 134 : `Une référence, pas une copie`
- ligne 142 : `Les mots qui vous attendent`
- ligne 146 : `Lire et télécharger`
- ligne 150 : `Un message, pas une notification`
- ligne 158 : `Chiffré et complet`
- ligne 162 : `Le kit de continuité`
- ligne 174 : `Gérer son abonnement`
- ligne 178 : `Votre espace personnel`
- ligne 182 : `Messages reçus`
- ligne 186 : `Transmission et préférences`
- ligne 187 : `Transmission and preferences`
- ligne 190 : `Le hub administrateur`
- ligne 194 : `Les outils de confiance`
- ligne 198 : `Ce qui mérite votre attention`
- ligne 200 : `Unread notifications appear first; the filter lets you review history.`
- ligne 202 : `Ouvrir directement`
- ligne 210 : `Résultats liés`
- ligne 214 : `Vérifier un acte`
- ligne 218 : `Valider ou refuser`
- ligne 225 : `Accueil`
- ligne 226 : `Cercles`
- ligne 227 : `Discussion`
- ligne 231 : `Messages reçus`
- ligne 232 : `Mes mots pour demain`
- ligne 234 : `Profil`
- ligne 235 : `Administration`
- ligne 235 : `Administration`
- ligne 236 : `Notifications`
- ligne 236 : `Notifications`
- ligne 243 : `Accueil`
- ligne 248 : `Votre point de départ`
- ligne 250 : `L’accueil rassemble vos cercles, les invitations en attente`
- ligne 251 : `et les notifications non lues.`
- ligne 254 : `Tout est à portée`
- ligne 256 : `Utilisez la loupe pour chercher un message, un document ou`
- ligne 257 : `un souvenir dans tous vos cercles.`
- ligne 260 : `Les outils de test`
- ligne 262 : `En local, la carte « Outils de test » crée ou purge une`
- ligne 263 : `démonstration complète.`
- ligne 269 : `Cercles`
- ligne 279 : `Un cercle par famille`
- ligne 281 : `Chaque cercle est un espace privé : les membres voient les`
- ligne 282 : `messages, souvenirs et documents du cercle.`
- ligne 285 : `Invitez vos proches`
- ligne 287 : `Le propriétaire et les admins peuvent inviter, renommer ou`
- ligne 288 : `modérer les membres.`
- ligne 291 : `Tout le cercle au même endroit`
- ligne 293 : `Ouvrez un cercle pour retrouver la discussion, les souvenirs,`
- ligne 294 : `les documents et les exports.`
- ligne 300 : `Discussion`
- ligne 305 : `La conversation du cercle`
- ligne 307 : `Envoyez un message, une photo, une vidéo, un audio ou un`
- ligne 308 : `fichier. Les médias restent privés au cercle.`
- ligne 311 : `Réagir et répondre`
- ligne 313 : `Une seule réaction par personne et par message : choisir un`
- ligne 314 : `autre emoji remplace le précédent.`
- ligne 317 : `Écrire un document`
- ligne 319 : `Le bouton « Écrire un document » ouvre l’éditeur riche Quill`
- ligne 320 : `et partage une référence vivante dans le chat.`
- ligne 331 : `Les albums du cercle`
- ligne 333 : `Regroupez les photos et vidéos par moment, voyage ou saison.`
- ligne 336 : `Favoris et commentaires`
- ligne 338 : `Aimez un album et laissez un commentaire : les proches voient`
- ligne 339 : `le compteur et la discussion.`
- ligne 344 : `L’icône archive exporte les souvenirs du cercle, les documents`
- ligne 345 : `et le chat en HTML dans un ZIP.`
- ligne 356 : `Une timeline familiale`
- ligne 358 : `Les souvenirs datés se déroulent par année, avec une ligne`
- ligne 359 : `visuelle et des cartes alternées.`
- ligne 362 : `Filtrer et chercher`
- ligne 364 : `Filtrez par année, par favoris ou par mot dans le titre et`
- ligne 365 : `le récit.`
- ligne 368 : `Faire vivre un souvenir`
- ligne 370 : `Aimez, commentez et ouvrez un souvenir en modale pour lire`
- ligne 371 : `le récit complet.`
- ligne 382 : `Les écrits de la famille`
- ligne 383 : `Rédigez des documents en texte riche, rattachés au cercle.`
- ligne 386 : `Une référence, pas une copie`
- ligne 387 : `Partagé dans le chat, le document reste modifiable et`
- ligne 388 : `s’ouvre en aperçu.`
- ligne 392 : `Depuis « Mes mots pour demain », les documents Quill sont`
- ligne 393 : `téléchargés en PDF lisible.`
- ligne 399 : `Messages reçus`
- ligne 404 : `Les mots qui vous attendent`
- ligne 405 : `Les messages libérés pour vous apparaissent ici, avec leur`
- ligne 406 : `auteur et leur date de remise.`
- ligne 409 : `Lire et télécharger`
- ligne 410 : `Le texte est déchiffré à l’ouverture ; les pièces jointes`
- ligne 411 : `peuvent être téléchargées.`
- ligne 414 : `Un message, pas une notification`
- ligne 415 : `Une notification vous prévient, mais le message complet reste`
- ligne 416 : `dans cet espace.`
- ligne 421 : `transmission`
- ligne 422 : `Mes mots pour demain`
- ligne 429 : `Rédigez un message qui sera remis à une date choisie ou`
- ligne 430 : `après votre décès.`
- ligne 433 : `Chiffré et complet`
- ligne 435 : `Texte, photo, vidéo, audio et document Quill sont chiffrés`
- ligne 439 : `Le kit de continuité`
- ligne 441 : `Le profil permet de générer deux parts PDF et une archive`
- ligne 442 : `chiffrée pour vos contacts de confiance.`
- ligne 455 : `L’essai donne accès à Premium sans débit. Il se termine au`
- ligne 461 : `L’engagement de 12 mois commence à la fin de l’essai.`
- ligne 464 : `Gérer son abonnement`
- ligne 466 : `Le portail Stripe permet de mettre à jour le moyen de`
- ligne 467 : `paiement et de gérer l’abonnement.`
- ligne 473 : `Profil`
- ligne 478 : `Votre espace personnel`
- ligne 480 : `Modifiez votre nom, votre photo et votre adresse de connexion.`
- ligne 483 : `Messages reçus`
- ligne 485 : `La grande carte en haut mène aux messages qui vous ont été`
- ligne 486 : `confiés.`
- ligne 489 : `Transmission et préférences`
- ligne 491 : `Contacts de confiance, kit de continuité, Premium et`
- ligne 492 : `préférences sont regroupés en blocs dépliables.`
- ligne 498 : `Administration`
- ligne 503 : `Le hub administrateur`
- ligne 505 : `Compteurs des membres, cercles, messages, actes, e-mails`
- ligne 506 : `en alerte et abonnements Premium.`
- ligne 509 : `Les outils de confiance`
- ligne 511 : `Utilisateurs, abonnements, modération, alertes, actes,`
- ligne 512 : `audit, e-mails et sauvegarde.`
- ligne 517 : `notifications`
- ligne 518 : `Notifications`
- ligne 523 : `Ce qui mérite votre attention`
- ligne 524 : `Les notifications non lues s’affichent en premier ; le filtre`
- ligne 528 : `Ouvrir directement`
- ligne 529 : `Une notification de message ouvre la discussion ; un message`
- ligne 530 : `libéré ouvre la boîte de réception.`
- ligne 542 : `La recherche couvre les messages, documents, souvenirs et`
- ligne 543 : `albums de vos cercles.`
- ligne 546 : `Résultats liés`
- ligne 547 : `Chaque résultat indique son type et son cercle, et ouvre`
- ligne 548 : `directement le contenu.`
- ligne 554 : `Administration`
- ligne 559 : `Vérifier un acte`
- ligne 560 : `Les actes déposés par les contacts attendent une revue`
- ligne 561 : `humaine avant toute libération.`
- ligne 564 : `Valider ou refuser`
- ligne 565 : `La validation ouvre 14 jours de grâce ; le refus annule le`
- ligne 566 : `signalement avec un motif.`
- ligne 584 : `Visite guidée`

### `features/messaging/chat_screen.dart`
- ligne 83 : `Média joint`
- ligne 164 : `Marquage de la conversation comme lue impossible : $e`
- ligne 374 : `Recherche impossible.`
- ligne 482 : `Discussion privée`
- ligne 483 : `Discussion familiale`
- ligne 499 : `Tous les messages de votre cercle, réunis dans un espace`
- ligne 500 : `privé et chaleureux.`
- ligne 549 : `Appuyez longuement sur un message pour y réagir,`
- ligne 550 : `répondre, le modifier ou le supprimer.`
- ligne 586 : `Voir les documents du cercle`
- ligne 599 : `Rechercher dans la discussion`
- ligne 663 : `Partager dans la discussion`
- ligne 681 : `Titre, mise en forme… puis partage dans la discussion`
- ligne 775 : `Envoi du fichier impossible.`
- ligne 801 : `Joindre un fichier`
- ligne 838 : `Un petit mot pour vos proches…`
- ligne 849 : `Annuler`
- ligne 853 : `Envoyer`
- ligne 892 : `Aucun codec audio supporté par ce navigateur`
- ligne 918 : `Enregistrement vocal impossible : $e`
- ligne 922 : `Enregistrement impossible : $detail`
- ligne 982 : `Envoi du vocal impossible.`
- ligne 1010 : `« ${media.fileName} » téléchargé.`
- ligne 1229 : `Annuler l’enregistrement`
- ligne 1255 : `Appuyez sur envoyer pour partager.`
- ligne 1279 : `Envoyer le vocal`
- ligne 1310 : `Réaction impossible.`
- ligne 1321 : `Modifier le message`
- ligne 1329 : `Votre message…`
- ligne 1337 : `Annuler`
- ligne 1341 : `Enregistrer`
- ligne 1360 : `Modification impossible.`
- ligne 1372 : `Signaler ce message`
- ligne 1392 : `Annuler`
- ligne 1421 : `Signalement impossible.`
- ligne 1477 : `Votre message`
- ligne 1525 : `Une seule réaction : en choisir une autre remplacera`
- ligne 1526 : `la vôtre.`
- ligne 1641 : `Suppression impossible.`
- ligne 1757 : `Impossible de charger les messages pour le moment.`
- ligne 1780 : `Bonjour la famille 👋`
- ligne 1922 : `Bonjour la famille 👋`
- ligne 2144 : `Fermer la recherche`
- ligne 2165 : `Rechercher dans la discussion…`
- ligne 2262 : `Discussion privée`
- ligne 2263 : `Discussion familiale`
- ligne 2280 : `Rechercher`
- ligne 2286 : `Infos de la discussion`
- ligne 2720 : `Partager une photo`
- ligne 2725 : `Envoyer un vocal`
- ligne 2776 : `pour « $query »`
- ligne 2828 : `Aucun message trouvé`
- ligne 2834 : `Aucun message ne correspond à « $query ». Essayez un autre`
- ligne 2835 : `mot ou une autre expression.`
- ligne 2844 : `Effacer la recherche`
- ligne 2918 : `févr.`
- ligne 2919 : `août`
- ligne 2919 : `déc.`
- ligne 3124 : `Modifier ou supprimer`
- ligne 3275 : `février`
- ligne 3281 : `août`
- ligne 3285 : `décembre`
- ligne 3464 : `En réponse à ${message.authorName}`
- ligne 3684 : `Agrandir la photo`
- ligne 3727 : `Fermer la photo`
- ligne 3749 : `Agrandir le document`
- ligne 3751 : `Télécharger le document`
- ligne 3840 : `Document du cercle · toucher pour prévisualiser`
- ligne 3938 : `Téléchargement du PDF impossible.`
- ligne 3982 : `Écouter`
- ligne 3987 : `Écouter`
- ligne 3995 : `Fermer`
- ligne 4048 : `Ouvrir`
- ligne 4064 : `Aperçu indisponible — ouvrez le fichier pour le lire.`
- ligne 4093 : `Aucun aperçu pour ce type de fichier.`
- ligne 4100 : `Utilisez « Ouvrir » pour le consulter dans votre navigateur.`
- ligne 4327 : `Écouter`
- ligne 4394 : `Télécharger l’audio`
- ligne 4548 : `Télécharger la vidéo`
- ligne 4747 : `Chargement…`
- ligne 4748 : `Messages précédents`
- ligne 4879 : `Tous`
- ligne 4912 : `Tous`
- ligne 4944 : `Tout`
- ligne 4947 : `Vidéos`
- ligne 4986 : `vidéos`
- ligne 4994 : `ce contenu`

### `features/family/circle_detail_screen.dart`
- ligne 79 : `Discussion`
- ligne 86 : `Discussion indisponible : $e`
- ligne 109 : `Discussion privée indisponible.`
- ligne 123 : `Renommer le cercle`
- ligne 128 : `Nom du cercle`
- ligne 134 : `Annuler`
- ligne 138 : `Enregistrer`
- ligne 157 : `Renommage impossible : $e`
- ligne 172 : `Supprimer ce cercle ?`
- ligne 174 : `Le cercle, ses membres, ses discussions et ses invitations`
- ligne 175 : `seront définitivement supprimés. Cette action est irréversible.`
- ligne 180 : `Annuler`
- ligne 187 : `Supprimer`
- ligne 205 : `Suppression impossible : $e`
- ligne 216 : `Quitter ce cercle ?`
- ligne 218 : `Vous ne verrez plus les messages, les documents ni les membres`
- ligne 219 : `de « $circleName ». Le propriétaire devra vous réinviter pour`
- ligne 225 : `Annuler`
- ligne 249 : `Impossible de quitter le cercle.`
- ligne 262 : `Retirer ce membre ?`
- ligne 264 : `« ${member.displayName} » perdra l’accès aux messages, documents`
- ligne 265 : `et membres de ce cercle.`
- ligne 270 : `Annuler`
- ligne 295 : `« ${member.displayName} » a été retiré.`
- ligne 304 : `Retrait impossible.`
- ligne 332 : `Invitation envoyée à $email.`
- ligne 338 : `Invitation impossible. Réessayez.`
- ligne 369 : `Renommer le cercle`
- ligne 371 : `Nouveau cercle`
- ligne 390 : `Supprimer le cercle`
- ligne 439 : `Cercle familial`
- ligne 440 : `Votre cercle`
- ligne 441 : `Chargement des membres…`
- ligne 455 : `Cercle familial`
- ligne 456 : `Votre cercle`
- ligne 460 : `Impossible de charger les membres du cercle.`
- ligne 493 : `Cercle familial`
- ligne 494 : `Votre cercle`
- ligne 496 : `${list.length} membre${list.length > 1 ?`
- ligne 497 : `réuni${list.length > 1 ?`
- ligne 497 : `} dans un espace privé.`
- ligne 538 : `Les visages`
- ligne 539 : `Membres du cercle`
- ligne 593 : `Faire grandir le cercle`
- ligne 594 : `Inviter un proche`
- ligne 622 : `ce cercle`
- ligne 635 : `Quitter le cercle`
- ligne 727 : `Tout le cercle au même endroit`
- ligne 734 : `Un message, une photo, un vocal : les petits riens`
- ligne 735 : `qui gardent le lien.`
- ligne 754 : `Ouvrir la discussion`
- ligne 804 : `Souvenirs du cercle`
- ligne 810 : `Albums photo/vidéo et mémoire familiale`
- ligne 888 : `Documents du cercle`
- ligne 895 : `Recettes, récits et histoires partagées`
- ligne 928 : `Propriétaire`
- ligne 930 : `Invité`
- ligne 931 : `Membre`
- ligne 960 : `Membre`
- ligne 968 : `Vous`
- ligne 984 : `Discuter en privé`
- ligne 994 : `Retirer du cercle`
- ligne 1037 : `Invité`
- ligne 1038 : `Membre`
- ligne 1053 : `Invitation relancée jusqu’au ${_date(expiresAt)}.`
- ligne 1064 : `Renvoi de l’invitation impossible.`
- ligne 1094 : `Invitations en attente`
- ligne 1101 : `Ces personnes n’ont pas encore rejoint le cercle.`
- ligne 1102 : `« Renvoyer » prolonge l’invitation de 14 jours.`
- ligne 1125 : `${_role(invitation.role)} · expire le`
- ligne 1126 : `${_date(invitation.expiresAt)}`
- ligne 1134 : `Renvoyer l’invitation`
- ligne 1201 : `Un proche vous manque ?`
- ligne 1209 : `Il recevra une invitation par e-mail. Vous choisissez son rôle`
- ligne 1210 : `dans le cercle.`
- ligne 1232 : `Rôle`
- ligne 1234 : `Membre`
- ligne 1236 : `Invité`
- ligne 1258 : `Envoi…`
- ligne 1258 : `Envoyer l’invitation`
- ligne 1281 : `Inviter`

### `features/memories/story_screen.dart`
- ligne 57 : `souvenir.jpg`
- ligne 75 : `Ajout impossible : $error`
- ligne 85 : `Supprimer ce souvenir ?`
- ligne 86 : `« ${memory.title} » sera supprimé pour tout le cercle.`
- ligne 90 : `Annuler`
- ligne 97 : `Supprimer`
- ligne 109 : `Suppression impossible.`
- ligne 140 : `Favori impossible.`
- ligne 194 : `Impossible de charger Notre histoire.`
- ligne 206 : `Mémoire familiale`
- ligne 209 : `Un récit, une anecdote, un événement : chaque`
- ligne 210 : `souvenir daté construit la mémoire du cercle.`
- ligne 217 : `Ajoutez le premier récit familial avec le bouton`
- ligne 219 : `Ajouter un souvenir`
- ligne 257 : `Mémoire familiale`
- ligne 260 : `${filtered.length} souvenir`
- ligne 262 : `affiché${filtered.length > 1 ?`
- ligne 262 : `} sur`
- ligne 270 : `Rechercher un souvenir…`
- ligne 276 : `Effacer la recherche`
- ligne 337 : `Essayez un autre mot, une autre année, ou`
- ligne 338 : `désactivez le filtre « Favoris ».`
- ligne 565 : `Actions du souvenir`
- ligne 577 : `Supprimer`
- ligne 627 : `Ajouté par ${media!.ownerName}`
- ligne 645 : `Retirer des favoris`
- ligne 646 : `Ajouter aux favoris`
- ligne 768 : `Fermer`
- ligne 824 : `Ajouté par ${media!.ownerName}`
- ligne 848 : `Retirer des favoris`
- ligne 913 : `Commentaire impossible.`
- ligne 929 : `Suppression impossible.`
- ligne 976 : `Fermer`
- ligne 990 : `Impossible de charger les commentaires.`
- ligne 1000 : `Aucun commentaire pour l’instant.`
- ligne 1001 : `Soyez le premier à réagir.`
- ligne 1052 : `Supprimer le commentaire`
- ligne 1092 : `Écrire un commentaire…`
- ligne 1099 : `Envoyer`
- ligne 1190 : `Nouveau souvenir`
- ligne 1203 : `Ex. Le premier été à Belle-Île`
- ligne 1213 : `Récit (facultatif)`
- ligne 1226 : `Choisir une date`
- ligne 1238 : `Ajouter une photo`
- ligne 1252 : `Annuler`
- ligne 1271 : `Ajouter`

### `features/transmission/legacy_messages_screen.dart`
- ligne 24 : `Au décès`
- ligne 24 : `À une date`
- ligne 27 : `Scellé`
- ligne 28 : `Programmé`
- ligne 29 : `Libéré`
- ligne 30 : `Annulé`
- ligne 31 : `Contesté`
- ligne 84 : `Impossible de déchiffrer ce message.`
- ligne 85 : `Vérifiez votre connexion.`
- ligne 93 : `Pièces jointes`
- ligne 111 : `Déchiffrer et télécharger`
- ligne 164 : `Déchiffrement impossible.`
- ligne 206 : `« $fileName » déchiffré et téléchargé.`
- ligne 220 : `Supprimer ce message ?`
- ligne 222 : `Le message et ses pièces jointes seront définitivement supprimés.`
- ligne 246 : `Suppression impossible.`
- ligne 260 : `Annuler ce message ?`
- ligne 262 : `Le message ne sera pas remis. Cette action est définitive.`
- ligne 274 : `Annuler le message`
- ligne 286 : `Annulation impossible.`
- ligne 301 : `Vous êtes en vie ?`
- ligne 303 : `Tous les signalements de décès en cours seront annulés.`
- ligne 304 : `Vos messages resteront scellés et ne seront pas libérés.`
- ligne 327 : `Signalement annulé. Vos messages restent scellés.`
- ligne 335 : `Confirmation impossible.`
- ligne 356 : `Messages reçus`
- ligne 383 : `Impossible de charger vos messages.`
- ligne 401 : `Transmission`
- ligne 402 : `Des mots\npour plus tard`
- ligne 404 : `Écrivez aujourd’hui un message qui sera remis à`
- ligne 405 : `une date choisie, ou après votre décès.`
- ligne 412 : `Écrire un message`
- ligne 437 : `Transmission`
- ligne 441 : `} conservé`
- ligne 442 : `} et chiffré`
- ligne 443 : `} sur la plateforme.`
- ligne 498 : `Annuler le message`
- ligne 502 : `Supprimer`
- ligne 522 : `Aucun destinataire`
- ligne 523 : `Pour ${message.recipients.join(`
- ligne 581 : `Mes mots pour demain`
- ligne 585 : `Messages remis à une date choisie ou après votre décès`
- ligne 601 : `Ouvrir mes messages`
- ligne 642 : `Un décès a été signalé`
- ligne 654 : `Si vous êtes en vie, confirmez-le sans attendre : vos messages`
- ligne 655 : `seront libérés après le $date sans réponse.`

### `features/transmission/trusted_contacts_card.dart`
- ligne 59 : `Nom du contact`
- ligne 86 : `Annuler`
- ligne 120 : `Contact de confiance désigné.`
- ligne 129 : `Désignation impossible.`
- ligne 143 : `Retirer ce contact ?`
- ligne 145 : `« ${contact.displayName} » ne détiendra plus la part`
- ligne 146 : `${contact.slot.toUpperCase()} du kit.`
- ligne 151 : `Annuler`
- ligne 170 : `Retrait impossible.`
- ligne 201 : `Acte déposé pour ${designation.ownerName}.`
- ligne 202 : `Il sera vérifié avant toute libération.`
- ligne 203 : `} concerné`
- ligne 215 : `Signalement impossible.`
- ligne 237 : `Vous êtes désormais contact de confiance.`
- ligne 238 : `Désignation refusée.`
- ligne 245 : `Réponse impossible.`
- ligne 315 : `${invitation.ownerName ??`
- ligne 315 : `} vous désigne comme`
- ligne 316 : `contact de confiance (part ${invitation.slot.toUpperCase()}).`
- ligne 327 : `Accepter`
- ligne 336 : `Refuser`
- ligne 459 : `Part ${slot.toUpperCase()} — personne désignée`
- ligne 490 : `Désigner`
- ligne 560 : `Vous êtes contact de confiance`
- ligne 564 : `Pour ${designation.ownerName} ·`
- ligne 577 : `En cas de décès, vous pouvez déposer un acte officiel.`
- ligne 578 : `La personne sera notifiée et disposera de 14 jours pour`
- ligne 579 : `confirmer qu’elle est en vie.`
- ligne 603 : `Signaler un décès`
- ligne 682 : `Impossible de lire ce fichier.`
- ligne 710 : `Signaler un décès`
- ligne 725 : `Cette action est grave. Elle concerne ${widget.ownerName}`
- ligne 726 : `et ne doit être utilisée qu’en cas de décès réel.`
- ligne 727 : `Un acte officiel est obligatoire.`
- ligne 736 : `La personne sera notifiée immédiatement et disposera de`
- ligne 737 : `14 jours pour répondre « Je suis en vie ». Sans réponse,`
- ligne 738 : `ses messages « au décès » seront libérés.`
- ligne 750 : `Choisir l’acte officiel`
- ligne 781 : `Autorité émettrice *`
- ligne 782 : `Mairie, hôpital, notaire…`
- ligne 790 : `Référence de l’acte (facultatif)`
- ligne 801 : `Acte daté du`
- ligne 815 : `Je certifie être informé du décès de ${widget.ownerName}`
- ligne 816 : `et déposer un acte officiel.`
- ligne 827 : `Annuler`
- ligne 846 : `Déposer l’acte`

### `features/memories/albums_screen.dart`
- ligne 79 : `Annuler`
- ligne 84 : `Créer`
- ligne 108 : `Création de l’album impossible.`
- ligne 127 : `Favori impossible.`
- ligne 153 : `Exporter les souvenirs ?`
- ligne 155 : `Tous les albums, photos, vidéos, souvenirs, documents et la`
- ligne 156 : `discussion du cercle seront réunis dans une archive ZIP`
- ligne 157 : `(transcript HTML pour le chat). Cela peut prendre du temps.`
- ligne 162 : `Annuler`
- ligne 173 : `Préparation…`
- ligne 183 : `cercle`
- ligne 198 : `Export terminé : ${result.files} fichiers,`
- ligne 199 : `${result.albums} albums, ${result.memories} souvenirs,`
- ligne 210 : `Export impossible.`
- ligne 262 : `Souvenirs de famille`
- ligne 263 : `Les albums\ndu cercle`
- ligne 265 : `Photos et vidéos réunies par souvenir. Tout le cercle`
- ligne 266 : `peut consulter et enrichir les albums.`
- ligne 280 : `Rechercher un album…`
- ligne 286 : `Effacer la recherche`
- ligne 355 : `Récits, anecdotes et souvenirs datés`
- ligne 378 : `Photos et vidéos`
- ligne 394 : `Impossible de charger les albums.`
- ligne 410 : `Aucun album pour l’instant`
- ligne 411 : `Aucun album trouvé`
- ligne 413 : `Créez un album puis ajoutez les photos et`
- ligne 414 : `vidéos de vos souvenirs.`
- ligne 415 : `Essayez un autre mot ou désactivez le filtre`
- ligne 416 : `« Favoris ».`
- ligne 418 : `Créer un album`
- ligne 476 : `${visible[i].itemCount} média`
- ligne 651 : `Commentaire impossible.`
- ligne 667 : `Suppression impossible.`
- ligne 712 : `Fermer`
- ligne 725 : `Impossible de charger les commentaires.`
- ligne 735 : `Aucun commentaire pour l’instant.`
- ligne 736 : `Soyez le premier à réagir.`
- ligne 787 : `Supprimer le commentaire`
- ligne 826 : `Écrire un commentaire…`
- ligne 833 : `Envoyer`
- ligne 924 : `Stockage du cercle`
- ligne 925 : `${formatBytes(used)} utilisés`
- ligne 930 : `sur 250 Go`

### `features/premium/premium_screen.dart`
- ligne 30 : `Paiement indisponible. Vérifie que les fonctions Stripe sont`
- ligne 31 : `servies et configurées.`
- ligne 38 : `Portail indisponible. Vérifie que la fonction Stripe est servie.`
- ligne 52 : `Annuler l’essai ?`
- ligne 52 : `Résilier Premium ?`
- ligne 55 : `Vous gardez l’accès Premium jusqu’au $label, sans débit.`
- ligne 56 : `Aucun engagement ne commencera.`
- ligne 57 : `Premium reste actif jusqu’au $label. Aucun nouveau`
- ligne 58 : `prélèvement ne sera effectué.`
- ligne 63 : `Annuler`
- ligne 70 : `Annuler l’essai`
- ligne 70 : `Résilier`
- ligne 86 : `Essai annulé. Premium reste actif jusqu’au $label.`
- ligne 87 : `Résiliation programmée à la fin de la période.`
- ligne 99 : `Résiliation impossible.`
- ligne 159 : `Impossible de charger le statut Premium.`
- ligne 170 : `Paiement reçu. Le statut Premium peut prendre quelques`
- ligne 171 : `secondes pour apparaître. Actualise si besoin.`
- ligne 178 : `Paiement annulé. Aucun montant n’a été débité.`
- ligne 186 : `Tout l’espace familial, la transmission et les souvenirs`
- ligne 187 : `réunis. 10 € par mois, engagement 12 mois.`
- ligne 209 : `Paiement sécurisé par Stripe. En mode test, aucune carte`
- ligne 210 : `réelle n’est débitée.`
- ligne 260 : `15 jours offerts, puis engagement 12 mois à partir de la fin`
- ligne 322 : `Premium actif`
- ligne 333 : `Essai gratuit jusqu’au ${_date(status.trialEnd)}`
- ligne 334 : `Prochaine échéance : ${_date(status.currentPeriodEnd)}`
- ligne 339 : `Puis 10 €/mois, engagement jusqu’au`
- ligne 347 : `Engagement jusqu’au ${_date(status.commitmentEnd)}`
- ligne 370 : `Résiliation programmée à la fin de la période.`
- ligne 388 : `Annuler l’essai`
- ligne 388 : `Résilier`
- ligne 393 : `Résiliation possible à partir du`
- ligne 410 : `Créer et animer vos cercles familiaux`
- ligne 411 : `Albums, souvenirs et documents sans limite de lecture`
- ligne 412 : `Messages différés et contacts de confiance`
- ligne 413 : `Kit de continuité et export chiffré`
- ligne 426 : `Ce que Premium débloque`
- ligne 527 : `Abonnement actif`

### `features/family/circles_screen.dart`
- ligne 71 : `Nouveau cercle`
- ligne 77 : `Donnez-lui un nom qui rassemble : la famille, les cousins,`
- ligne 78 : `les amis de toujours…`
- ligne 91 : `Nom du cercle`
- ligne 102 : `Annuler`
- ligne 106 : `Créer`
- ligne 125 : `Création impossible. Réessayez.`
- ligne 148 : `Discussion indisponible : $e`
- ligne 164 : `Renommer le cercle`
- ligne 170 : `Nom du cercle`
- ligne 178 : `Annuler`
- ligne 182 : `Enregistrer`
- ligne 198 : `Cercle renommé.`
- ligne 203 : `Renommage impossible.`
- ligne 222 : `Supprimer ce cercle ?`
- ligne 224 : `« ${circle.name} » et tous ses contenus (messages, documents,`
- ligne 225 : `photos) seront définitivement supprimés pour tous les membres.`
- ligne 230 : `Annuler`
- ligne 238 : `Supprimer`
- ligne 251 : `Cercle supprimé.`
- ligne 256 : `Suppression impossible.`
- ligne 271 : `Quitter ce cercle ?`
- ligne 273 : `Vous ne verrez plus les messages, les documents ni les membres`
- ligne 274 : `de « ${circle.name} ». Le propriétaire devra vous réinviter`
- ligne 275 : `pour revenir.`
- ligne 280 : `Annuler`
- ligne 297 : `Vous avez quitté « ${circle.name} ».`
- ligne 306 : `Impossible de quitter le cercle.`
- ligne 332 : `Nouveau cercle`
- ligne 386 : `Impossible de charger vos cercles pour le moment.`
- ligne 397 : `Réunissez vos proches dans un espace privé,`
- ligne 398 : `puis invitez-les par e-mail. Tout commence ici.`
- ligne 399 : `Créer mon premier cercle`
- ligne 563 : `Ouvrir le cercle ${circle.name}`
- ligne 627 : `Actions du cercle`
- ligne 799 : `Ouvrir la discussion`

### `features/transmission/legacy_death_review_screen.dart`
- ligne 55 : `La grâce de 14 jours commencera pour ${review.ownerName}.`
- ligne 56 : `Ses messages « au décès » seront libérés à l’échéance si elle`
- ligne 57 : `ne confirme pas être en vie.`
- ligne 62 : `Annuler`
- ligne 84 : `Acte validé. $count dossier${count > 1 ?`
- ligne 84 : `} en grâce.`
- ligne 91 : `Validation impossible.`
- ligne 109 : `Refuser cet acte ?`
- ligne 114 : `Aucun message ne sera libéré. Le motif sera transmis au`
- ligne 115 : `propriétaire et au contact.`
- ligne 124 : `Motif du refus`
- ligne 125 : `Acte illisible, autorité non reconnue…`
- ligne 133 : `Annuler`
- ligne 140 : `Refuser`
- ligne 159 : `Acte refusé. Aucun message libéré.`
- ligne 164 : `Refus impossible.`
- ligne 186 : `Délivrabilité e-mail`
- ligne 210 : `Impossible de charger la file de vérification.`
- ligne 221 : `Administration`
- ligne 222 : `Aucun acte\nà vérifier`
- ligne 224 : `Les actes déposés par les contacts de confiance`
- ligne 225 : `apparaîtront ici avant toute libération.`
- ligne 231 : `Tout est à jour. Aucun dossier en attente.`
- ligne 244 : `Administration`
- ligne 245 : `Actes\nà vérifier`
- ligne 325 : `Déposé par ${review.reporterName ??`
- ligne 337 : `Autorité`
- ligne 338 : `Référence`
- ligne 348 : `Voir l’acte`
- ligne 354 : `Refuser`
- ligne 443 : `Administration`
- ligne 448 : `Vérification des actes de décès`
- ligne 449 : `} à vérifier`
- ligne 465 : `Ouvrir l’administration`

### `features/transmission/continuity_kit_pdf.dart`
- ligne 25 : `Kit de continuité - part $partLabel`
- ligne 26 : `La vie qui bouscule`
- ligne 27 : `La vie qui bouscule`
- ligne 46 : `Kit de continuité`
- ligne 55 : `Version $version · générée le $date`
- ligne 67 : `Document confidentiel. Cette part est destinée à`
- ligne 69 : `Elle ne permet pas, seule, de lire les messages.`
- ligne 70 : `Ne la transmettez jamais avec l'autre part dans le même message.`
- ligne 76 : `Votre part`
- ligne 91 : `Part $partLabel sur 2. L'autre part est détenue par`
- ligne 97 : `Procédure de libération`
- ligne 102 : `1. Après 90 jours d'indisponibilité de la plateforme et`
- ligne 103 : `présentation d'un document officiel (jugement de liquidation,`
- ligne 104 : `dissolution ou attestation équivalente), réunissez les deux parts.`
- ligne 107 : `2. Décodez les deux codes Base64. Chaque part fait 32 octets.`
- ligne 110 : `3. Combinez les deux parts par XOR, octet par octet, pour`
- ligne 111 : `retrouver la clé de 32 octets. Encodez-la en Base64.`
- ligne 114 : `4. Ouvrez l'archive kit-donnees-chiffrees-v$version.zip,`
- ligne 115 : `déchiffrez manifest.enc avec cette clé, puis les fichiers`
- ligne 116 : `pieces-jointes/*.enc avec les enveloppes du manifeste.`
- ligne 119 : `5. Pour les messages « au décès », un acte de décès est exigé,`
- ligne 120 : `suivi de 14 jours de grâce, comme en fonctionnement normal.`
- ligne 127 : `Gardez ce PDF hors ligne, dans un lieu sûr.`
- ligne 128 : `Ne photographiez pas les deux parts ensemble.`
- ligne 130 : `Si vous perdez cette part, le propriétaire doit régénérer le kit`
- ligne 131 : `et vous remettre une nouvelle part.`
- ligne 134 : `La plateforme ne détient pas cette part et ne peut pas la`
- ligne 140 : `La vie qui bouscule - transmettre les souvenirs, pas les perdre.`

### `features/transmission/continuity_kit_card.dart`
- ligne 56 : `Générer le kit de continuité ?`
- ligne 58 : `Deux PDF et une archive chiffrée vont être téléchargés.`
- ligne 59 : `Remettez la part A à ${contactA.displayName} et la part B à`
- ligne 60 : `${contactB.displayName}, séparément. L’archive peut être confiée`
- ligne 61 : `à l’un ou l’autre. Les anciennes parts seront révoquées.`
- ligne 66 : `Annuler`
- ligne 70 : `Générer`
- ligne 86 : `Le propriétaire`
- ligne 107 : `kit-continuite-part-a-v${info.version}`
- ligne 114 : `kit-continuite-part-b-v${info.version}`
- ligne 121 : `kit-donnees-chiffrees-v${info.version}`
- ligne 133 : `Kit version ${info.version} généré : 2 parts PDF + archive`
- ligne 134 : `chiffrée. Remettez chaque part séparément.`
- ligne 146 : `Génération du kit impossible.`
- ligne 167 : `Tester le kit`
- ligne 176 : `Collez les codes Base64 présents dans les PDF A et B.`
- ligne 177 : `Le test vérifie qu’ils reconstituent la clé actuelle,`
- ligne 178 : `sans envoyer les parts au serveur.`
- ligne 187 : `Code de la part A`
- ligne 197 : `Code de la part B`
- ligne 208 : `Annuler`
- ligne 220 : `Tester`
- ligne 248 : `Les deux parts ne correspondent pas à la clé actuelle.`
- ligne 249 : `Régénérez le kit et redistribuez les nouvelles parts.`
- ligne 264 : `Kit validé. Test n°${result.testCount} enregistré.`
- ligne 272 : `Test du kit impossible.`

### `features/admin/admin_users_screen.dart`
- ligne 78 : `Annuler`
- ligne 95 : `Suspendre ce compte`
- ligne 100 : `Motif (visible dans l’audit)`
- ligne 106 : `Annuler`
- ligne 123 : `Administration`
- ligne 129 : `Administration`
- ligne 132 : `Les actions sensibles sont auditées. La MFA (TOTP) et une`
- ligne 133 : `session de moins de 30 minutes sont obligatoires.`
- ligne 144 : `Rechercher`
- ligne 160 : `Aucun utilisateur trouvé.`
- ligne 185 : `Réactiver`
- ligne 185 : `Réactiver $name ?`
- ligne 190 : `$name réactivé.`
- ligne 193 : `Donner le rôle admin à $name ?`
- ligne 198 : `$name est maintenant administrateur.`
- ligne 201 : `Retirer le rôle admin à $name ?`
- ligne 206 : `Rôle admin retiré à $name.`
- ligne 210 : `Réinitialiser la MFA`
- ligne 211 : `Supprimer les facteurs TOTP de $name ? Cette personne devra les réenrôler.`
- ligne 217 : `MFA réinitialisée pour $name.`
- ligne 282 : `Réactiver`
- ligne 295 : `Réinitialiser la MFA`

### `features/transmission/legacy_composer_screen.dart`
- ligne 62 : `Ajoutez un titre et un message.`
- ligne 68 : `Choisissez au moins un destinataire.`
- ligne 101 : `Enregistrement impossible : $error`
- ligne 146 : `Transmission`
- ligne 147 : `Un mot\npour demain`
- ligne 159 : `La clé est conservée de façon chiffrée par la`
- ligne 160 : `plateforme pour permettre la récupération sur un`
- ligne 161 : `autre appareil. L’équipe s’interdit de lire vos`
- ligne 162 : `messages ; aucun écran d’administration ne le permet.`
- ligne 177 : `Titre du message`
- ligne 178 : `Ex. Pour le jour de ton mariage`
- ligne 189 : `Votre message`
- ligne 191 : `Écrivez ce que vous voulez transmettre…`
- ligne 211 : `Ajouter un média ou un document`
- ligne 212 : `Ajouter un média ou un document`
- ligne 238 : `Quand le remettre ?`
- ligne 272 : `La date sert de garde-fou : le message pourra`
- ligne 273 : `aussi être remis après un décès documenté.`
- ligne 274 : `Le message sera remis à cette date.`
- ligne 294 : `Impossible de charger les membres des cercles.`
- ligne 300 : `Aucun membre disponible. Invitez d’abord des proches`
- ligne 301 : `dans un cercle.`

### `features/admin/admin_backup_screen.dart`
- ligne 45 : `Cette section est réservée aux administrateurs.`
- ligne 51 : `Génère un ZIP avec database.sql et les fichiers Storage.`
- ligne 52 : `Le dossier backups/ est ignoré par Git.`
- ligne 59 : `2. Vérifier une sauvegarde`
- ligne 61 : `Contrôle que le ZIP contient bien le SQL et les fichiers.`
- ligne 69 : `3. Tester une restauration`
- ligne 71 : `⚠️ Ne restaure jamais directement la base de travail.`
- ligne 72 : `Crée une base restore_test, restaure, vérifie, puis supprime.`
- ligne 84 : `Task Scheduler lance le script à 03:30. Vérifie le dossier`
- ligne 85 : `backups/ et la rétention de 7 jours.`
- ligne 103 : `• Le dump ne contient pas les secrets Vault.\n`
- ligne 104 : `• Storage est copié depuis /mnt du conteneur.\n`
- ligne 105 : `• En production, active les backups + PITR Supabase.\n`
- ligne 106 : `• Teste une restauration sur staging au moins une fois`
- ligne 156 : `Commande copiée.`
- ligne 229 : `Sauvegarde locale`
- ligne 243 : `Ouvrir`

### `features/transmission/legacy_media_menu.dart`
- ligne 54 : `Prendre une photo`
- ligne 62 : `Filmer une vidéo`
- ligne 70 : `Enregistrer un audio`
- ligne 81 : `Créer un document (Quill)`
- ligne 153 : `Titre du document`
- ligne 159 : `Fermer`
- ligne 192 : `Écrivez votre document…`
- ligne 205 : `Annuler`
- ligne 210 : `Ajouter`
- ligne 312 : `Accès au micro refusé`
- ligne 325 : `Aucun codec audio supporté`
- ligne 341 : `Enregistrement impossible : $error`
- ligne 354 : `Enregistrer un audio`
- ligne 367 : `Appuyez pour démarrer`
- ligne 381 : `Annuler`
- ligne 388 : `Arrêter`
- ligne 388 : `Enregistrer`

### `features/demo/demo_service.dart`
- ligne 44 : `invitations`
- ligne 45 : `notifications`
- ligne 59 : `Nettoyage des anciennes données…`
- ligne 81 : `Envoi de ${asset.displayName}…`
- ligne 102 : `Création des familles, messages et notifications…`
- ligne 116 : `Suppression des données…`
- ligne 118 : `Suppression des médias…`
- ligne 182 : `Vidéo de famille ${parts[1]}.mp4`
- ligne 193 : `La Joie`
- ligne 195 : `Le Temps`
- ligne 196 : `La Tristesse`
- ligne 198 : `La Solitude`
- ligne 199 : `Les Souvenirs`
- ligne 200 : `La Vie`
- ligne 201 : `La Mort`
- ligne 202 : `La Liberté`

### `features/documents/document_composer_dialog.dart`
- ligne 136 : `Impossible de charger ce document.`
- ligne 166 : `Ajoutez un titre ou un peu de texte avant d’enregistrer.`
- ligne 209 : `Création`
- ligne 227 : `Document enregistré dans le cercle, mais partage dans le chat`
- ligne 228 : `impossible.`
- ligne 250 : `$action du document impossible. Réessayez.`
- ligne 251 : `$action impossible : $detail`
- ligne 259 : `Enregistrer`
- ligne 262 : `Créer`
- ligne 299 : `Modifier le document`
- ligne 305 : `Les modifications sont enregistrées dans le cercle.`
- ligne 307 : `Il sera ajouté au cercle et partagé dans la discussion.`
- ligne 308 : `Il sera ajouté aux documents du cercle.`
- ligne 316 : `Fermer`
- ligne 332 : `Titre du document (facultatif)`
- ligne 394 : `Annuler`

### `features/home/home_screen.dart`
- ligne 132 : `$pendingCount invitation${pendingCount > 1 ?`
- ligne 243 : `à vous`
- ligne 265 : `février`
- ligne 271 : `août`
- ligne 275 : `décembre`
- ligne 398 : `Rechercher`
- ligne 405 : `Notifications`
- ligne 413 : `Ouvrir mon profil`
- ligne 466 : `Cercles`
- ligne 466 : `Cercle`
- ligne 472 : `Invitations`
- ligne 473 : `Invitation`
- ligne 643 : `Votre premier cercle`
- ligne 648 : `Réunissez vos proches dans un espace privé,`
- ligne 649 : `à vous.`
- ligne 659 : `Créer un cercle`

### `features/transmission/legacy_email_monitor_screen.dart`
- ligne 17 : `Livré`
- ligne 22 : `Cliqué`
- ligne 51 : `Délivrabilité e-mail`
- ligne 66 : `Impossible de charger les événements e-mail.`
- ligne 77 : `Administration`
- ligne 78 : `Délivrabilité\ne-mail`
- ligne 80 : `Les événements Resend (livraison, rebond, plainte)`
- ligne 81 : `apparaîtront ici.`
- ligne 86 : `Aucun événement`
- ligne 88 : `Configure l’endpoint Resend pour commencer à`
- ligne 89 : `recevoir les accusés de livraison.`
- ligne 99 : `Administration`
- ligne 100 : `Délivrabilité\ne-mail`
- ligne 102 : `${data.total} événement`
- ligne 103 : `} enregistré`
- ligne 144 : `Livrés`

### `features/transmission/legacy_audit_screen.dart`
- ligne 22 : `Acte validé`
- ligne 23 : `Acte refusé`
- ligne 24 : `Acte consulté`
- ligne 25 : `Cercle créé`
- ligne 71 : `Journal exporté en CSV.`
- ligne 77 : `Export impossible.`
- ligne 116 : `Impossible de charger le journal.`
- ligne 127 : `Administration`
- ligne 130 : `Les décisions de validation ou de refus des actes`
- ligne 131 : `apparaîtront ici.`
- ligne 136 : `Aucune décision`
- ligne 137 : `Le journal est vide pour le moment.`
- ligne 150 : `Administration`
- ligne 153 : `${list.length} entrée`
- ligne 154 : `} récente`

### `features/admin/admin_security_screen.dart`
- ligne 54 : `Session expirée`
- ligne 56 : `La session Supabase n’est plus valide. Reconnecte-toi pour`
- ligne 57 : `enrôler la MFA.`
- ligne 92 : `Enrôlement impossible : $error`
- ligne 116 : `Double authentification activée.`
- ligne 153 : `Administration`
- ligne 157 : `Cette page est réservée aux administrateurs.`
- ligne 163 : `Votre compte n’est pas administrateur.`
- ligne 169 : `MFA active. Les décisions d’acte nécessitent un code`
- ligne 170 : `TOTP à chaque session.`
- ligne 199 : `Clé manuelle : ${_secret ??`
- ligne 208 : `Code à 6 chiffres`
- ligne 215 : `Vérifier et activer`
- ligne 267 : `Sécurité admin`

### `features/memories/circle_export_service.dart`
- ligne 53 : `Lecture des albums et souvenirs…`
- ligne 95 : `Souvenir ${i + 1}/${memoryList.length}`
- ligne 106 : `souvenirs/$fileName`
- ligne 149 : `Export de la discussion…`
- ligne 167 : `cercle`
- ligne 170 : `souvenirs`
- ligne 181 : `souvenirs.json`
- ligne 184 : `Création de l’archive ZIP…`
- ligne 187 : `souvenirs-${_safe(circleName)}`
- ligne 212 : `<title>${_escape(circleName)} — Discussion</title>`
- ligne 241 : `exporté le ${exportedAt.day.toString().padLeft(2,`
- ligne 243 : `à ${exportedAt.hour.toString().padLeft(2,`
- ligne 323 : `<footer>Export « La vie qui bouscule » —`
- ligne 362 : `[^\wÀ-ÿ\- ]+`

### `features/notifications/notifications_screen.dart`
- ligne 38 : `notifications`
- ligne 62 : `notifications`
- ligne 98 : `notifications`
- ligne 105 : `Toutes les notifications sont lues.`
- ligne 118 : `notifications`
- ligne 153 : `notifications`
- ligne 249 : `Impossible de charger vos notifications pour le moment.`
- ligne 263 : `Toutes les notifications ont été lues.`
- ligne 264 : `Consultez « Toutes » pour revoir`
- ligne 266 : `Voir toutes`
- ligne 276 : `Les nouveaux messages et invitations`
- ligne 277 : `apparaîtront ici.`
- ligne 408 : `invitation`
- ligne 524 : `à l'instant`

### `features/admin/admin_subscriptions_screen.dart`
- ligne 63 : `Offrir un essai`
- ligne 82 : `Annuler`
- ligne 101 : `Jours et motif obligatoires.`
- ligne 113 : `Abonnement mis à jour.`
- ligne 132 : `Abonnement synchronisé depuis Stripe.`
- ligne 133 : `Aucun abonnement Stripe.`
- ligne 161 : `Aucun événement.`
- ligne 184 : `Administration`
- ligne 190 : `Administration`
- ligne 193 : `Le webhook Stripe reste la source de vérité. Les gestes`
- ligne 194 : `commerciaux sont tracés dans le journal d’audit.`
- ligne 219 : `Aucun abonnement trouvé.`
- ligne 259 : `Offrir un essai`

### `features/documents/document_editor_screen.dart`
- ligne 155 : `Enregistrement impossible.`
- ligne 178 : `Document partagé dans le chat du cercle.`
- ligne 184 : `Partage dans le chat impossible.`
- ligne 196 : `Supprimer le document ?`
- ligne 198 : `: _titleController.text.trim()} » sera définitivement supprimé pour tous les membres du cercle.`
- ligne 203 : `Annuler`
- ligne 211 : `Supprimer`
- ligne 227 : `Suppression impossible.`
- ligne 244 : `Modifier le document`
- ligne 248 : `Partager dans le chat du cercle`
- ligne 254 : `Supprimer le document`
- ligne 272 : `Enregistrer`
- ligne 288 : `Titre du document`

### `features/documents/documents_screen.dart`
- ligne 58 : `Impossible de charger les documents.`
- ligne 72 : `Racontez, écrivez,\nconservez`
- ligne 74 : `Recettes, récits, histoire de famille :`
- ligne 75 : `des textes riches partagés dans ce cercle.`
- ligne 80 : `Aucun document pour l\`
- ligne 82 : `Créez le premier document du cercle avec`
- ligne 83 : `le bouton ci-dessous.`
- ligne 97 : `partagé${list.length > 1 ?`
- ligne 97 : `} par les membres.`
- ligne 136 : `le ${d.day}/${d.month}/${d.year}`
- ligne 178 : `Modifié $_dateLabel`
- ligne 211 : `« ${document.title} » partagé dans le chat du cercle.`
- ligne 218 : `Partage dans le chat impossible.`

### `features/onboarding/onboarding_intro.dart`
- ligne 68 : `VOS CERCLES`
- ligne 69 : `La famille,\nau même endroit`
- ligne 70 : `Créez un cercle par famille, invitez vos proches et partagez`
- ligne 71 : `messages, photos et documents dans un espace privé.`
- ligne 75 : `VOS SOUVENIRS`
- ligne 76 : `Les histoires\nqui restent`
- ligne 77 : `Albums photo, timeline « Notre histoire », favoris et`
- ligne 78 : `commentaires : les souvenirs se rangent et se racontent.`
- ligne 82 : `LA TRANSMISSION`
- ligne 83 : `Des mots\npour demain`
- ligne 84 : `Contacts de confiance, messages différés et kit de continuité`
- ligne 85 : `préparent la transmission, sans jamais la précipiter.`
- ligne 207 : `Bienvenue dans votre espace familial.`

### `features/transmission/legacy_inbox_screen.dart`
- ligne 59 : `Impossible de charger les messages reçus.`
- ligne 207 : `TRANSMISSION`
- ligne 216 : `Des mots\npour vous`
- ligne 227 : `vous attend${count > 1 ?`
- ligne 245 : `$count à découvrir`
- ligne 459 : `vous attend${count > 1 ?`
- ligne 486 : `Ouvrir mes messages reçus`
- ligne 600 : `Déchiffrement impossible.`
- ligne 664 : `Le contenu n’a pas pu être déchiffré.`
- ligne 665 : `La clé de l’auteur est peut-être indisponible.`
- ligne 672 : `Pièces jointes`
- ligne 688 : `Déchiffrer et télécharger`
- ligne 701 : `Fermer`

### `features/admin/admin_moderation_screen.dart`
- ligne 56 : `Supprimer le contenu`
- ligne 58 : `Le contenu sera retiré pour tous les membres.`
- ligne 59 : `L’action reste tracée dans l’audit.`
- ligne 64 : `Annuler`
- ligne 68 : `Supprimer`
- ligne 82 : `Signalement traité.`
- ligne 95 : `Administration`
- ligne 101 : `Administration`
- ligne 115 : `Aucun signalement en attente.`
- ligne 144 : `Aperçu : ${report[`
- ligne 150 : `Signalé par ${report[`
- ligne 163 : `Supprimer`

### `features/family/invitations_screen.dart`
- ligne 61 : `Action impossible. Réessayez.`
- ligne 96 : `Des proches vous\ninvitent`
- ligne 117 : `Impossible de charger vos invitations pour le moment.`
- ligne 126 : `La boîte est vide`
- ligne 128 : `Aucune invitation en attente. Vos proches`
- ligne 129 : `peuvent vous inviter par e-mail à tout moment.`
- ligne 185 : `Propriétaire`
- ligne 187 : `Invité`
- ligne 188 : `Membre`
- ligne 311 : `févr.`
- ligne 317 : `août`
- ligne 321 : `déc.`

### `features/profile/profile_screen.dart`
- ligne 105 : `Enregistrement impossible.`
- ligne 165 : `Votre photo de profil`
- ligne 170 : `Elle sera visible par les membres de vos cercles.`
- ligne 178 : `Prendre une photo`
- ligne 183 : `Choisir dans la galerie`
- ligne 190 : `Supprimer la photo`
- ligne 236 : `Upload avatar impossible : $e`
- ligne 240 : `Envoi de la photo impossible : $e`
- ligne 262 : `Suppression impossible.`
- ligne 280 : `Vous devrez saisir votre adresse e-mail et votre mot de passe`
- ligne 281 : `pour retrouver vos cercles.`
- ligne 286 : `Annuler`

### `features/auth/auth_shell.dart`
- ligne 230 : `Vos échanges restent dans votre cercle familial.`
- ligne 313 : `Les mots qui restent,\nles liens qui tiennent.`
- ligne 326 : `Un espace privé pour partager les nouvelles,`
- ligne 327 : `les photos et les petits riens qui font une famille.`
- ligne 339 : `Entre vous, vraiment`
- ligne 340 : `Chaque cercle reste privé et invite qui il veut.`
- ligne 348 : `Des mots simples`
- ligne 349 : `Messages, photos et vocaux, sans mode d’emploi.`
- ligne 357 : `Les petits riens`
- ligne 358 : `Un souvenir, une nouvelle, un clin d’œil du jour.`
- ligne 365 : `La vie qui bouscule — 2027`

### `features/memories/album_detail_screen.dart`
- ligne 91 : `Ajout impossible : $error`
- ligne 139 : `Album exporté en ZIP.`
- ligne 145 : `Export impossible.`
- ligne 164 : `Retrait impossible.`
- ligne 204 : `Fermer`
- ligne 278 : `Ajouter des médias`
- ligne 291 : `Impossible de charger l’album.`
- ligne 305 : `Ajoutez les photos et vidéos de ce souvenir avec`
- ligne 306 : `le bouton ci-dessous.`
- ligne 307 : `Ajouter des médias`

### `features/messaging/conversations_screen.dart`
- ligne 85 : `Aucune`
- ligne 234 : `Impossible de charger vos discussions pour le moment.`
- ligne 273 : `Aucune discussion pour l’instant`
- ligne 276 : `Ouvrez la discussion d’un cercle depuis`
- ligne 277 : `son détail pour commencer à échanger.`
- ligne 280 : `Voir mes cercles`
- ligne 448 : `Ouvrir la discussion ${conversation.title}`
- ligne 620 : `févr.`
- ligne 621 : `août`
- ligne 621 : `déc.`

### `features/search/global_search_screen.dart`
- ligne 71 : `Souvenir`
- ligne 94 : `Rechercher dans votre famille…`
- ligne 121 : `Retrouver\nun souvenir`
- ligne 123 : `Messages, documents, souvenirs et albums :`
- ligne 124 : `tapez au moins deux lettres pour chercher.`
- ligne 129 : `Que cherchez-vous ?`
- ligne 131 : `Un mot d’un message, un titre de document,`
- ligne 132 : `un récit ou un album.`
- ligne 142 : `Aucun résultat`
- ligne 144 : `Essayez un autre mot ou vérifiez`

### `features/ai/faq_screen.dart`
- ligne 42 : `Demander à l’assistant`
- ligne 59 : `Impossible de charger la FAQ.`
- ligne 76 : `Aide`
- ligne 77 : `Questions\nfréquentes`
- ligne 79 : `La même base alimente l’assistant local. Cherchez`
- ligne 80 : `un mot ou demandez directement à l’IA.`
- ligne 87 : `Chercher dans la FAQ…`
- ligne 105 : `Aucune réponse trouvée. Posez la question à`
- ligne 106 : `l’assistant local : il utilisera la FAQ et vous dira`

### `features/admin/admin_alerts_screen.dart`
- ligne 80 : `Journal exporté en CSV.`
- ligne 93 : `Administration`
- ligne 99 : `Administration`
- ligne 111 : `Actes de décès en attente`
- ligne 117 : `E-mails en échec ou en plainte`
- ligne 139 : `Dernière sauvegarde`
- ligne 148 : `⚠️ Aucune sauvegarde réussie depuis plus de 2 jours.`
- ligne 164 : `Exporter le journal d’audit`

### `features/documents/document_preview_dialog.dart`
- ligne 51 : `Impossible de charger ce document.`
- ligne 102 : `Fermer`
- ligne 149 : `Modifié le ${d.day}/${d.month}/${d.year} à $hh:$mm`
- ligne 205 : `Fermer`
- ligne 223 : `Ce document est encore vide.`
- ligne 239 : `Écouter`
- ligne 243 : `Fermer`
- ligne 261 : `Modifier`

### `features/ai/ai_assistant_screen.dart`
- ligne 78 : `Aucune réponse à écouter.`
- ligne 91 : `Lecture audio impossible.`
- ligne 114 : `Écouter la dernière réponse`
- ligne 142 : `Un assistant\nsans cloud`
- ligne 144 : `Ollama, Whisper et Kokoro tournent sur votre serveur.`
- ligne 145 : `Vos souvenirs ne partent pas chez un fournisseur.`
- ligne 370 : `Ouvrir`

### `features/messaging/messaging_repository.dart`
- ligne 170 : `Discussion`
- ligne 184 : `A partagé un média`
- ligne 185 : `A partagé un document`
- ligne 186 : `Aucun message`
- ligne 495 : `Membre`
- ligne 504 : `A partagé un média`
- ligne 506 : `A partagé un document`

### `features/demo/demo_tools_card.dart`
- ligne 122 : `Démo créée : ${result!.circles} familles,`
- ligne 124 : `${result!.invitations} invitations.`
- ligne 175 : `Préparation…`
- ligne 220 : `Mode démo : ${error.message}`
- ligne 222 : `Mode démo indisponible. Vérifiez que Supabase local est démarré`
- ligne 223 : `et que supabase/seed.sql a été appliqué.`

### `features/search/global_search_repository.dart`
- ligne 58 : `Discussion`
- ligne 83 : `Cercle`
- ligne 100 : `Souvenir`
- ligne 101 : `Souvenir`
- ligne 102 : `Cercle`
- ligne 123 : `Cercle`

### `features/tours/tours_card.dart`
- ligne 28 : `Préférence non enregistrée.`
- ligne 77 : `Visites guidées`
- ligne 81 : `Revoir une page ou désactiver les visites automatiques`
- ligne 98 : `Visites automatiques`
- ligne 100 : `À la première ouverture de chaque page`
- ligne 105 : `Revoir une visite`

### `ui/brand.dart`
- ligne 127 : `La vie qui bouscule`
- ligne 232 : `La vie qui bouscule`
- ligne 255 : `Retour à l’accueil`
- ligne 812 : `Un petit contretemps`
- ligne 833 : `Réessayer`
- ligne 926 : `Retour`

### `features/admin/admin_hub_screen.dart`
- ligne 44 : `Administration`
- ligne 62 : `Compteurs indisponibles pour le moment.`
- ligne 143 : `Membres`
- ligne 144 : `Cercles`
- ligne 146 : `Actes à vérifier`

### `features/ai/tts_button.dart`
- ligne 15 : `Écouter`
- ligne 45 : `Aucun texte lisible.`
- ligne 55 : `Lecture audio impossible.`
- ligne 89 : `Écouter`
- ligne 135 : `Lecture audio impossible.`

### `features/premium/premium_gate.dart`
- ligne 28 : `La consultation reste gratuite. Pour créer des cercles, écrire,`
- ligne 29 : `publier des souvenirs ou préparer la transmission, un abonnement`
- ligne 30 : `Premium est nécessaire.`
- ligne 35 : `Plus tard`
- ligne 39 : `Découvrir Premium`

### `ui/app_shell.dart`
- ligne 66 : `Accueil`
- ligne 72 : `Cercles`
- ligne 78 : `Discussions`
- ligne 84 : `Notifications`
- ligne 90 : `Profil`

### `features/family/family_repository.dart`
- ligne 221 : `Membre`
- ligne 251 : `Membre`
- ligne 310 : `invitations`
- ligne 321 : `invitations`

### `features/transmission/continuity_kit_repository.dart`
- ligne 59 : `id, version, created_at, contact_a_id, contact_b_id,`
- ligne 69 : `version`
- ligne 91 : `version`
- ligne 149 : `Clé de chiffrement invalide`

### `features/auth/signup_screen.dart`
- ligne 56 : `Le mot de passe doit contenir au moins 8 caractères.`
- ligne 247 : `En créant un compte, vous restez maître de qui rejoint`
- ligne 248 : `vos cercles. Aucune publicité, aucun partage extérieur.`

### `features/transmission/legacy_messages_repository.dart`
- ligne 353 : `Un proche`
- ligne 429 : `Membre`
- ligne 431 : `Cercle`

### `features/admin/admin_ui.dart`
- ligne 102 : `Cette section est réservée aux administrateurs.`
- ligne 140 : `Action impossible.`

### `features/documents/quill_pdf.dart`
- ligne 29 : `La vie qui bouscule`
- ligne 30 : `La vie qui bouscule`

### `features/memories/memories_repository.dart`
- ligne 302 : `Membre`
- ligne 449 : `Membre`

### `features/premium/premium_read_only_banner.dart`
- ligne 54 : `Premium permet de créer, publier et transmettre.`
- ligne 62 : `Découvrir`

### `features/transmission/continuity_kit_archive.dart`
- ligne 74 : `version`
- ligne 76 : `XOR des parts A et B (32 octets)`

### `features/documents/quill_markdown.dart`
- ligne 54 : `[Vidéo]($video)`

### `features/transmission/legacy_admin_repository.dart`
- ligne 113 : `Un proche`

### `features/transmission/trusted_contacts_repository.dart`
- ligne 125 : `Un proche`

### `router/app_router.dart`
- ligne 244 : `Discussion`

## Contenus hors code Flutter

- **FAQ** : questions/réponses stockées dans `public.faq_entries`.
- **Notifications** : titres et corps générés par les triggers SQL.
- **E-mails** : objets/corps des fonctions `notify_legacy_email` et modèles.
- **PDF** : métadonnées et libellés générés par `quill_pdf.dart` / kit de continuité.

## Ordre de traitement recommandé

1. Détail de cercle, souvenirs/albums, transmission, Premium.
2. Notifications, recherche, onboarding, écrans d’authentification.
3. Administration secondaire.
4. FAQ, notifications, e-mails et PDF en base.

## Garde-fou

Relancer ce script après chaque lot et viser **0 occurrence** hors exceptions documentées.
