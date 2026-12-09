// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'La vie qui bouscule';

  @override
  String get navHome => 'Accueil';

  @override
  String get navCircles => 'Cercles';

  @override
  String get navDiscussions => 'Discussions';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profil';

  @override
  String get navAdmin => 'Admin';

  @override
  String get profileIdentityEyebrow => 'Votre identité';

  @override
  String get profileIdentityTitle => 'Comment vous appelle-t-on ?';

  @override
  String get profileAccountEyebrow => 'Votre compte';

  @override
  String get profileAccountTitle => 'Adresse de connexion';

  @override
  String get profileEmailPrivate => 'Visible uniquement par vous';

  @override
  String get profileLogout => 'Se déconnecter';

  @override
  String get profileGroupTransmission => 'Transmission';

  @override
  String get profileGroupTransmissionSubtitle =>
      'Contacts de confiance, kit et messages pour demain';

  @override
  String get profileGroupPreferences => 'Préférences';

  @override
  String get profileGroupPreferencesSubtitle =>
      'Premium, assistant local et visites guidées';

  @override
  String get profileGroupAdmin => 'Administration';

  @override
  String get profileGroupAdminSubtitle =>
      'Actes, sécurité, sauvegarde et journal';

  @override
  String get languageTitle => 'Langue de l’interface';

  @override
  String get languageSubtitle =>
      'Le français reste la langue de référence du projet.';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSaved => 'Langue enregistrée.';

  @override
  String get loginEyebrow => 'Espace familial';

  @override
  String get loginTitle => 'Retrouvez les vôtres.';

  @override
  String get loginSubtitle =>
      'Connectez-vous pour retrouver vos cercles, vos discussions et les petits riens du quotidien.';

  @override
  String get loginNoAccount => 'Pas encore de compte ? Créer un compte';

  @override
  String get authEmailLabel => 'Adresse e-mail';

  @override
  String get authEmailHint => 'prenom@exemple.fr';

  @override
  String get authPasswordLabel => 'Mot de passe';

  @override
  String get authShowPassword => 'Afficher le mot de passe';

  @override
  String get authHidePassword => 'Masquer';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get loginSecurity =>
      'Votre mot de passe est chiffré et ne quitte jamais les serveurs de votre espace familial.';

  @override
  String get loginError => 'Connexion impossible. Réessayez.';

  @override
  String get signupEyebrow => 'Bienvenue';

  @override
  String get signupAlmostThere => 'Presque là';

  @override
  String get signupTitle => 'Rejoindre la famille';

  @override
  String get signupTitleCreated => 'Vérifiez votre boîte mail';

  @override
  String get signupSubtitle =>
      'Un espace privé pour vos souvenirs, vos nouvelles et vos mots.';

  @override
  String get signupSubtitleCreated =>
      'Un dernier pas pour activer votre espace privé.';

  @override
  String get signupSpam => 'Pensez à regarder dans vos spams.';

  @override
  String get signupHaveAccount => 'Déjà un compte ? Se connecter';

  @override
  String get signupNameLabel => 'Votre prénom';

  @override
  String get signupNameHint => 'Camille';

  @override
  String get signupPasswordHelper => '8 caractères minimum';

  @override
  String get signupButton => 'Créer mon compte';

  @override
  String get signupError => 'Inscription impossible. Réessayez.';

  @override
  String get signupLinkSent => 'Un lien vient de partir';

  @override
  String get signupOpenMessage => 'Ouvrez le message envoyé à';

  @override
  String get signupYourEmail => 'votre adresse e-mail';

  @override
  String get signupConfirmHelp =>
      'Cliquez sur le lien de confirmation pour activer votre compte, puis revenez vous connecter.';

  @override
  String get signupBackLogin => 'Retour à la connexion';

  @override
  String get signupOtherEmail => 'Utiliser une autre adresse';

  @override
  String get homeEyebrow => 'Au quotidien';

  @override
  String get homeSectionTitle => 'Tout votre espace';

  @override
  String get homeMyCircles => 'Mes cercles';

  @override
  String get homeCreateFirstCircle => 'Créez votre premier cercle';

  @override
  String homeMyCirclesSubtitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cercles pour rester en lien',
      one: '1 cercle pour rester en lien',
      zero: 'Votre espace familial',
    );
    return '$_temp0';
  }

  @override
  String get homeDiscussions => 'Discussions';

  @override
  String get homeDiscussionsSubtitle => 'Vos échanges, vos photos, vos vocaux';

  @override
  String get homeInvitations => 'Invitations';

  @override
  String get homeNoInvitations => 'Aucune invitation en attente';

  @override
  String homeInvitationsPending(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en attente de votre réponse',
      one: '1 en attente de votre réponse',
    );
    return '$_temp0';
  }

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeAllUpToDate => 'Tout est à jour';

  @override
  String homeNewCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveautés',
      one: '1 nouveauté',
    );
    return '$_temp0';
  }

  @override
  String get homeMyProfile => 'Mon profil';

  @override
  String get homeMyProfileSubtitle => 'Votre nom, votre adresse, vos réglages';

  @override
  String get homeGoodMorning => 'Bonjour';

  @override
  String get homeGoodEvening => 'Bonsoir';

  @override
  String get homeHeroSubtitle =>
      'Voici ce qui se passe dans votre famille aujourd’hui.';

  @override
  String get homePrivacy =>
      'Un espace rien qu’à vous. Vos cercles sont privés. Personne en dehors des membres invités ne peut lire vos échanges.';

  @override
  String homeCirclesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cercles',
      one: '1 cercle',
      zero: '0 cercle',
    );
    return '$_temp0';
  }

  @override
  String get circlesEyebrow => 'Vos familles';

  @override
  String get circlesTitle => 'Les cercles qui vous rassemblent';

  @override
  String get circlesSubtitle =>
      'Chaque cercle est un espace privé pour vos proches. Invitez, discutez, gardez le lien.';

  @override
  String get circlesNew => 'Nouveau cercle';

  @override
  String get circlesEmptyTitle => 'Votre premier cercle vous attend';

  @override
  String get circlesPrivate => 'Espace privé';

  @override
  String get circlesOwner => 'Propriétaire';

  @override
  String get circlesAdmin => 'Admin';

  @override
  String get circlesMember => 'Membre';

  @override
  String get circlesGuest => 'Invité';

  @override
  String get circlesRename => 'Renommer';

  @override
  String get circlesLeave => 'Quitter le cercle';

  @override
  String get circlesDelete => 'Supprimer';

  @override
  String get chatComposerHint => 'Écrivez à la famille…';

  @override
  String get chatComposerPrivateHint => 'Écrivez un message…';

  @override
  String get chatFilterAll => 'Tout';

  @override
  String get chatFilterText => 'Texte';

  @override
  String get chatFilterImages => 'Images';

  @override
  String get chatFilterVideos => 'Vidéos';

  @override
  String get chatFilterAudio => 'Audio';

  @override
  String get chatFilterFiles => 'Fichiers';

  @override
  String get chatAttachFile => 'Joindre un fichier';

  @override
  String get chatWriteDocument => 'Écrire un document';

  @override
  String get chatVoiceMessage => 'Message vocal';

  @override
  String get chatEdit => 'Modifier';

  @override
  String get chatDelete => 'Supprimer';

  @override
  String get chatReport => 'Signaler';

  @override
  String get chatReply => 'Répondre';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatListen => 'Écouter ce message';

  @override
  String get albumsTitle => 'Souvenirs';

  @override
  String get albumsNew => 'Nouvel album';

  @override
  String get albumsIntroTitle => 'Les albums\ndu cercle';

  @override
  String get albumsIntroSubtitle =>
      'Photos et vidéos réunies par souvenir. Tout le cercle peut consulter et enrichir les albums.';

  @override
  String get albumsSectionTitle => 'Albums';

  @override
  String get albumsAll => 'Tous';

  @override
  String get albumsFavorites => 'Favoris';

  @override
  String get albumsSearchHint => 'Rechercher un album…';

  @override
  String get albumsEmpty => 'Aucun album pour l’instant';

  @override
  String get albumsNoResult => 'Aucun album trouvé';

  @override
  String get albumsLike => 'J’aime';

  @override
  String get albumsComment => 'Commenter';

  @override
  String get albumsOurStory => 'Ouvrir Notre histoire';

  @override
  String get albumsExport => 'Exporter les souvenirs du cercle (ZIP)';

  @override
  String get storyTitle => 'Notre histoire';

  @override
  String get storyIntroTitle => 'Racontez\nvotre histoire';

  @override
  String get storyIntroSubtitle =>
      'Récits, anecdotes et souvenirs datés, année après année.';

  @override
  String get storyAdd => 'Ajouter un souvenir';

  @override
  String get storyAll => 'Toutes';

  @override
  String get storyFavorites => 'Favoris';

  @override
  String get storySearchHint => 'Rechercher un souvenir…';

  @override
  String get storyEmpty => 'Aucun souvenir pour l’instant';

  @override
  String get storyNoResult => 'Aucun souvenir trouvé';

  @override
  String get storyComments => 'Commentaires';

  @override
  String get storySend => 'Envoyer';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get documentsNew => 'Nouveau document';

  @override
  String get documentsIntroTitle => 'Racontez, écrivez,\nconservez';

  @override
  String get documentsIntroSubtitle =>
      'Les écrits du cercle, en texte riche et partageables dans le chat.';

  @override
  String get documentsEmpty => 'Aucun document pour l’instant';

  @override
  String get documentsSectionTitle => 'Les écrits du cercle';

  @override
  String documentsSectionSubtitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents partagés par les membres.',
      one: '1 document partagé par les membres.',
    );
    return '$_temp0';
  }

  @override
  String get documentsShare => 'Partager dans le chat du cercle';

  @override
  String get documentsSave => 'Enregistrer';

  @override
  String get documentsDelete => 'Supprimer le document';

  @override
  String get transmissionTitle => 'Mes mots pour demain';

  @override
  String get transmissionWrite => 'Écrire';

  @override
  String get transmissionIntroTitle => 'Des mots\npour plus tard';

  @override
  String get transmissionIntroSubtitle =>
      'Des messages scellés, remis à une date choisie ou après votre décès.';

  @override
  String get transmissionEmpty => 'Aucun message pour l’instant';

  @override
  String get transmissionEmptyMessage =>
      'Votre premier message sera chiffré avant d’être conservé, et récupérable sur un autre appareil.';

  @override
  String get transmissionInbox => 'Messages reçus';

  @override
  String get transmissionContacts => 'Contacts de confiance';

  @override
  String get transmissionKit => 'Kit de continuité';

  @override
  String get transmissionComposerTitle => 'Nouveau message';

  @override
  String get transmissionComposerIntro => 'Un mot\npour demain';

  @override
  String get transmissionComposerSubtitle =>
      'Il sera remis à la date choisie, ou après votre décès. Le texte est chiffré avant d’être conservé.';

  @override
  String get transmissionSeal => 'Sceller';

  @override
  String get transmissionDate => 'À une date';

  @override
  String get transmissionDeath => 'Au décès';

  @override
  String get transmissionRecipients => 'Destinataires';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumSubtitle =>
      'Un abonnement simple, pour une promesse durable.';

  @override
  String get premiumActive => 'Premium actif';

  @override
  String get premiumTrial => 'Essai Premium';

  @override
  String get premiumManage => 'Gérer mon abonnement';

  @override
  String get premiumCancel => 'Résilier';

  @override
  String get premiumStart => 'Passer Premium';

  @override
  String get premiumDiscover => 'Découvrir';

  @override
  String get premiumView => 'Voir';

  @override
  String get adminTitle => 'Administration';

  @override
  String get adminIntroTitle => 'Piloter\nla plateforme';

  @override
  String get adminIntroSubtitle =>
      'Vue d’ensemble et accès aux outils de confiance, d’audit, d’e-mail et de sauvegarde.';

  @override
  String get adminReserved => 'Cette section est réservée aux administrateurs.';

  @override
  String get adminMfaRequired =>
      'MFA requise : les listes admin restent vides tant que le TOTP n’est pas activé.';

  @override
  String get adminConfigure => 'Configurer';

  @override
  String get adminUsers => 'Utilisateurs';

  @override
  String get adminUsersSubtitle => 'Rechercher, suspendre, rôles et MFA';

  @override
  String get adminSubscriptions => 'Abonnements';

  @override
  String get adminSubsSubtitle => 'Essais, gestes commerciaux et historique';

  @override
  String get adminModeration => 'Modération';

  @override
  String get adminModerationSubtitle => 'Signalements, masquage et suppression';

  @override
  String get adminAlerts => 'Alertes';

  @override
  String get adminAlertsSubtitle =>
      'Actes, e-mails, sauvegardes et export audit';

  @override
  String get adminDeaths => 'Actes de décès';

  @override
  String get adminDeathsSubtitle => 'Vérifier, valider ou refuser un acte';

  @override
  String get adminSecurity => 'Sécurité et MFA';

  @override
  String get adminSecuritySubtitle => 'Double authentification administrateur';

  @override
  String get adminAudit => 'Journal d’audit';

  @override
  String get adminAuditSubtitle => 'Consultations et décisions sensibles';

  @override
  String get adminEmails => 'Surveillance e-mail';

  @override
  String get adminEmailsSubtitle => 'Livraison, rebonds et plaintes';

  @override
  String get adminBackup => 'Sauvegarde locale';

  @override
  String get adminBackupSubtitle => 'Sauvegarder, vérifier et restaurer';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get faqIntroTitle => 'Questions\nfréquentes';

  @override
  String get faqIntroSubtitle =>
      'Les réponses sur le projet, les comptes, les cercles, la transmission, Premium et la sécurité.';

  @override
  String get faqSearchHint => 'Rechercher une question…';

  @override
  String get faqNoResult => 'Aucune question trouvée.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsIntroSubtitle =>
      'Les nouvelles de vos cercles, au même endroit.';

  @override
  String get notificationsMarkAll => 'Tout lire';

  @override
  String get notificationsUnread => 'Non lues';

  @override
  String get notificationsAll => 'Toutes';

  @override
  String get notificationsUpToDate => 'Vous êtes à jour';

  @override
  String get notificationsEmpty => 'Aucune notification';

  @override
  String get notificationsEmptyUnread => 'Aucune notification non lue';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingStart => 'Commencer';

  @override
  String get onboardingTitle1 => 'La famille,\nau même endroit';

  @override
  String get onboardingTitle2 => 'Les histoires\nqui restent';

  @override
  String get onboardingTitle3 => 'Des mots\npour demain';

  @override
  String get tourSkip => 'Passer';

  @override
  String get tourNext => 'Suivant';

  @override
  String get tourPrevious => 'Précédent';

  @override
  String get tourFinish => 'Terminer';

  @override
  String get tourGuided => 'Visite guidée';

  @override
  String get demoToolsTitle => 'Outils de test';

  @override
  String get demoToolsSubtitle =>
      'Données de démonstration, en local uniquement';

  @override
  String get demoToolsDescription =>
      'Génère 5 familles avec des invités, des messages, des photos, des vidéos, des documents, des réactions et des notifications. « Purger » efface tout et remet l’espace à zéro.';

  @override
  String get demoCreate => 'Créer la démo';

  @override
  String get demoProcessing => 'Traitement…';

  @override
  String get demoPurge => 'Purger';

  @override
  String get demoPurgeTitle => 'Purger la démonstration ?';

  @override
  String get demoPurgeBody =>
      'Toutes les familles, messages, documents, médias et notifications de démonstration seront supprimés. Vos propres cercles et données ne sont pas touchés.';

  @override
  String get demoPurged => 'Données de démonstration supprimées.';
}
