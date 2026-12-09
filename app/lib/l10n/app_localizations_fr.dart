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
}
