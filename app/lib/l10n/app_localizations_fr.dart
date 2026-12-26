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
  String get navInvitations => 'Invitations';

  @override
  String get navInvite => 'Inviter';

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
  String get loginForgotPassword => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordTitle => 'Mot de passe oublié';

  @override
  String get forgotPasswordBody =>
      'Saisissez l’adresse de votre compte. Nous vous enverrons un lien pour choisir un nouveau mot de passe.';

  @override
  String get forgotPasswordSend => 'Envoyer le lien';

  @override
  String get forgotPasswordSent =>
      'Si un compte existe pour cette adresse, un e-mail a été envoyé.';

  @override
  String get forgotPasswordInvalidEmail => 'Adresse e-mail invalide.';

  @override
  String get resetPasswordTitle => 'Nouveau mot de passe';

  @override
  String get resetPasswordIntro =>
      'Choisissez un nouveau mot de passe pour votre compte.';

  @override
  String get resetPasswordNew => 'Nouveau mot de passe';

  @override
  String get resetPasswordConfirm => 'Confirmer le mot de passe';

  @override
  String get resetPasswordSave => 'Enregistrer le mot de passe';

  @override
  String get resetPasswordMismatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get resetPasswordTooShort => '8 caractères minimum.';

  @override
  String get resetPasswordSuccess =>
      'Mot de passe mis à jour. Reconnectez-vous.';

  @override
  String get resetPasswordInvalidLink =>
      'Lien invalide ou expiré. Demandez un nouveau lien.';

  @override
  String get resetPasswordBackToLogin => 'Retour à la connexion';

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
  String get adminBeta => 'Beta privée';

  @override
  String get adminBetaSubtitle => 'Retours, métriques et testeurs';

  @override
  String get adminBetaAccounts => 'Comptes';

  @override
  String get adminBetaBetaAccounts => 'Comptes beta';

  @override
  String get adminBetaCircles => 'Cercles';

  @override
  String get adminBetaMessages => 'Messages';

  @override
  String get adminBetaMemories => 'Souvenirs';

  @override
  String get adminBetaMedia => 'Médias';

  @override
  String get adminBetaActive7d => 'Actifs 7 j';

  @override
  String get adminBetaFeedbackNew => 'Retours à lire';

  @override
  String get adminBetaNoFeedback => 'Aucun retour pour le moment.';

  @override
  String get adminBetaMarkRead => 'Marquer lu';

  @override
  String get adminBetaMarkDone => 'Traité';

  @override
  String get betaBadgeTag => 'BÊTA';

  @override
  String get betaRibbonTag => 'BÊTA PRIVÉE';

  @override
  String get betaRibbonOffer => 'Espace familial · 180 jours Premium offerts';

  @override
  String get betaRibbonOfferShort => 'Espace familial · 180 j offerts';

  @override
  String get betaRibbonFeedback => 'Mon avis';

  @override
  String get betaRibbonFeedbackShort => 'Avis';

  @override
  String get betaBannerTitle => 'Beta privée';

  @override
  String get betaBannerText =>
      'Vous testez une version en cours. Votre avis nous aide à l’améliorer.';

  @override
  String get betaFeedbackButton => 'Donner mon avis';

  @override
  String get betaFeedbackTitle => 'Votre avis';

  @override
  String get betaFeedbackHint => 'Un bug, une idée, une impression…';

  @override
  String get betaFeedbackCategoryBug => 'Bug';

  @override
  String get betaFeedbackCategoryIdea => 'Idée';

  @override
  String get betaFeedbackCategoryOther => 'Autre';

  @override
  String get betaFeedbackSend => 'Envoyer';

  @override
  String get betaFeedbackThanks => 'Merci, votre retour est enregistré.';

  @override
  String get betaFeedbackError => 'Impossible d’envoyer le retour.';

  @override
  String get signupBetaCodeLabel => 'Code d’invitation beta';

  @override
  String get signupBetaCodeHint => 'Demandez-le à contact@laviequibouscule.fr';

  @override
  String get signupBetaConsent =>
      'J’accepte les conditions de la beta et la politique de confidentialité.';

  @override
  String get signupBetaConsentRequired =>
      'Veuillez accepter les conditions de la beta.';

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
      'Active une démonstration commerciale : 7 cercles, trois générations de la famille Martin, un fil émotionnel avec photos et vidéo, des souvenirs datés et un message délivré d’Henri à Emma. « Purger » efface tout.';

  @override
  String get demoAccountsHint =>
      'Deux comptes : Camille (Premium) demo.camille@laviequibouscule.test · Nina (gratuit) demo.nina@laviequibouscule.test — mot de passe Demo1234!';

  @override
  String get demoCreate => 'Activer la démo';

  @override
  String get demoProcessing => 'Création en cours…';

  @override
  String get demoPurge => 'Purger';

  @override
  String get demoPurgeTitle => 'Purger la démonstration ?';

  @override
  String get demoPurgeBody =>
      'Toutes les familles, messages, documents, médias et notifications de démonstration seront supprimés. Vos propres cercles et données ne sont pas touchés.';

  @override
  String get demoPurged => 'Données de démonstration supprimées.';

  @override
  String get homePrivacyTitle => 'Un espace rien qu’à vous';

  @override
  String get homePrivacyBody =>
      'Vos cercles sont privés. Personne en dehors des membres invités ne peut lire vos échanges.';

  @override
  String get conversationsEyebrow => 'Vos échanges';

  @override
  String get conversationsTitle => 'Discussions';

  @override
  String get conversationsSubtitle =>
      'Les conversations de vos cercles et vos échanges privés, réunis au même endroit.';

  @override
  String get conversationsSearchHint => 'Rechercher une discussion…';

  @override
  String get notificationsEyebrow => 'Le fil';

  @override
  String get notificationsUpToDateShort => 'À jour';

  @override
  String get convFilterAll => 'Tout';

  @override
  String get convFilterCircles => 'Cercles';

  @override
  String get convFilterDirect => 'Privé';

  @override
  String get convFilterMedia => 'Avec médias';

  @override
  String get convClearSearch => 'Effacer la recherche';

  @override
  String get profileHeroSubtitle =>
      'Votre présence rassure, vos mots font du bien. Merci de faire vivre ce cercle.';

  @override
  String get inboxEyebrow => 'Le dernier message';

  @override
  String get inboxSubtitle => 'Les mots qui vous sont confiés arriveront ici.';

  @override
  String get inboxButton => 'Voir mes messages reçus';

  @override
  String get profilePrivacyTitle => 'Vos données restent les vôtres';

  @override
  String get profilePrivacyBody =>
      'Aucune publicité, aucun revendeur. Vos informations servent uniquement à faire vivre vos cercles familiaux.';

  @override
  String get brandTagline => 'Les liens qui tiennent';

  @override
  String get shellPrivacyTitle => 'Entre vous';

  @override
  String get shellPrivacyBody => 'Vos cercles restent privés, sans publicité.';

  @override
  String get profileDisplayNameLabel => 'Nom affiché';

  @override
  String get profileDisplayNameHint => 'Le prénom que voient vos proches';

  @override
  String get profileSave => 'Enregistrer';

  @override
  String get profilePrivateAccount => 'Compte privé';

  @override
  String get profileNameMissing => 'Choisissez un nom à afficher.';

  @override
  String get profileNameUpdated => 'Votre nom est à jour.';

  @override
  String get profileAvatarUpdated => 'Photo de profil mise à jour.';

  @override
  String get profileAvatarRemoved => 'Photo de profil supprimée.';

  @override
  String get profileSignOutTitle => 'Se déconnecter ?';

  @override
  String get profileSignOut => 'Se déconnecter';

  @override
  String get profileNameLoadError =>
      'Votre nom n’a pas pu être chargé. Vous pouvez le saisir à nouveau.';

  @override
  String get chatShortHint => 'Écrire…';

  @override
  String get chatAttachTitle => 'Photo, vidéo ou fichier';

  @override
  String get chatAttachSubtitle =>
      'Images, vidéos, audio et documents à joindre';

  @override
  String get chatDocumentAdded =>
      'Document ajouté au cercle et partagé dans la discussion.';

  @override
  String get chatCaptionLabel => 'Légende (optionnel)';

  @override
  String get chatReact => 'Réagir';

  @override
  String get chatOneReaction =>
      'Une seule réaction : en choisir une autre remplacera la vôtre.';

  @override
  String get chatDetails => 'Précisions';

  @override
  String get chatMediaJoined => 'Média joint';

  @override
  String get chatLoadError => 'Chargement impossible. Réessayez.';

  @override
  String get chatSendError => 'Envoi impossible. Réessayez.';

  @override
  String get chatDownloaded => 'Téléchargé.';

  @override
  String get chatDownloadError => 'Téléchargement impossible.';

  @override
  String get chatReactionError => 'Réaction impossible.';

  @override
  String get contactsTitle => 'Contacts de confiance';

  @override
  String get contactsSubtitle => 'Deux parts du kit de continuité (A et B).';

  @override
  String get contactsDesignate => 'Désigner';

  @override
  String get contactsAccept => 'Accepter';

  @override
  String get contactsRefuse => 'Refuser';

  @override
  String get contactsRemove => 'Retirer';

  @override
  String get chatPrivate => 'Privé';

  @override
  String get chatWrote => 'Ont écrit';

  @override
  String get chatMediaCount => 'Médias';

  @override
  String get chatWriteCircleDocument => 'Écrire un document du cercle';

  @override
  String get chatMicDenied => 'Accès au micro refusé.';

  @override
  String get chatCancelReply => 'Annuler la réponse';

  @override
  String get chatDownloadPhoto => 'Télécharger la photo';

  @override
  String get chatOpenPhoto => 'Agrandir la photo';

  @override
  String get chatDownloadDocument => 'Télécharger le document';

  @override
  String get chatDownloadAudio => 'Télécharger l’audio';

  @override
  String get chatFullscreenVideo => 'Lire la vidéo en plein écran';

  @override
  String get chatDownloadVideo => 'Télécharger la vidéo';

  @override
  String get chatCloseVideo => 'Fermer la vidéo';

  @override
  String get chatPeriod => 'Période';

  @override
  String chatNoType(Object label) {
    return 'Aucun élément de type « $label »';
  }

  @override
  String get chatResetFilter => 'Réinitialiser le filtre';

  @override
  String get chatPrivateSpace => 'Espace privé';

  @override
  String chatReadyTitle(Object title) {
    return '« $title » est prêt à accueillir vos premières nouvelles.';
  }

  @override
  String get chatReadySubtitle => 'Un bonjour, une photo, un vocal…';

  @override
  String get contactsDesignateTitle => 'Désigner un contact';

  @override
  String get contactsReplaceTitle => 'Remplacer';

  @override
  String contactsPartHint(Object slot) {
    return 'Part $slot du kit de continuité. La personne devra accepter cette désignation.';
  }

  @override
  String get contactsExample => 'Ex. sœur, ami de toujours';

  @override
  String get contactsDesignated => 'Contact de confiance désigné.';

  @override
  String get contactsDesignationError => 'Désignation impossible.';

  @override
  String get contactsRemoveTitle => 'Retirer ce contact ?';

  @override
  String contactsRemoveBody(Object name, Object slot) {
    return '« $name » ne détiendra plus la part $slot.';
  }

  @override
  String get contactsAccepted => 'Accepté';

  @override
  String get contactsDeclined => 'Refusé';

  @override
  String get contactsAcceptedMessage =>
      'Vous êtes désormais contact de confiance.';

  @override
  String get contactsDeclinedMessage => 'Désignation refusée.';

  @override
  String get contactsResponseError => 'Réponse impossible.';

  @override
  String contactsInvitation(Object name) {
    return '$name vous désigne comme contact de confiance.';
  }

  @override
  String get contactsKitSubtitle => 'Deux parts du kit de continuité (A et B).';

  @override
  String get contactsKitHelp =>
      'Ces personnes pourront être sollicitées pour ouvrir le kit de continuité. Elles doivent accepter leur désignation.';

  @override
  String get circlePrivateUnavailable => 'Discussion privée indisponible.';

  @override
  String get circleDeleteBody =>
      'seront définitivement supprimés. Cette action est irréversible.';

  @override
  String circleLeaveBody(Object name) {
    return 'de « $name ». Le propriétaire devra vous réinviter pour revenir.';
  }

  @override
  String circleRemoveBody(Object name) {
    return '« $name » perdra l’accès aux messages, documents et souvenirs.';
  }

  @override
  String circleRemoved(Object name) {
    return '« $name » a été retiré.';
  }

  @override
  String circleInvitationSent(Object email) {
    return 'Invitation envoyée à $email.';
  }

  @override
  String get circleInvitationError => 'Invitation impossible. Réessayez.';

  @override
  String circleMembers(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membres réunis dans un espace privé.',
      one: '1 membre réuni dans un espace privé.',
    );
    return '$_temp0';
  }

  @override
  String get circleAllInOne => 'Tout le cercle au même endroit';

  @override
  String get circleAlbumsSubtitle => 'Albums photo/vidéo et mémoire familiale';

  @override
  String get circleDocsSubtitle => 'Recettes, récits et histoires partagées';

  @override
  String get circlePrivateChat => 'Discuter en privé';

  @override
  String get aiNoAnswer => 'Aucune réponse à écouter.';

  @override
  String get aiListenLast => 'Écouter la dernière réponse';

  @override
  String get aiTitle => 'Un assistant sans cloud';

  @override
  String get aiIntro =>
      'Posez une question sur l’organisation de vos souvenirs, la transmission ou la rédaction d’un message. L’assistant ne remplace pas un professionnel de santé ou un juriste.';

  @override
  String get aiHint => 'Écrire à l’assistant local…';

  @override
  String get aiChecking => 'Vérification des services locaux…';

  @override
  String get aiCheckError => 'Impossible de vérifier l’IA locale.';

  @override
  String get aiDisabled =>
      'IA locale désactivée. Activez-la dans app_settings (ai_enabled = true) après avoir lancé la stack IA locale (Ollama).';

  @override
  String get aiReady => 'Ollama répond';

  @override
  String get aiWhisperReady => 'Whisper prêt';

  @override
  String get aiWhisperMissing => 'Whisper non configuré';

  @override
  String get aiUnavailable => 'Ollama ne répond pas sur le serveur local.';

  @override
  String get aiReadyBadge => 'Ollama prêt · aucune donnée cloud';

  @override
  String get aiDisabledBadge => 'IA locale désactivée';

  @override
  String get aiEyebrow => 'IA locale';

  @override
  String get aiSubtitle =>
      'Ollama, Whisper et Kokoro tournent sur votre serveur. Vos souvenirs ne partent pas chez un fournisseur.';

  @override
  String get contactRelationshipLabel => 'Lien (facultatif)';

  @override
  String get convTip =>
      'Astuce : appuyez longuement sur un message pour y réagir, le modifier ou le supprimer.';

  @override
  String get chatRoomTitle => 'Le salon de la famille';

  @override
  String get chatRoomSubtitle =>
      'Un espace rien qu’à vous pour les petites et grandes nouvelles du quotidien.';

  @override
  String get chatStarterHello => 'Dire bonjour';

  @override
  String get chatStarterPhoto => 'Une photo';

  @override
  String get chatStarterVoice => 'Un vocal';

  @override
  String chatRoomCount(Object messages, Object people) {
    return '$messages messages · $people personnes ont écrit';
  }

  @override
  String get inboxEmptyTitle => 'Aucun message pour l’instant';

  @override
  String get inboxEmptyMessage =>
      'C’est calme pour le moment. Les mots qui vous sont destinés apparaîtront ici le jour de leur libération, comme une lettre qui arrive enfin.';

  @override
  String get adminSecurityTitle => 'Sécurité admin';

  @override
  String get adminSecurityIntroTitle => 'Double\nauthentification';

  @override
  String get adminSecurityIntroSubtitle =>
      'Protégez les décisions de transmission par un code TOTP.';

  @override
  String get adminSecurityStep1 =>
      '1. Installez une application d’authentification (Aegis, 1Password, Google Authenticator…).';

  @override
  String get adminSecurityGenerate => 'Générer le QR code';

  @override
  String get adminSecurityWarning =>
      '⚠️ Sans MFA, les décisions de validation/refus d’un acte sont bloquées. Gardez un code de secours hors ligne.';

  @override
  String get adminDeathReviewTitle => 'Vérification des actes';

  @override
  String get adminAuditTitle => 'Journal d’audit';

  @override
  String get adminBackupTitle => 'Sauvegarde locale';

  @override
  String get adminBackupIntroTitle => 'Sauvegarder\net restaurer';

  @override
  String get adminBackupIntroSubtitle =>
      'Procédure locale pour Postgres et Storage. La production utilise les backups/PITR Supabase.';

  @override
  String get adminAlertsHeaderSubtitle =>
      'Les alertes sont calculées à la demande. Le journal d’audit est append-only et exportable en CSV.';

  @override
  String get adminModerationHeaderSubtitle =>
      'Masquer ou supprimer un contenu, ou classer le signalement. Chaque décision est auditée.';

  @override
  String get adminMfaError => 'Double authentification admin requise (TOTP).';

  @override
  String get invitationsEyebrow => 'En attente';

  @override
  String get invitationsTitle => 'Des proches vous\ninvitent';

  @override
  String get invitationsSubtitle =>
      'Acceptez une invitation pour rejoindre un cercle et retrouver ses membres.';

  @override
  String invitationsInvitedBy(Object name) {
    return 'Invité par $name';
  }

  @override
  String invitationsValidUntil(Object date) {
    return 'Invitation valable jusqu’au $date';
  }

  @override
  String get invitationsRefuse => 'Refuser';

  @override
  String get invitationsJoin => 'Rejoindre le cercle';

  @override
  String get conversationsNoResultTitle => 'Aucun résultat';

  @override
  String get conversationsNoResultMessage =>
      'Essayez un autre mot ou un autre filtre.';

  @override
  String get inboxCardTitle => 'Des mots pour vous';

  @override
  String get kitTitle => 'Kit de continuité';

  @override
  String get kitNoVersion => 'Deux parts à remettre aux contacts A et B';

  @override
  String kitVersion(Object date, Object version) {
    return 'Version $version active · générée le $date';
  }

  @override
  String get kitActive => 'Actif';

  @override
  String get kitDescription =>
      'Le kit contient deux PDF de parts et une archive chiffrée des messages. Les deux parts sont nécessaires pour reconstituer la clé ; la plateforme ne les conserve pas.';

  @override
  String get kitNeedContacts =>
      'Les deux contacts A et B doivent avoir accepté leur désignation avant de générer le kit.';

  @override
  String get kitTest => 'Tester le kit';

  @override
  String get kitGenerate => 'Générer les deux parts';

  @override
  String get kitRegenerate => 'Régénérer et télécharger';

  @override
  String get profileLegacyTitle => 'Mes mots pour demain';

  @override
  String get profileLegacySubtitle =>
      'Messages remis à une date choisie ou après votre décès';

  @override
  String get profileOpenMessages => 'Ouvrir mes messages';

  @override
  String get premiumCardSubtitle => 'Abonnement actif';

  @override
  String get actionOpen => 'Ouvrir';

  @override
  String get toursCardTitle => 'Visites guidées';

  @override
  String get toursCardSubtitle =>
      'Revoir une page ou désactiver les visites automatiques';

  @override
  String get toursAutoTitle => 'Visites automatiques';

  @override
  String get toursAutoSubtitle => 'À la première ouverture de chaque page';

  @override
  String get toursReview => 'Revoir une visite';

  @override
  String get adminCardSubtitle => 'Vérification des actes de décès';

  @override
  String get adminOpen => 'Ouvrir l’administration';

  @override
  String get adminSecurityCardSubtitle => 'Double authentification TOTP';

  @override
  String get adminBackupCardSubtitle =>
      'Postgres + Storage · restauration testable';

  @override
  String get chatFamilyDiscussion => 'Discussion familiale';

  @override
  String get chatPrivateDiscussion => 'Discussion privée';

  @override
  String get chatInfoSubtitle =>
      'Tous les messages de votre cercle, réunis dans un espace privé et chaleureux.';

  @override
  String get chatInfoHint =>
      'Appuyez longuement sur un message pour y réagir, répondre, le modifier ou le supprimer.';

  @override
  String get chatViewDocuments => 'Voir les documents du cercle';

  @override
  String get chatSearchInDiscussion => 'Rechercher dans la discussion';

  @override
  String get chatSearchHint => 'Rechercher dans la discussion…';

  @override
  String get chatInfoTooltip => 'Infos de la discussion';

  @override
  String get chatTypeLabel => 'Type';

  @override
  String get chatAuthorLabel => 'Auteur';

  @override
  String get circlesActions => 'Actions du cercle';

  @override
  String get circlesOpenDiscussion => 'Ouvrir la discussion';

  @override
  String get notificationsMarkRead => 'Marquer comme lue';

  @override
  String get chatLastMessages => 'Derniers messages';

  @override
  String circleInvitationExtended(Object date) {
    return 'Invitation relancée jusqu’au $date.';
  }

  @override
  String get circleResendHint =>
      '« Renvoyer » prolonge l’invitation de 14 jours.';

  @override
  String get circleRoleLabel => 'Rôle';

  @override
  String get storyEyebrow => 'Mémoire familiale';

  @override
  String get storyIntroLine =>
      'Un récit, une anecdote, un événement : chaque souvenir daté construit la mémoire du cercle.';

  @override
  String get storyEmptyMessage =>
      'Ajoutez le premier récit familial avec le bouton ci-dessous.';

  @override
  String get storyNoResultMessage =>
      'Essayez un autre mot, une autre année, ou désactivez le filtre « Favoris ».';

  @override
  String storyAddedBy(Object name) {
    return 'Ajouté par $name';
  }

  @override
  String get storyBeFirst => 'Soyez le premier à réagir.';

  @override
  String get storyCommentHint => 'Écrire un commentaire…';

  @override
  String get storyTitleHint => 'Ex. Le premier été à Belle-Île';

  @override
  String get storyStoryLabel => 'Récit (facultatif)';

  @override
  String get albumsCreate => 'Créer';

  @override
  String get albumsCreateError => 'Création de l’album impossible.';

  @override
  String get albumsExportBody =>
      'Tous les albums, photos, vidéos, souvenirs, documents et la discussion du cercle seront réunis dans une archive ZIP.';

  @override
  String get albumsExportProgress => 'Préparation…';

  @override
  String albumsExportDone(Object files, Object size) {
    return 'Export terminé : $files fichiers, $size.';
  }

  @override
  String get albumsIntroLine =>
      'Photos et vidéos réunies par souvenir. Tout le cercle peut consulter et enrichir les albums.';

  @override
  String get albumsOurStorySubtitle => 'Récits, anecdotes et souvenirs datés';

  @override
  String get albumsSectionEyebrow => 'Photos et vidéos';

  @override
  String get albumsCreateFirst =>
      'Créez un album puis ajoutez les photos et vidéos de vos souvenirs.';

  @override
  String get albumsTryOther =>
      'Essayez un autre mot ou désactivez le filtre « Favoris ».';

  @override
  String get albumsCreateAlbum => 'Créer un album';

  @override
  String albumsMediaCount(Object count) {
    return '$count média';
  }

  @override
  String get albumsBeFirst => 'Soyez le premier à réagir.';

  @override
  String get albumsCommentHint => 'Écrire un commentaire…';

  @override
  String albumsStorageUsed(Object size) {
    return '$size utilisés';
  }

  @override
  String get contactsRemoveError => 'Retrait impossible.';

  @override
  String contactsDeathReported(Object count, Object name) {
    return 'Acte déposé pour $name. Il sera vérifié avant toute libération. $count message(s) concerné(s).';
  }

  @override
  String get contactsDeathReportError => 'Signalement impossible.';

  @override
  String get contactsPending => 'En attente';

  @override
  String get premiumCancelTrialTitle => 'Annuler l’essai ?';

  @override
  String get premiumCancelTitle => 'Résilier Premium ?';

  @override
  String premiumCancelTrialBody(Object date) {
    return 'Vous gardez l’accès Premium jusqu’au $date, sans débit. Aucun engagement ne commencera.';
  }

  @override
  String premiumCancelBody(Object date) {
    return 'Premium reste actif jusqu’au $date. Aucun nouveau prélèvement ne sera effectué.';
  }

  @override
  String get premiumCancelTrial => 'Annuler l’essai';

  @override
  String get premiumCancelConfirm => 'Résilier';

  @override
  String get premiumCanceledNotice =>
      'Paiement annulé. Aucun montant n’a été débité.';

  @override
  String get premiumIntroSubtitle =>
      'Tout l’espace familial, la transmission et les souvenirs réunis. 10 € par mois, engagement 12 mois.';

  @override
  String get premiumStripeNote =>
      'Paiement sécurisé par Stripe. En mode test, aucune carte réelle n’est débitée.';

  @override
  String get premiumTrialLine =>
      '15 jours offerts, puis engagement 12 mois à partir de la fin de l’essai.';

  @override
  String get circlesCreateFirst => 'Créer mon premier cercle';

  @override
  String get circlesEmptyMessage =>
      'Réunissez vos proches dans un espace privé, puis invitez-les par e-mail. Tout commence ici.';

  @override
  String get conversationsEmptyTitle => 'Aucune discussion pour l’instant';

  @override
  String get conversationsEmptyMessage =>
      'Ouvrez la discussion d’un cercle depuis son détail pour commencer à échanger.';

  @override
  String get conversationsViewCircles => 'Voir mes cercles';

  @override
  String get legacyStatusSealed => 'Scellé';

  @override
  String get legacyStatusScheduled => 'Programmé';

  @override
  String get legacyStatusReleased => 'Libéré';

  @override
  String get legacyStatusCancelled => 'Annulé';

  @override
  String get legacyStatusDisputed => 'Contesté';

  @override
  String get legacyDecryptError =>
      'Impossible de déchiffrer ce message. Vérifiez votre connexion.';

  @override
  String get legacyAttachments => 'Pièces jointes';

  @override
  String get legacyDecryptDownload => 'Déchiffrer et télécharger';

  @override
  String get legacyDecryptFailed => 'Déchiffrement impossible.';

  @override
  String get legacyDownloaded => 'Déchiffré et téléchargé.';

  @override
  String get legacyDeleteBody =>
      'Le message et ses pièces jointes seront définitivement supprimés.';

  @override
  String get legacyCancelBody =>
      'Le message ne sera pas remis. Cette action est définitive.';

  @override
  String get legacyAliveTitle => 'Vous êtes en vie ?';

  @override
  String get legacyAliveBody =>
      'Tous les signalements de décès en cours seront annulés. Vos messages resteront scellés et ne seront pas libérés.';

  @override
  String get legacyAliveConfirmed =>
      'Signalement annulé. Vos messages restent scellés.';

  @override
  String get legacyInboxTooltip => 'Messages reçus';

  @override
  String get legacyEmptyCta => 'Écrire un message';

  @override
  String get legacyIntroLine =>
      'Écrivez aujourd’hui un message qui sera remis à une date choisie, ou après votre décès.';

  @override
  String get legacyCardSubtitle =>
      'Messages remis à une date choisie ou après votre décès';

  @override
  String get legacyDeathReported => 'Un décès a été signalé';

  @override
  String legacyAlivePrompt(Object date) {
    return 'Si vous êtes en vie, confirmez-le sans attendre : vos messages seront libérés après le $date sans réponse.';
  }

  @override
  String get composerPrivacy =>
      'La clé est conservée de façon chiffrée par la plateforme pour permettre la récupération sur un autre appareil. L’équipe s’interdit de lire vos messages ; aucun écran d’administration ne le permet.';

  @override
  String get composerHint => 'Écrivez ce que vous voulez transmettre…';

  @override
  String get composerAddMedia => 'Ajouter un média ou un document';

  @override
  String get composerDateBody => 'Le message sera remis à cette date.';

  @override
  String get composerDeathBody =>
      'Le message pourra aussi être remis après un décès documenté.';

  @override
  String get composerTitleError => 'Ajoutez un titre et un message.';

  @override
  String get composerRecipientError => 'Choisissez au moins un destinataire.';

  @override
  String get composerSaveError => 'Enregistrement impossible.';
}
