import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'La vie qui bouscule'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navCircles.
  ///
  /// In fr, this message translates to:
  /// **'Cercles'**
  String get navCircles;

  /// No description provided for @navInvitations.
  ///
  /// In fr, this message translates to:
  /// **'Invitations'**
  String get navInvitations;

  /// No description provided for @navInvite.
  ///
  /// In fr, this message translates to:
  /// **'Inviter'**
  String get navInvite;

  /// No description provided for @navDiscussions.
  ///
  /// In fr, this message translates to:
  /// **'Discussions'**
  String get navDiscussions;

  /// No description provided for @navNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @navAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @profileIdentityEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Votre identité'**
  String get profileIdentityEyebrow;

  /// No description provided for @profileIdentityTitle.
  ///
  /// In fr, this message translates to:
  /// **'Comment vous appelle-t-on ?'**
  String get profileIdentityTitle;

  /// No description provided for @profileAccountEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte'**
  String get profileAccountEyebrow;

  /// No description provided for @profileAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Adresse de connexion'**
  String get profileAccountTitle;

  /// No description provided for @profileEmailPrivate.
  ///
  /// In fr, this message translates to:
  /// **'Visible uniquement par vous'**
  String get profileEmailPrivate;

  /// No description provided for @profileLogout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get profileLogout;

  /// No description provided for @profileGroupTransmission.
  ///
  /// In fr, this message translates to:
  /// **'Transmission'**
  String get profileGroupTransmission;

  /// No description provided for @profileGroupTransmissionSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Contacts de confiance, kit et messages pour demain'**
  String get profileGroupTransmissionSubtitle;

  /// No description provided for @profileGroupPreferences.
  ///
  /// In fr, this message translates to:
  /// **'Préférences'**
  String get profileGroupPreferences;

  /// No description provided for @profileGroupPreferencesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Premium, assistant local et visites guidées'**
  String get profileGroupPreferencesSubtitle;

  /// No description provided for @profileGroupAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Administration'**
  String get profileGroupAdmin;

  /// No description provided for @profileGroupAdminSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Actes, sécurité, sauvegarde et journal'**
  String get profileGroupAdminSubtitle;

  /// No description provided for @languageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l’interface'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Le français reste la langue de référence du projet.'**
  String get languageSubtitle;

  /// No description provided for @languageFrench.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageEnglish.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSaved.
  ///
  /// In fr, this message translates to:
  /// **'Langue enregistrée.'**
  String get languageSaved;

  /// No description provided for @loginEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Espace familial'**
  String get loginEyebrow;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retrouvez les vôtres.'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour retrouver vos cercles, vos discussions et les petits riens du quotidien.'**
  String get loginSubtitle;

  /// No description provided for @loginNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ? Créer un compte'**
  String get loginNoAccount;

  /// No description provided for @authEmailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In fr, this message translates to:
  /// **'prenom@exemple.fr'**
  String get authEmailHint;

  /// No description provided for @authPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get authPasswordLabel;

  /// No description provided for @authShowPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer'**
  String get authHidePassword;

  /// No description provided for @loginButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginButton;

  /// No description provided for @loginSecurity.
  ///
  /// In fr, this message translates to:
  /// **'Votre mot de passe est chiffré et ne quitte jamais les serveurs de votre espace familial.'**
  String get loginSecurity;

  /// No description provided for @loginError.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Réessayez.'**
  String get loginError;

  /// No description provided for @loginForgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get loginForgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordBody.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez l’adresse de votre compte. Nous vous enverrons un lien pour choisir un nouveau mot de passe.'**
  String get forgotPasswordBody;

  /// No description provided for @forgotPasswordSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get forgotPasswordSend;

  /// No description provided for @forgotPasswordSent.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe pour cette adresse, un e-mail a été envoyé.'**
  String get forgotPasswordSent;

  /// No description provided for @forgotPasswordInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide.'**
  String get forgotPasswordInvalidEmail;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordIntro.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un nouveau mot de passe pour votre compte.'**
  String get resetPasswordIntro;

  /// No description provided for @resetPasswordNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get resetPasswordNew;

  /// No description provided for @resetPasswordConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get resetPasswordConfirm;

  /// No description provided for @resetPasswordSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le mot de passe'**
  String get resetPasswordSave;

  /// No description provided for @resetPasswordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get resetPasswordMismatch;

  /// No description provided for @resetPasswordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum.'**
  String get resetPasswordTooShort;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe mis à jour. Reconnectez-vous.'**
  String get resetPasswordSuccess;

  /// No description provided for @resetPasswordInvalidLink.
  ///
  /// In fr, this message translates to:
  /// **'Lien invalide ou expiré. Demandez un nouveau lien.'**
  String get resetPasswordInvalidLink;

  /// No description provided for @resetPasswordBackToLogin.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get resetPasswordBackToLogin;

  /// No description provided for @signupEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get signupEyebrow;

  /// No description provided for @signupAlmostThere.
  ///
  /// In fr, this message translates to:
  /// **'Presque là'**
  String get signupAlmostThere;

  /// No description provided for @signupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre la famille'**
  String get signupTitle;

  /// No description provided for @signupTitleCreated.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre boîte mail'**
  String get signupTitleCreated;

  /// No description provided for @signupSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Un espace privé pour vos souvenirs, vos nouvelles et vos mots.'**
  String get signupSubtitle;

  /// No description provided for @signupSubtitleCreated.
  ///
  /// In fr, this message translates to:
  /// **'Un dernier pas pour activer votre espace privé.'**
  String get signupSubtitleCreated;

  /// No description provided for @signupSpam.
  ///
  /// In fr, this message translates to:
  /// **'Pensez à regarder dans vos spams.'**
  String get signupSpam;

  /// No description provided for @signupHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? Se connecter'**
  String get signupHaveAccount;

  /// No description provided for @signupNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre prénom'**
  String get signupNameLabel;

  /// No description provided for @signupNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Camille'**
  String get signupNameHint;

  /// No description provided for @signupPasswordHelper.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum'**
  String get signupPasswordHelper;

  /// No description provided for @signupButton.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get signupButton;

  /// No description provided for @signupError.
  ///
  /// In fr, this message translates to:
  /// **'Inscription impossible. Réessayez.'**
  String get signupError;

  /// No description provided for @signupLinkSent.
  ///
  /// In fr, this message translates to:
  /// **'Un lien vient de partir'**
  String get signupLinkSent;

  /// No description provided for @signupOpenMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez le message envoyé à'**
  String get signupOpenMessage;

  /// No description provided for @signupYourEmail.
  ///
  /// In fr, this message translates to:
  /// **'votre adresse e-mail'**
  String get signupYourEmail;

  /// No description provided for @signupConfirmHelp.
  ///
  /// In fr, this message translates to:
  /// **'Cliquez sur le lien de confirmation pour activer votre compte, puis revenez vous connecter.'**
  String get signupConfirmHelp;

  /// No description provided for @signupBackLogin.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get signupBackLogin;

  /// No description provided for @signupOtherEmail.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser une autre adresse'**
  String get signupOtherEmail;

  /// No description provided for @homeEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Au quotidien'**
  String get homeEyebrow;

  /// No description provided for @homeSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tout votre espace'**
  String get homeSectionTitle;

  /// No description provided for @homeMyCircles.
  ///
  /// In fr, this message translates to:
  /// **'Mes cercles'**
  String get homeMyCircles;

  /// No description provided for @homeCreateFirstCircle.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre premier cercle'**
  String get homeCreateFirstCircle;

  /// No description provided for @homeMyCirclesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Votre espace familial} =1{1 cercle pour rester en lien} other{{count} cercles pour rester en lien}}'**
  String homeMyCirclesSubtitle(num count);

  /// No description provided for @homeDiscussions.
  ///
  /// In fr, this message translates to:
  /// **'Discussions'**
  String get homeDiscussions;

  /// No description provided for @homeDiscussionsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos échanges, vos photos, vos vocaux'**
  String get homeDiscussionsSubtitle;

  /// No description provided for @homeInvitations.
  ///
  /// In fr, this message translates to:
  /// **'Invitations'**
  String get homeInvitations;

  /// No description provided for @homeNoInvitations.
  ///
  /// In fr, this message translates to:
  /// **'Aucune invitation en attente'**
  String get homeNoInvitations;

  /// No description provided for @homeInvitationsPending.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 en attente de votre réponse} other{{count} en attente de votre réponse}}'**
  String homeInvitationsPending(num count);

  /// No description provided for @homeNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeAllUpToDate.
  ///
  /// In fr, this message translates to:
  /// **'Tout est à jour'**
  String get homeAllUpToDate;

  /// No description provided for @homeNewCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 nouveauté} other{{count} nouveautés}}'**
  String homeNewCount(num count);

  /// No description provided for @homeMyProfile.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get homeMyProfile;

  /// No description provided for @homeMyProfileSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom, votre adresse, vos réglages'**
  String get homeMyProfileSubtitle;

  /// No description provided for @homeGoodMorning.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get homeGoodMorning;

  /// No description provided for @homeGoodEvening.
  ///
  /// In fr, this message translates to:
  /// **'Bonsoir'**
  String get homeGoodEvening;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Voici ce qui se passe dans votre famille aujourd’hui.'**
  String get homeHeroSubtitle;

  /// No description provided for @homePrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Un espace rien qu’à vous. Vos cercles sont privés. Personne en dehors des membres invités ne peut lire vos échanges.'**
  String get homePrivacy;

  /// No description provided for @homeCirclesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{0 cercle} =1{1 cercle} other{{count} cercles}}'**
  String homeCirclesCount(num count);

  /// No description provided for @circlesEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Vos familles'**
  String get circlesEyebrow;

  /// No description provided for @circlesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les cercles qui vous rassemblent'**
  String get circlesTitle;

  /// No description provided for @circlesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Chaque cercle est un espace privé pour vos proches. Invitez, discutez, gardez le lien.'**
  String get circlesSubtitle;

  /// No description provided for @circlesNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau cercle'**
  String get circlesNew;

  /// No description provided for @circlesEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre premier cercle vous attend'**
  String get circlesEmptyTitle;

  /// No description provided for @circlesPrivate.
  ///
  /// In fr, this message translates to:
  /// **'Espace privé'**
  String get circlesPrivate;

  /// No description provided for @circlesOwner.
  ///
  /// In fr, this message translates to:
  /// **'Propriétaire'**
  String get circlesOwner;

  /// No description provided for @circlesAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Admin'**
  String get circlesAdmin;

  /// No description provided for @circlesMember.
  ///
  /// In fr, this message translates to:
  /// **'Membre'**
  String get circlesMember;

  /// No description provided for @circlesGuest.
  ///
  /// In fr, this message translates to:
  /// **'Invité'**
  String get circlesGuest;

  /// No description provided for @circlesRename.
  ///
  /// In fr, this message translates to:
  /// **'Renommer'**
  String get circlesRename;

  /// No description provided for @circlesLeave.
  ///
  /// In fr, this message translates to:
  /// **'Quitter le cercle'**
  String get circlesLeave;

  /// No description provided for @circlesDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get circlesDelete;

  /// No description provided for @chatComposerHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez à la famille…'**
  String get chatComposerHint;

  /// No description provided for @chatComposerPrivateHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez un message…'**
  String get chatComposerPrivateHint;

  /// No description provided for @chatFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get chatFilterAll;

  /// No description provided for @chatFilterText.
  ///
  /// In fr, this message translates to:
  /// **'Texte'**
  String get chatFilterText;

  /// No description provided for @chatFilterImages.
  ///
  /// In fr, this message translates to:
  /// **'Images'**
  String get chatFilterImages;

  /// No description provided for @chatFilterVideos.
  ///
  /// In fr, this message translates to:
  /// **'Vidéos'**
  String get chatFilterVideos;

  /// No description provided for @chatFilterAudio.
  ///
  /// In fr, this message translates to:
  /// **'Audio'**
  String get chatFilterAudio;

  /// No description provided for @chatFilterFiles.
  ///
  /// In fr, this message translates to:
  /// **'Fichiers'**
  String get chatFilterFiles;

  /// No description provided for @chatAttachFile.
  ///
  /// In fr, this message translates to:
  /// **'Joindre un fichier'**
  String get chatAttachFile;

  /// No description provided for @chatWriteDocument.
  ///
  /// In fr, this message translates to:
  /// **'Écrire un document'**
  String get chatWriteDocument;

  /// No description provided for @chatVoiceMessage.
  ///
  /// In fr, this message translates to:
  /// **'Message vocal'**
  String get chatVoiceMessage;

  /// No description provided for @chatEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get chatEdit;

  /// No description provided for @chatDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get chatDelete;

  /// No description provided for @chatReport.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get chatReport;

  /// No description provided for @chatReply.
  ///
  /// In fr, this message translates to:
  /// **'Répondre'**
  String get chatReply;

  /// No description provided for @chatSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get chatSend;

  /// No description provided for @chatListen.
  ///
  /// In fr, this message translates to:
  /// **'Écouter ce message'**
  String get chatListen;

  /// No description provided for @albumsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Souvenirs'**
  String get albumsTitle;

  /// No description provided for @albumsNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel album'**
  String get albumsNew;

  /// No description provided for @albumsIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les albums\ndu cercle'**
  String get albumsIntroTitle;

  /// No description provided for @albumsIntroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Photos et vidéos réunies par souvenir. Tout le cercle peut consulter et enrichir les albums.'**
  String get albumsIntroSubtitle;

  /// No description provided for @albumsSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Albums'**
  String get albumsSectionTitle;

  /// No description provided for @albumsAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get albumsAll;

  /// No description provided for @albumsFavorites.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get albumsFavorites;

  /// No description provided for @albumsSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un album…'**
  String get albumsSearchHint;

  /// No description provided for @albumsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun album pour l’instant'**
  String get albumsEmpty;

  /// No description provided for @albumsNoResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucun album trouvé'**
  String get albumsNoResult;

  /// No description provided for @albumsLike.
  ///
  /// In fr, this message translates to:
  /// **'J’aime'**
  String get albumsLike;

  /// No description provided for @albumsComment.
  ///
  /// In fr, this message translates to:
  /// **'Commenter'**
  String get albumsComment;

  /// No description provided for @albumsOurStory.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir Notre histoire'**
  String get albumsOurStory;

  /// No description provided for @albumsExport.
  ///
  /// In fr, this message translates to:
  /// **'Exporter les souvenirs du cercle (ZIP)'**
  String get albumsExport;

  /// No description provided for @storyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notre histoire'**
  String get storyTitle;

  /// No description provided for @storyIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Racontez\nvotre histoire'**
  String get storyIntroTitle;

  /// No description provided for @storyIntroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Récits, anecdotes et souvenirs datés, année après année.'**
  String get storyIntroSubtitle;

  /// No description provided for @storyAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un souvenir'**
  String get storyAdd;

  /// No description provided for @storyAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get storyAll;

  /// No description provided for @storyFavorites.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get storyFavorites;

  /// No description provided for @storySearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un souvenir…'**
  String get storySearchHint;

  /// No description provided for @storyEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun souvenir pour l’instant'**
  String get storyEmpty;

  /// No description provided for @storyNoResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucun souvenir trouvé'**
  String get storyNoResult;

  /// No description provided for @storyComments.
  ///
  /// In fr, this message translates to:
  /// **'Commentaires'**
  String get storyComments;

  /// No description provided for @storySend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get storySend;

  /// No description provided for @documentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Documents'**
  String get documentsTitle;

  /// No description provided for @documentsNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau document'**
  String get documentsNew;

  /// No description provided for @documentsIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Racontez, écrivez,\nconservez'**
  String get documentsIntroTitle;

  /// No description provided for @documentsIntroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les écrits du cercle, en texte riche et partageables dans le chat.'**
  String get documentsIntroSubtitle;

  /// No description provided for @documentsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun document pour l’instant'**
  String get documentsEmpty;

  /// No description provided for @documentsSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les écrits du cercle'**
  String get documentsSectionTitle;

  /// No description provided for @documentsSectionSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 document partagé par les membres.} other{{count} documents partagés par les membres.}}'**
  String documentsSectionSubtitle(num count);

  /// No description provided for @documentsShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager dans le chat du cercle'**
  String get documentsShare;

  /// No description provided for @documentsSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get documentsSave;

  /// No description provided for @documentsDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le document'**
  String get documentsDelete;

  /// No description provided for @transmissionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes mots pour demain'**
  String get transmissionTitle;

  /// No description provided for @transmissionWrite.
  ///
  /// In fr, this message translates to:
  /// **'Écrire'**
  String get transmissionWrite;

  /// No description provided for @transmissionIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Des mots\npour plus tard'**
  String get transmissionIntroTitle;

  /// No description provided for @transmissionIntroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Des messages scellés, remis à une date choisie ou après votre décès.'**
  String get transmissionIntroSubtitle;

  /// No description provided for @transmissionEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun message pour l’instant'**
  String get transmissionEmpty;

  /// No description provided for @transmissionEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre premier message sera chiffré avant d’être conservé, et récupérable sur un autre appareil.'**
  String get transmissionEmptyMessage;

  /// No description provided for @transmissionInbox.
  ///
  /// In fr, this message translates to:
  /// **'Messages reçus'**
  String get transmissionInbox;

  /// No description provided for @transmissionContacts.
  ///
  /// In fr, this message translates to:
  /// **'Contacts de confiance'**
  String get transmissionContacts;

  /// No description provided for @transmissionKit.
  ///
  /// In fr, this message translates to:
  /// **'Kit de continuité'**
  String get transmissionKit;

  /// No description provided for @transmissionComposerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau message'**
  String get transmissionComposerTitle;

  /// No description provided for @transmissionComposerIntro.
  ///
  /// In fr, this message translates to:
  /// **'Un mot\npour demain'**
  String get transmissionComposerIntro;

  /// No description provided for @transmissionComposerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Il sera remis à la date choisie, ou après votre décès. Le texte est chiffré avant d’être conservé.'**
  String get transmissionComposerSubtitle;

  /// No description provided for @transmissionSeal.
  ///
  /// In fr, this message translates to:
  /// **'Sceller'**
  String get transmissionSeal;

  /// No description provided for @transmissionDate.
  ///
  /// In fr, this message translates to:
  /// **'À une date'**
  String get transmissionDate;

  /// No description provided for @transmissionDeath.
  ///
  /// In fr, this message translates to:
  /// **'Au décès'**
  String get transmissionDeath;

  /// No description provided for @transmissionRecipients.
  ///
  /// In fr, this message translates to:
  /// **'Destinataires'**
  String get transmissionRecipients;

  /// No description provided for @commonClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get commonClose;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @premiumTitle.
  ///
  /// In fr, this message translates to:
  /// **'Premium'**
  String get premiumTitle;

  /// No description provided for @premiumSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Un abonnement simple, pour une promesse durable.'**
  String get premiumSubtitle;

  /// No description provided for @premiumActive.
  ///
  /// In fr, this message translates to:
  /// **'Premium actif'**
  String get premiumActive;

  /// No description provided for @premiumTrial.
  ///
  /// In fr, this message translates to:
  /// **'Essai Premium'**
  String get premiumTrial;

  /// No description provided for @premiumManage.
  ///
  /// In fr, this message translates to:
  /// **'Gérer mon abonnement'**
  String get premiumManage;

  /// No description provided for @premiumCancel.
  ///
  /// In fr, this message translates to:
  /// **'Résilier'**
  String get premiumCancel;

  /// No description provided for @premiumStart.
  ///
  /// In fr, this message translates to:
  /// **'Passer Premium'**
  String get premiumStart;

  /// No description provided for @premiumDiscover.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir'**
  String get premiumDiscover;

  /// No description provided for @premiumView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get premiumView;

  /// No description provided for @adminTitle.
  ///
  /// In fr, this message translates to:
  /// **'Administration'**
  String get adminTitle;

  /// No description provided for @adminIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Piloter\nla plateforme'**
  String get adminIntroTitle;

  /// No description provided for @adminIntroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vue d’ensemble et accès aux outils de confiance, d’audit, d’e-mail et de sauvegarde.'**
  String get adminIntroSubtitle;

  /// No description provided for @adminReserved.
  ///
  /// In fr, this message translates to:
  /// **'Cette section est réservée aux administrateurs.'**
  String get adminReserved;

  /// No description provided for @adminMfaRequired.
  ///
  /// In fr, this message translates to:
  /// **'MFA requise : les listes admin restent vides tant que le TOTP n’est pas activé.'**
  String get adminMfaRequired;

  /// No description provided for @adminConfigure.
  ///
  /// In fr, this message translates to:
  /// **'Configurer'**
  String get adminConfigure;

  /// No description provided for @adminUsers.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs'**
  String get adminUsers;

  /// No description provided for @adminUsersSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher, suspendre, rôles et MFA'**
  String get adminUsersSubtitle;

  /// No description provided for @adminSubscriptions.
  ///
  /// In fr, this message translates to:
  /// **'Abonnements'**
  String get adminSubscriptions;

  /// No description provided for @adminSubsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Essais, gestes commerciaux et historique'**
  String get adminSubsSubtitle;

  /// No description provided for @adminModeration.
  ///
  /// In fr, this message translates to:
  /// **'Modération'**
  String get adminModeration;

  /// No description provided for @adminModerationSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Signalements, masquage et suppression'**
  String get adminModerationSubtitle;

  /// No description provided for @adminAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Alertes'**
  String get adminAlerts;

  /// No description provided for @adminAlertsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Actes, e-mails, sauvegardes et export audit'**
  String get adminAlertsSubtitle;

  /// No description provided for @adminDeaths.
  ///
  /// In fr, this message translates to:
  /// **'Actes de décès'**
  String get adminDeaths;

  /// No description provided for @adminDeathsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier, valider ou refuser un acte'**
  String get adminDeathsSubtitle;

  /// No description provided for @adminSecurity.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité et MFA'**
  String get adminSecurity;

  /// No description provided for @adminSecuritySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification administrateur'**
  String get adminSecuritySubtitle;

  /// No description provided for @adminAudit.
  ///
  /// In fr, this message translates to:
  /// **'Journal d’audit'**
  String get adminAudit;

  /// No description provided for @adminAuditSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Consultations et décisions sensibles'**
  String get adminAuditSubtitle;

  /// No description provided for @adminEmails.
  ///
  /// In fr, this message translates to:
  /// **'Surveillance e-mail'**
  String get adminEmails;

  /// No description provided for @adminEmailsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraison, rebonds et plaintes'**
  String get adminEmailsSubtitle;

  /// No description provided for @adminBackup.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde locale'**
  String get adminBackup;

  /// No description provided for @adminBackupSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarder, vérifier et restaurer'**
  String get adminBackupSubtitle;

  /// No description provided for @adminBeta.
  ///
  /// In fr, this message translates to:
  /// **'Beta privée'**
  String get adminBeta;

  /// No description provided for @adminBetaSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Retours, métriques et testeurs'**
  String get adminBetaSubtitle;

  /// No description provided for @adminBetaAccounts.
  ///
  /// In fr, this message translates to:
  /// **'Comptes'**
  String get adminBetaAccounts;

  /// No description provided for @adminBetaBetaAccounts.
  ///
  /// In fr, this message translates to:
  /// **'Comptes beta'**
  String get adminBetaBetaAccounts;

  /// No description provided for @adminBetaCircles.
  ///
  /// In fr, this message translates to:
  /// **'Cercles'**
  String get adminBetaCircles;

  /// No description provided for @adminBetaMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get adminBetaMessages;

  /// No description provided for @adminBetaMemories.
  ///
  /// In fr, this message translates to:
  /// **'Souvenirs'**
  String get adminBetaMemories;

  /// No description provided for @adminBetaMedia.
  ///
  /// In fr, this message translates to:
  /// **'Médias'**
  String get adminBetaMedia;

  /// No description provided for @adminBetaActive7d.
  ///
  /// In fr, this message translates to:
  /// **'Actifs 7 j'**
  String get adminBetaActive7d;

  /// No description provided for @adminBetaFeedbackNew.
  ///
  /// In fr, this message translates to:
  /// **'Retours à lire'**
  String get adminBetaFeedbackNew;

  /// No description provided for @adminBetaNoFeedback.
  ///
  /// In fr, this message translates to:
  /// **'Aucun retour pour le moment.'**
  String get adminBetaNoFeedback;

  /// No description provided for @adminBetaMarkRead.
  ///
  /// In fr, this message translates to:
  /// **'Marquer lu'**
  String get adminBetaMarkRead;

  /// No description provided for @adminBetaMarkDone.
  ///
  /// In fr, this message translates to:
  /// **'Traité'**
  String get adminBetaMarkDone;

  /// No description provided for @betaBadgeTag.
  ///
  /// In fr, this message translates to:
  /// **'BÊTA'**
  String get betaBadgeTag;

  /// No description provided for @betaRibbonTag.
  ///
  /// In fr, this message translates to:
  /// **'BÊTA PRIVÉE'**
  String get betaRibbonTag;

  /// No description provided for @betaRibbonOffer.
  ///
  /// In fr, this message translates to:
  /// **'Espace familial · 180 jours Premium offerts'**
  String get betaRibbonOffer;

  /// No description provided for @betaRibbonOfferShort.
  ///
  /// In fr, this message translates to:
  /// **'Espace familial · 180 j offerts'**
  String get betaRibbonOfferShort;

  /// No description provided for @betaRibbonFeedback.
  ///
  /// In fr, this message translates to:
  /// **'Mon avis'**
  String get betaRibbonFeedback;

  /// No description provided for @betaRibbonFeedbackShort.
  ///
  /// In fr, this message translates to:
  /// **'Avis'**
  String get betaRibbonFeedbackShort;

  /// No description provided for @betaBannerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Beta privée'**
  String get betaBannerTitle;

  /// No description provided for @betaBannerText.
  ///
  /// In fr, this message translates to:
  /// **'Vous testez une version en cours. Votre avis nous aide à l’améliorer.'**
  String get betaBannerText;

  /// No description provided for @betaFeedbackButton.
  ///
  /// In fr, this message translates to:
  /// **'Donner mon avis'**
  String get betaFeedbackButton;

  /// No description provided for @betaFeedbackTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre avis'**
  String get betaFeedbackTitle;

  /// No description provided for @betaFeedbackHint.
  ///
  /// In fr, this message translates to:
  /// **'Un bug, une idée, une impression…'**
  String get betaFeedbackHint;

  /// No description provided for @betaFeedbackCategoryBug.
  ///
  /// In fr, this message translates to:
  /// **'Bug'**
  String get betaFeedbackCategoryBug;

  /// No description provided for @betaFeedbackCategoryIdea.
  ///
  /// In fr, this message translates to:
  /// **'Idée'**
  String get betaFeedbackCategoryIdea;

  /// No description provided for @betaFeedbackCategoryOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get betaFeedbackCategoryOther;

  /// No description provided for @betaFeedbackSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get betaFeedbackSend;

  /// No description provided for @betaFeedbackThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci, votre retour est enregistré.'**
  String get betaFeedbackThanks;

  /// No description provided for @betaFeedbackError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’envoyer le retour.'**
  String get betaFeedbackError;

  /// No description provided for @signupBetaCodeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code d’invitation beta'**
  String get signupBetaCodeLabel;

  /// No description provided for @signupBetaCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Demandez-le à contact@laviequibouscule.fr'**
  String get signupBetaCodeHint;

  /// No description provided for @signupBetaConsent.
  ///
  /// In fr, this message translates to:
  /// **'J’accepte les conditions de la beta et la politique de confidentialité.'**
  String get signupBetaConsent;

  /// No description provided for @signupBetaConsentRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez accepter les conditions de la beta.'**
  String get signupBetaConsentRequired;

  /// No description provided for @faqTitle.
  ///
  /// In fr, this message translates to:
  /// **'FAQ'**
  String get faqTitle;

  /// No description provided for @faqIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Questions\nfréquentes'**
  String get faqIntroTitle;

  /// No description provided for @faqIntroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les réponses sur le projet, les comptes, les cercles, la transmission, Premium et la sécurité.'**
  String get faqIntroSubtitle;

  /// No description provided for @faqSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une question…'**
  String get faqSearchHint;

  /// No description provided for @faqNoResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucune question trouvée.'**
  String get faqNoResult;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsIntroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les nouvelles de vos cercles, au même endroit.'**
  String get notificationsIntroSubtitle;

  /// No description provided for @notificationsMarkAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout lire'**
  String get notificationsMarkAll;

  /// No description provided for @notificationsUnread.
  ///
  /// In fr, this message translates to:
  /// **'Non lues'**
  String get notificationsUnread;

  /// No description provided for @notificationsAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get notificationsAll;

  /// No description provided for @notificationsUpToDate.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes à jour'**
  String get notificationsUpToDate;

  /// No description provided for @notificationsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get notificationsEmpty;

  /// No description provided for @notificationsEmptyUnread.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification non lue'**
  String get notificationsEmptyUnread;

  /// No description provided for @onboardingSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get onboardingStart;

  /// No description provided for @onboardingTitle1.
  ///
  /// In fr, this message translates to:
  /// **'La famille,\nau même endroit'**
  String get onboardingTitle1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In fr, this message translates to:
  /// **'Les histoires\nqui restent'**
  String get onboardingTitle2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In fr, this message translates to:
  /// **'Des mots\npour demain'**
  String get onboardingTitle3;

  /// No description provided for @tourSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get tourNext;

  /// No description provided for @tourPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get tourPrevious;

  /// No description provided for @tourFinish.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get tourFinish;

  /// No description provided for @tourGuided.
  ///
  /// In fr, this message translates to:
  /// **'Visite guidée'**
  String get tourGuided;

  /// No description provided for @demoToolsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Outils de test'**
  String get demoToolsTitle;

  /// No description provided for @demoToolsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Données de démonstration, en local uniquement'**
  String get demoToolsSubtitle;

  /// No description provided for @demoToolsDescription.
  ///
  /// In fr, this message translates to:
  /// **'Active une démonstration commerciale : 7 cercles, trois générations de la famille Martin, un fil émotionnel avec photos et vidéo, des souvenirs datés et un message délivré d’Henri à Emma. « Purger » efface tout.'**
  String get demoToolsDescription;

  /// No description provided for @demoAccountsHint.
  ///
  /// In fr, this message translates to:
  /// **'Deux comptes : Camille (Premium) demo.camille@laviequibouscule.test · Nina (gratuit) demo.nina@laviequibouscule.test — mot de passe Demo1234!'**
  String get demoAccountsHint;

  /// No description provided for @demoCreate.
  ///
  /// In fr, this message translates to:
  /// **'Activer la démo'**
  String get demoCreate;

  /// No description provided for @demoProcessing.
  ///
  /// In fr, this message translates to:
  /// **'Création en cours…'**
  String get demoProcessing;

  /// No description provided for @demoPurge.
  ///
  /// In fr, this message translates to:
  /// **'Purger'**
  String get demoPurge;

  /// No description provided for @demoPurgeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Purger la démonstration ?'**
  String get demoPurgeTitle;

  /// No description provided for @demoPurgeBody.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les familles, messages, documents, médias et notifications de démonstration seront supprimés. Vos propres cercles et données ne sont pas touchés.'**
  String get demoPurgeBody;

  /// No description provided for @demoPurged.
  ///
  /// In fr, this message translates to:
  /// **'Données de démonstration supprimées.'**
  String get demoPurged;

  /// No description provided for @homePrivacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un espace rien qu’à vous'**
  String get homePrivacyTitle;

  /// No description provided for @homePrivacyBody.
  ///
  /// In fr, this message translates to:
  /// **'Vos cercles sont privés. Personne en dehors des membres invités ne peut lire vos échanges.'**
  String get homePrivacyBody;

  /// No description provided for @conversationsEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Vos échanges'**
  String get conversationsEyebrow;

  /// No description provided for @conversationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Discussions'**
  String get conversationsTitle;

  /// No description provided for @conversationsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les conversations de vos cercles et vos échanges privés, réunis au même endroit.'**
  String get conversationsSubtitle;

  /// No description provided for @conversationsSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une discussion…'**
  String get conversationsSearchHint;

  /// No description provided for @notificationsEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Le fil'**
  String get notificationsEyebrow;

  /// No description provided for @notificationsUpToDateShort.
  ///
  /// In fr, this message translates to:
  /// **'À jour'**
  String get notificationsUpToDateShort;

  /// No description provided for @convFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get convFilterAll;

  /// No description provided for @convFilterCircles.
  ///
  /// In fr, this message translates to:
  /// **'Cercles'**
  String get convFilterCircles;

  /// No description provided for @convFilterDirect.
  ///
  /// In fr, this message translates to:
  /// **'Privé'**
  String get convFilterDirect;

  /// No description provided for @convFilterMedia.
  ///
  /// In fr, this message translates to:
  /// **'Avec médias'**
  String get convFilterMedia;

  /// No description provided for @convClearSearch.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get convClearSearch;

  /// No description provided for @profileHeroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre présence rassure, vos mots font du bien. Merci de faire vivre ce cercle.'**
  String get profileHeroSubtitle;

  /// No description provided for @inboxEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Le dernier message'**
  String get inboxEyebrow;

  /// No description provided for @inboxSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les mots qui vous sont confiés arriveront ici.'**
  String get inboxSubtitle;

  /// No description provided for @inboxButton.
  ///
  /// In fr, this message translates to:
  /// **'Voir mes messages reçus'**
  String get inboxButton;

  /// No description provided for @profilePrivacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos données restent les vôtres'**
  String get profilePrivacyTitle;

  /// No description provided for @profilePrivacyBody.
  ///
  /// In fr, this message translates to:
  /// **'Aucune publicité, aucun revendeur. Vos informations servent uniquement à faire vivre vos cercles familiaux.'**
  String get profilePrivacyBody;

  /// No description provided for @brandTagline.
  ///
  /// In fr, this message translates to:
  /// **'Les liens qui tiennent'**
  String get brandTagline;

  /// No description provided for @shellPrivacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Entre vous'**
  String get shellPrivacyTitle;

  /// No description provided for @shellPrivacyBody.
  ///
  /// In fr, this message translates to:
  /// **'Vos cercles restent privés, sans publicité.'**
  String get shellPrivacyBody;

  /// No description provided for @profileDisplayNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom affiché'**
  String get profileDisplayNameLabel;

  /// No description provided for @profileDisplayNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Le prénom que voient vos proches'**
  String get profileDisplayNameHint;

  /// No description provided for @profileSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get profileSave;

  /// No description provided for @profilePrivateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte privé'**
  String get profilePrivateAccount;

  /// No description provided for @profileNameMissing.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un nom à afficher.'**
  String get profileNameMissing;

  /// No description provided for @profileNameUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom est à jour.'**
  String get profileNameUpdated;

  /// No description provided for @profileAvatarUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Photo de profil mise à jour.'**
  String get profileAvatarUpdated;

  /// No description provided for @profileAvatarRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Photo de profil supprimée.'**
  String get profileAvatarRemoved;

  /// No description provided for @profileSignOutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get profileSignOutTitle;

  /// No description provided for @profileSignOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get profileSignOut;

  /// No description provided for @profileNameLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom n’a pas pu être chargé. Vous pouvez le saisir à nouveau.'**
  String get profileNameLoadError;

  /// No description provided for @chatShortHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrire…'**
  String get chatShortHint;

  /// No description provided for @chatAttachTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photo, vidéo ou fichier'**
  String get chatAttachTitle;

  /// No description provided for @chatAttachSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Images, vidéos, audio et documents à joindre'**
  String get chatAttachSubtitle;

  /// No description provided for @chatDocumentAdded.
  ///
  /// In fr, this message translates to:
  /// **'Document ajouté au cercle et partagé dans la discussion.'**
  String get chatDocumentAdded;

  /// No description provided for @chatCaptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Légende (optionnel)'**
  String get chatCaptionLabel;

  /// No description provided for @chatReact.
  ///
  /// In fr, this message translates to:
  /// **'Réagir'**
  String get chatReact;

  /// No description provided for @chatOneReaction.
  ///
  /// In fr, this message translates to:
  /// **'Une seule réaction : en choisir une autre remplacera la vôtre.'**
  String get chatOneReaction;

  /// No description provided for @chatDetails.
  ///
  /// In fr, this message translates to:
  /// **'Précisions'**
  String get chatDetails;

  /// No description provided for @chatMediaJoined.
  ///
  /// In fr, this message translates to:
  /// **'Média joint'**
  String get chatMediaJoined;

  /// No description provided for @chatLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Chargement impossible. Réessayez.'**
  String get chatLoadError;

  /// No description provided for @chatSendError.
  ///
  /// In fr, this message translates to:
  /// **'Envoi impossible. Réessayez.'**
  String get chatSendError;

  /// No description provided for @chatDownloaded.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargé.'**
  String get chatDownloaded;

  /// No description provided for @chatDownloadError.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement impossible.'**
  String get chatDownloadError;

  /// No description provided for @chatReactionError.
  ///
  /// In fr, this message translates to:
  /// **'Réaction impossible.'**
  String get chatReactionError;

  /// No description provided for @contactsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contacts de confiance'**
  String get contactsTitle;

  /// No description provided for @contactsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Deux parts du kit de continuité (A et B).'**
  String get contactsSubtitle;

  /// No description provided for @contactsDesignate.
  ///
  /// In fr, this message translates to:
  /// **'Désigner'**
  String get contactsDesignate;

  /// No description provided for @contactsAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get contactsAccept;

  /// No description provided for @contactsRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get contactsRefuse;

  /// No description provided for @contactsRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get contactsRemove;

  /// No description provided for @chatPrivate.
  ///
  /// In fr, this message translates to:
  /// **'Privé'**
  String get chatPrivate;

  /// No description provided for @chatWrote.
  ///
  /// In fr, this message translates to:
  /// **'Ont écrit'**
  String get chatWrote;

  /// No description provided for @chatMediaCount.
  ///
  /// In fr, this message translates to:
  /// **'Médias'**
  String get chatMediaCount;

  /// No description provided for @chatWriteCircleDocument.
  ///
  /// In fr, this message translates to:
  /// **'Écrire un document du cercle'**
  String get chatWriteCircleDocument;

  /// No description provided for @chatMicDenied.
  ///
  /// In fr, this message translates to:
  /// **'Accès au micro refusé.'**
  String get chatMicDenied;

  /// No description provided for @chatCancelReply.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la réponse'**
  String get chatCancelReply;

  /// No description provided for @chatDownloadPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger la photo'**
  String get chatDownloadPhoto;

  /// No description provided for @chatOpenPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Agrandir la photo'**
  String get chatOpenPhoto;

  /// No description provided for @chatDownloadDocument.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger le document'**
  String get chatDownloadDocument;

  /// No description provided for @chatDownloadAudio.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger l’audio'**
  String get chatDownloadAudio;

  /// No description provided for @chatFullscreenVideo.
  ///
  /// In fr, this message translates to:
  /// **'Lire la vidéo en plein écran'**
  String get chatFullscreenVideo;

  /// No description provided for @chatDownloadVideo.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger la vidéo'**
  String get chatDownloadVideo;

  /// No description provided for @chatCloseVideo.
  ///
  /// In fr, this message translates to:
  /// **'Fermer la vidéo'**
  String get chatCloseVideo;

  /// No description provided for @chatPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Période'**
  String get chatPeriod;

  /// No description provided for @chatNoType.
  ///
  /// In fr, this message translates to:
  /// **'Aucun élément de type « {label} »'**
  String chatNoType(Object label);

  /// No description provided for @chatResetFilter.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser le filtre'**
  String get chatResetFilter;

  /// No description provided for @chatPrivateSpace.
  ///
  /// In fr, this message translates to:
  /// **'Espace privé'**
  String get chatPrivateSpace;

  /// No description provided for @chatReadyTitle.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » est prêt à accueillir vos premières nouvelles.'**
  String chatReadyTitle(Object title);

  /// No description provided for @chatReadySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Un bonjour, une photo, un vocal…'**
  String get chatReadySubtitle;

  /// No description provided for @contactsDesignateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Désigner un contact'**
  String get contactsDesignateTitle;

  /// No description provided for @contactsReplaceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer'**
  String get contactsReplaceTitle;

  /// No description provided for @contactsPartHint.
  ///
  /// In fr, this message translates to:
  /// **'Part {slot} du kit de continuité. La personne devra accepter cette désignation.'**
  String contactsPartHint(Object slot);

  /// No description provided for @contactsExample.
  ///
  /// In fr, this message translates to:
  /// **'Ex. sœur, ami de toujours'**
  String get contactsExample;

  /// No description provided for @contactsDesignated.
  ///
  /// In fr, this message translates to:
  /// **'Contact de confiance désigné.'**
  String get contactsDesignated;

  /// No description provided for @contactsDesignationError.
  ///
  /// In fr, this message translates to:
  /// **'Désignation impossible.'**
  String get contactsDesignationError;

  /// No description provided for @contactsRemoveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce contact ?'**
  String get contactsRemoveTitle;

  /// No description provided for @contactsRemoveBody.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » ne détiendra plus la part {slot}.'**
  String contactsRemoveBody(Object name, Object slot);

  /// No description provided for @contactsAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Accepté'**
  String get contactsAccepted;

  /// No description provided for @contactsDeclined.
  ///
  /// In fr, this message translates to:
  /// **'Refusé'**
  String get contactsDeclined;

  /// No description provided for @contactsAcceptedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes désormais contact de confiance.'**
  String get contactsAcceptedMessage;

  /// No description provided for @contactsDeclinedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Désignation refusée.'**
  String get contactsDeclinedMessage;

  /// No description provided for @contactsResponseError.
  ///
  /// In fr, this message translates to:
  /// **'Réponse impossible.'**
  String get contactsResponseError;

  /// No description provided for @contactsInvitation.
  ///
  /// In fr, this message translates to:
  /// **'{name} vous désigne comme contact de confiance.'**
  String contactsInvitation(Object name);

  /// No description provided for @contactsKitSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Deux parts du kit de continuité (A et B).'**
  String get contactsKitSubtitle;

  /// No description provided for @contactsKitHelp.
  ///
  /// In fr, this message translates to:
  /// **'Ces personnes pourront être sollicitées pour ouvrir le kit de continuité. Elles doivent accepter leur désignation.'**
  String get contactsKitHelp;

  /// No description provided for @circlePrivateUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Discussion privée indisponible.'**
  String get circlePrivateUnavailable;

  /// No description provided for @circleDeleteBody.
  ///
  /// In fr, this message translates to:
  /// **'seront définitivement supprimés. Cette action est irréversible.'**
  String get circleDeleteBody;

  /// No description provided for @circleLeaveBody.
  ///
  /// In fr, this message translates to:
  /// **'de « {name} ». Le propriétaire devra vous réinviter pour revenir.'**
  String circleLeaveBody(Object name);

  /// No description provided for @circleRemoveBody.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » perdra l’accès aux messages, documents et souvenirs.'**
  String circleRemoveBody(Object name);

  /// No description provided for @circleRemoved.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » a été retiré.'**
  String circleRemoved(Object name);

  /// No description provided for @circleInvitationSent.
  ///
  /// In fr, this message translates to:
  /// **'Invitation envoyée à {email}.'**
  String circleInvitationSent(Object email);

  /// No description provided for @circleInvitationError.
  ///
  /// In fr, this message translates to:
  /// **'Invitation impossible. Réessayez.'**
  String get circleInvitationError;

  /// No description provided for @circleMembers.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 membre réuni dans un espace privé.} other{{count} membres réunis dans un espace privé.}}'**
  String circleMembers(num count);

  /// No description provided for @circleAllInOne.
  ///
  /// In fr, this message translates to:
  /// **'Tout le cercle au même endroit'**
  String get circleAllInOne;

  /// No description provided for @circleAlbumsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Albums photo/vidéo et mémoire familiale'**
  String get circleAlbumsSubtitle;

  /// No description provided for @circleDocsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Recettes, récits et histoires partagées'**
  String get circleDocsSubtitle;

  /// No description provided for @circlePrivateChat.
  ///
  /// In fr, this message translates to:
  /// **'Discuter en privé'**
  String get circlePrivateChat;

  /// No description provided for @aiNoAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réponse à écouter.'**
  String get aiNoAnswer;

  /// No description provided for @aiListenLast.
  ///
  /// In fr, this message translates to:
  /// **'Écouter la dernière réponse'**
  String get aiListenLast;

  /// No description provided for @aiTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un assistant sans cloud'**
  String get aiTitle;

  /// No description provided for @aiIntro.
  ///
  /// In fr, this message translates to:
  /// **'Posez une question sur l’organisation de vos souvenirs, la transmission ou la rédaction d’un message. L’assistant ne remplace pas un professionnel de santé ou un juriste.'**
  String get aiIntro;

  /// No description provided for @aiHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrire à l’assistant local…'**
  String get aiHint;

  /// No description provided for @aiChecking.
  ///
  /// In fr, this message translates to:
  /// **'Vérification des services locaux…'**
  String get aiChecking;

  /// No description provided for @aiCheckError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de vérifier l’IA locale.'**
  String get aiCheckError;

  /// No description provided for @aiDisabled.
  ///
  /// In fr, this message translates to:
  /// **'IA locale désactivée. Activez-la dans app_settings (ai_enabled = true) après avoir lancé la stack IA locale (Ollama).'**
  String get aiDisabled;

  /// No description provided for @aiReady.
  ///
  /// In fr, this message translates to:
  /// **'Ollama répond'**
  String get aiReady;

  /// No description provided for @aiWhisperReady.
  ///
  /// In fr, this message translates to:
  /// **'Whisper prêt'**
  String get aiWhisperReady;

  /// No description provided for @aiWhisperMissing.
  ///
  /// In fr, this message translates to:
  /// **'Whisper non configuré'**
  String get aiWhisperMissing;

  /// No description provided for @aiUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Ollama ne répond pas sur le serveur local.'**
  String get aiUnavailable;

  /// No description provided for @aiReadyBadge.
  ///
  /// In fr, this message translates to:
  /// **'Ollama prêt · aucune donnée cloud'**
  String get aiReadyBadge;

  /// No description provided for @aiDisabledBadge.
  ///
  /// In fr, this message translates to:
  /// **'IA locale désactivée'**
  String get aiDisabledBadge;

  /// No description provided for @aiEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'IA locale'**
  String get aiEyebrow;

  /// No description provided for @aiSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ollama, Whisper et Kokoro tournent sur votre serveur. Vos souvenirs ne partent pas chez un fournisseur.'**
  String get aiSubtitle;

  /// No description provided for @contactRelationshipLabel.
  ///
  /// In fr, this message translates to:
  /// **'Lien (facultatif)'**
  String get contactRelationshipLabel;

  /// No description provided for @convTip.
  ///
  /// In fr, this message translates to:
  /// **'Astuce : appuyez longuement sur un message pour y réagir, le modifier ou le supprimer.'**
  String get convTip;

  /// No description provided for @chatRoomTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le salon de la famille'**
  String get chatRoomTitle;

  /// No description provided for @chatRoomSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Un espace rien qu’à vous pour les petites et grandes nouvelles du quotidien.'**
  String get chatRoomSubtitle;

  /// No description provided for @chatStarterHello.
  ///
  /// In fr, this message translates to:
  /// **'Dire bonjour'**
  String get chatStarterHello;

  /// No description provided for @chatStarterPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Une photo'**
  String get chatStarterPhoto;

  /// No description provided for @chatStarterVoice.
  ///
  /// In fr, this message translates to:
  /// **'Un vocal'**
  String get chatStarterVoice;

  /// No description provided for @chatRoomCount.
  ///
  /// In fr, this message translates to:
  /// **'{messages} messages · {people} personnes ont écrit'**
  String chatRoomCount(Object messages, Object people);

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun message pour l’instant'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'C’est calme pour le moment. Les mots qui vous sont destinés apparaîtront ici le jour de leur libération, comme une lettre qui arrive enfin.'**
  String get inboxEmptyMessage;

  /// No description provided for @adminSecurityTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité admin'**
  String get adminSecurityTitle;

  /// No description provided for @adminSecurityIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Double\nauthentification'**
  String get adminSecurityIntroTitle;

  /// No description provided for @adminSecurityIntroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Protégez les décisions de transmission par un code TOTP.'**
  String get adminSecurityIntroSubtitle;

  /// No description provided for @adminSecurityStep1.
  ///
  /// In fr, this message translates to:
  /// **'1. Installez une application d’authentification (Aegis, 1Password, Google Authenticator…).'**
  String get adminSecurityStep1;

  /// No description provided for @adminSecurityGenerate.
  ///
  /// In fr, this message translates to:
  /// **'Générer le QR code'**
  String get adminSecurityGenerate;

  /// No description provided for @adminSecurityWarning.
  ///
  /// In fr, this message translates to:
  /// **'⚠️ Sans MFA, les décisions de validation/refus d’un acte sont bloquées. Gardez un code de secours hors ligne.'**
  String get adminSecurityWarning;

  /// No description provided for @adminDeathReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérification des actes'**
  String get adminDeathReviewTitle;

  /// No description provided for @adminAuditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Journal d’audit'**
  String get adminAuditTitle;

  /// No description provided for @adminBackupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde locale'**
  String get adminBackupTitle;

  /// No description provided for @adminBackupIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarder\net restaurer'**
  String get adminBackupIntroTitle;

  /// No description provided for @adminBackupIntroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Procédure locale pour Postgres et Storage. La production utilise les backups/PITR Supabase.'**
  String get adminBackupIntroSubtitle;

  /// No description provided for @adminAlertsHeaderSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les alertes sont calculées à la demande. Le journal d’audit est append-only et exportable en CSV.'**
  String get adminAlertsHeaderSubtitle;

  /// No description provided for @adminModerationHeaderSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Masquer ou supprimer un contenu, ou classer le signalement. Chaque décision est auditée.'**
  String get adminModerationHeaderSubtitle;

  /// No description provided for @adminMfaError.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification admin requise (TOTP).'**
  String get adminMfaError;

  /// No description provided for @invitationsEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get invitationsEyebrow;

  /// No description provided for @invitationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Des proches vous\ninvitent'**
  String get invitationsTitle;

  /// No description provided for @invitationsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Acceptez une invitation pour rejoindre un cercle et retrouver ses membres.'**
  String get invitationsSubtitle;

  /// No description provided for @invitationsInvitedBy.
  ///
  /// In fr, this message translates to:
  /// **'Invité par {name}'**
  String invitationsInvitedBy(Object name);

  /// No description provided for @invitationsValidUntil.
  ///
  /// In fr, this message translates to:
  /// **'Invitation valable jusqu’au {date}'**
  String invitationsValidUntil(Object date);

  /// No description provided for @invitationsRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get invitationsRefuse;

  /// No description provided for @invitationsJoin.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre le cercle'**
  String get invitationsJoin;

  /// No description provided for @conversationsNoResultTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get conversationsNoResultTitle;

  /// No description provided for @conversationsNoResultMessage.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre mot ou un autre filtre.'**
  String get conversationsNoResultMessage;

  /// No description provided for @inboxCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Des mots pour vous'**
  String get inboxCardTitle;

  /// No description provided for @kitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Kit de continuité'**
  String get kitTitle;

  /// No description provided for @kitNoVersion.
  ///
  /// In fr, this message translates to:
  /// **'Deux parts à remettre aux contacts A et B'**
  String get kitNoVersion;

  /// No description provided for @kitVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version {version} active · générée le {date}'**
  String kitVersion(Object date, Object version);

  /// No description provided for @kitActive.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get kitActive;

  /// No description provided for @kitDescription.
  ///
  /// In fr, this message translates to:
  /// **'Le kit contient deux PDF de parts et une archive chiffrée des messages. Les deux parts sont nécessaires pour reconstituer la clé ; la plateforme ne les conserve pas.'**
  String get kitDescription;

  /// No description provided for @kitNeedContacts.
  ///
  /// In fr, this message translates to:
  /// **'Les deux contacts A et B doivent avoir accepté leur désignation avant de générer le kit.'**
  String get kitNeedContacts;

  /// No description provided for @kitTest.
  ///
  /// In fr, this message translates to:
  /// **'Tester le kit'**
  String get kitTest;

  /// No description provided for @kitGenerate.
  ///
  /// In fr, this message translates to:
  /// **'Générer les deux parts'**
  String get kitGenerate;

  /// No description provided for @kitRegenerate.
  ///
  /// In fr, this message translates to:
  /// **'Régénérer et télécharger'**
  String get kitRegenerate;

  /// No description provided for @profileLegacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes mots pour demain'**
  String get profileLegacyTitle;

  /// No description provided for @profileLegacySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Messages remis à une date choisie ou après votre décès'**
  String get profileLegacySubtitle;

  /// No description provided for @profileOpenMessages.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir mes messages'**
  String get profileOpenMessages;

  /// No description provided for @premiumCardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement actif'**
  String get premiumCardSubtitle;

  /// No description provided for @actionOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir'**
  String get actionOpen;

  /// No description provided for @toursCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Visites guidées'**
  String get toursCardTitle;

  /// No description provided for @toursCardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Revoir une page ou désactiver les visites automatiques'**
  String get toursCardSubtitle;

  /// No description provided for @toursAutoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Visites automatiques'**
  String get toursAutoTitle;

  /// No description provided for @toursAutoSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'À la première ouverture de chaque page'**
  String get toursAutoSubtitle;

  /// No description provided for @toursReview.
  ///
  /// In fr, this message translates to:
  /// **'Revoir une visite'**
  String get toursReview;

  /// No description provided for @adminCardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérification des actes de décès'**
  String get adminCardSubtitle;

  /// No description provided for @adminOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir l’administration'**
  String get adminOpen;

  /// No description provided for @adminSecurityCardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification TOTP'**
  String get adminSecurityCardSubtitle;

  /// No description provided for @adminBackupCardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Postgres + Storage · restauration testable'**
  String get adminBackupCardSubtitle;

  /// No description provided for @chatFamilyDiscussion.
  ///
  /// In fr, this message translates to:
  /// **'Discussion familiale'**
  String get chatFamilyDiscussion;

  /// No description provided for @chatPrivateDiscussion.
  ///
  /// In fr, this message translates to:
  /// **'Discussion privée'**
  String get chatPrivateDiscussion;

  /// No description provided for @chatInfoSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Tous les messages de votre cercle, réunis dans un espace privé et chaleureux.'**
  String get chatInfoSubtitle;

  /// No description provided for @chatInfoHint.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez longuement sur un message pour y réagir, répondre, le modifier ou le supprimer.'**
  String get chatInfoHint;

  /// No description provided for @chatViewDocuments.
  ///
  /// In fr, this message translates to:
  /// **'Voir les documents du cercle'**
  String get chatViewDocuments;

  /// No description provided for @chatSearchInDiscussion.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher dans la discussion'**
  String get chatSearchInDiscussion;

  /// No description provided for @chatSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher dans la discussion…'**
  String get chatSearchHint;

  /// No description provided for @chatInfoTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Infos de la discussion'**
  String get chatInfoTooltip;

  /// No description provided for @chatTypeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Type'**
  String get chatTypeLabel;

  /// No description provided for @chatAuthorLabel.
  ///
  /// In fr, this message translates to:
  /// **'Auteur'**
  String get chatAuthorLabel;

  /// No description provided for @circlesActions.
  ///
  /// In fr, this message translates to:
  /// **'Actions du cercle'**
  String get circlesActions;

  /// No description provided for @circlesOpenDiscussion.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir la discussion'**
  String get circlesOpenDiscussion;

  /// No description provided for @notificationsMarkRead.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme lue'**
  String get notificationsMarkRead;

  /// No description provided for @chatLastMessages.
  ///
  /// In fr, this message translates to:
  /// **'Derniers messages'**
  String get chatLastMessages;

  /// No description provided for @circleInvitationExtended.
  ///
  /// In fr, this message translates to:
  /// **'Invitation relancée jusqu’au {date}.'**
  String circleInvitationExtended(Object date);

  /// No description provided for @circleResendHint.
  ///
  /// In fr, this message translates to:
  /// **'« Renvoyer » prolonge l’invitation de 14 jours.'**
  String get circleResendHint;

  /// No description provided for @circleRoleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Rôle'**
  String get circleRoleLabel;

  /// No description provided for @storyEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Mémoire familiale'**
  String get storyEyebrow;

  /// No description provided for @storyIntroLine.
  ///
  /// In fr, this message translates to:
  /// **'Un récit, une anecdote, un événement : chaque souvenir daté construit la mémoire du cercle.'**
  String get storyIntroLine;

  /// No description provided for @storyEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez le premier récit familial avec le bouton ci-dessous.'**
  String get storyEmptyMessage;

  /// No description provided for @storyNoResultMessage.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre mot, une autre année, ou désactivez le filtre « Favoris ».'**
  String get storyNoResultMessage;

  /// No description provided for @storyAddedBy.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté par {name}'**
  String storyAddedBy(Object name);

  /// No description provided for @storyBeFirst.
  ///
  /// In fr, this message translates to:
  /// **'Soyez le premier à réagir.'**
  String get storyBeFirst;

  /// No description provided for @storyCommentHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrire un commentaire…'**
  String get storyCommentHint;

  /// No description provided for @storyTitleHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Le premier été à Belle-Île'**
  String get storyTitleHint;

  /// No description provided for @storyStoryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Récit (facultatif)'**
  String get storyStoryLabel;

  /// No description provided for @albumsCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get albumsCreate;

  /// No description provided for @albumsCreateError.
  ///
  /// In fr, this message translates to:
  /// **'Création de l’album impossible.'**
  String get albumsCreateError;

  /// No description provided for @albumsExportBody.
  ///
  /// In fr, this message translates to:
  /// **'Tous les albums, photos, vidéos, souvenirs, documents et la discussion du cercle seront réunis dans une archive ZIP.'**
  String get albumsExportBody;

  /// No description provided for @albumsExportProgress.
  ///
  /// In fr, this message translates to:
  /// **'Préparation…'**
  String get albumsExportProgress;

  /// No description provided for @albumsExportDone.
  ///
  /// In fr, this message translates to:
  /// **'Export terminé : {files} fichiers, {size}.'**
  String albumsExportDone(Object files, Object size);

  /// No description provided for @albumsIntroLine.
  ///
  /// In fr, this message translates to:
  /// **'Photos et vidéos réunies par souvenir. Tout le cercle peut consulter et enrichir les albums.'**
  String get albumsIntroLine;

  /// No description provided for @albumsOurStorySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Récits, anecdotes et souvenirs datés'**
  String get albumsOurStorySubtitle;

  /// No description provided for @albumsSectionEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Photos et vidéos'**
  String get albumsSectionEyebrow;

  /// No description provided for @albumsCreateFirst.
  ///
  /// In fr, this message translates to:
  /// **'Créez un album puis ajoutez les photos et vidéos de vos souvenirs.'**
  String get albumsCreateFirst;

  /// No description provided for @albumsTryOther.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre mot ou désactivez le filtre « Favoris ».'**
  String get albumsTryOther;

  /// No description provided for @albumsCreateAlbum.
  ///
  /// In fr, this message translates to:
  /// **'Créer un album'**
  String get albumsCreateAlbum;

  /// No description provided for @albumsMediaCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} média'**
  String albumsMediaCount(Object count);

  /// No description provided for @albumsBeFirst.
  ///
  /// In fr, this message translates to:
  /// **'Soyez le premier à réagir.'**
  String get albumsBeFirst;

  /// No description provided for @albumsCommentHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrire un commentaire…'**
  String get albumsCommentHint;

  /// No description provided for @albumsStorageUsed.
  ///
  /// In fr, this message translates to:
  /// **'{size} utilisés'**
  String albumsStorageUsed(Object size);

  /// No description provided for @contactsRemoveError.
  ///
  /// In fr, this message translates to:
  /// **'Retrait impossible.'**
  String get contactsRemoveError;

  /// No description provided for @contactsDeathReported.
  ///
  /// In fr, this message translates to:
  /// **'Acte déposé pour {name}. Il sera vérifié avant toute libération. {count} message(s) concerné(s).'**
  String contactsDeathReported(Object count, Object name);

  /// No description provided for @contactsDeathReportError.
  ///
  /// In fr, this message translates to:
  /// **'Signalement impossible.'**
  String get contactsDeathReportError;

  /// No description provided for @contactsPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get contactsPending;

  /// No description provided for @premiumCancelTrialTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler l’essai ?'**
  String get premiumCancelTrialTitle;

  /// No description provided for @premiumCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Résilier Premium ?'**
  String get premiumCancelTitle;

  /// No description provided for @premiumCancelTrialBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous gardez l’accès Premium jusqu’au {date}, sans débit. Aucun engagement ne commencera.'**
  String premiumCancelTrialBody(Object date);

  /// No description provided for @premiumCancelBody.
  ///
  /// In fr, this message translates to:
  /// **'Premium reste actif jusqu’au {date}. Aucun nouveau prélèvement ne sera effectué.'**
  String premiumCancelBody(Object date);

  /// No description provided for @premiumCancelTrial.
  ///
  /// In fr, this message translates to:
  /// **'Annuler l’essai'**
  String get premiumCancelTrial;

  /// No description provided for @premiumCancelConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Résilier'**
  String get premiumCancelConfirm;

  /// No description provided for @premiumCanceledNotice.
  ///
  /// In fr, this message translates to:
  /// **'Paiement annulé. Aucun montant n’a été débité.'**
  String get premiumCanceledNotice;

  /// No description provided for @premiumIntroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Tout l’espace familial, la transmission et les souvenirs réunis. 10 € par mois, engagement 12 mois.'**
  String get premiumIntroSubtitle;

  /// No description provided for @premiumStripeNote.
  ///
  /// In fr, this message translates to:
  /// **'Paiement sécurisé par Stripe. En mode test, aucune carte réelle n’est débitée.'**
  String get premiumStripeNote;

  /// No description provided for @premiumTrialLine.
  ///
  /// In fr, this message translates to:
  /// **'15 jours offerts, puis engagement 12 mois à partir de la fin de l’essai.'**
  String get premiumTrialLine;

  /// No description provided for @circlesCreateFirst.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon premier cercle'**
  String get circlesCreateFirst;

  /// No description provided for @circlesEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Réunissez vos proches dans un espace privé, puis invitez-les par e-mail. Tout commence ici.'**
  String get circlesEmptyMessage;

  /// No description provided for @conversationsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune discussion pour l’instant'**
  String get conversationsEmptyTitle;

  /// No description provided for @conversationsEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez la discussion d’un cercle depuis son détail pour commencer à échanger.'**
  String get conversationsEmptyMessage;

  /// No description provided for @conversationsViewCircles.
  ///
  /// In fr, this message translates to:
  /// **'Voir mes cercles'**
  String get conversationsViewCircles;

  /// No description provided for @legacyStatusSealed.
  ///
  /// In fr, this message translates to:
  /// **'Scellé'**
  String get legacyStatusSealed;

  /// No description provided for @legacyStatusScheduled.
  ///
  /// In fr, this message translates to:
  /// **'Programmé'**
  String get legacyStatusScheduled;

  /// No description provided for @legacyStatusReleased.
  ///
  /// In fr, this message translates to:
  /// **'Libéré'**
  String get legacyStatusReleased;

  /// No description provided for @legacyStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulé'**
  String get legacyStatusCancelled;

  /// No description provided for @legacyStatusDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Contesté'**
  String get legacyStatusDisputed;

  /// No description provided for @legacyDecryptError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de déchiffrer ce message. Vérifiez votre connexion.'**
  String get legacyDecryptError;

  /// No description provided for @legacyAttachments.
  ///
  /// In fr, this message translates to:
  /// **'Pièces jointes'**
  String get legacyAttachments;

  /// No description provided for @legacyDecryptDownload.
  ///
  /// In fr, this message translates to:
  /// **'Déchiffrer et télécharger'**
  String get legacyDecryptDownload;

  /// No description provided for @legacyDecryptFailed.
  ///
  /// In fr, this message translates to:
  /// **'Déchiffrement impossible.'**
  String get legacyDecryptFailed;

  /// No description provided for @legacyDownloaded.
  ///
  /// In fr, this message translates to:
  /// **'Déchiffré et téléchargé.'**
  String get legacyDownloaded;

  /// No description provided for @legacyDeleteBody.
  ///
  /// In fr, this message translates to:
  /// **'Le message et ses pièces jointes seront définitivement supprimés.'**
  String get legacyDeleteBody;

  /// No description provided for @legacyCancelBody.
  ///
  /// In fr, this message translates to:
  /// **'Le message ne sera pas remis. Cette action est définitive.'**
  String get legacyCancelBody;

  /// No description provided for @legacyAliveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes en vie ?'**
  String get legacyAliveTitle;

  /// No description provided for @legacyAliveBody.
  ///
  /// In fr, this message translates to:
  /// **'Tous les signalements de décès en cours seront annulés. Vos messages resteront scellés et ne seront pas libérés.'**
  String get legacyAliveBody;

  /// No description provided for @legacyAliveConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Signalement annulé. Vos messages restent scellés.'**
  String get legacyAliveConfirmed;

  /// No description provided for @legacyInboxTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Messages reçus'**
  String get legacyInboxTooltip;

  /// No description provided for @legacyEmptyCta.
  ///
  /// In fr, this message translates to:
  /// **'Écrire un message'**
  String get legacyEmptyCta;

  /// No description provided for @legacyIntroLine.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez aujourd’hui un message qui sera remis à une date choisie, ou après votre décès.'**
  String get legacyIntroLine;

  /// No description provided for @legacyCardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Messages remis à une date choisie ou après votre décès'**
  String get legacyCardSubtitle;

  /// No description provided for @legacyDeathReported.
  ///
  /// In fr, this message translates to:
  /// **'Un décès a été signalé'**
  String get legacyDeathReported;

  /// No description provided for @legacyAlivePrompt.
  ///
  /// In fr, this message translates to:
  /// **'Si vous êtes en vie, confirmez-le sans attendre : vos messages seront libérés après le {date} sans réponse.'**
  String legacyAlivePrompt(Object date);

  /// No description provided for @composerPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'La clé est conservée de façon chiffrée par la plateforme pour permettre la récupération sur un autre appareil. L’équipe s’interdit de lire vos messages ; aucun écran d’administration ne le permet.'**
  String get composerPrivacy;

  /// No description provided for @composerHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez ce que vous voulez transmettre…'**
  String get composerHint;

  /// No description provided for @composerAddMedia.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un média ou un document'**
  String get composerAddMedia;

  /// No description provided for @composerDateBody.
  ///
  /// In fr, this message translates to:
  /// **'Le message sera remis à cette date.'**
  String get composerDateBody;

  /// No description provided for @composerDeathBody.
  ///
  /// In fr, this message translates to:
  /// **'Le message pourra aussi être remis après un décès documenté.'**
  String get composerDeathBody;

  /// No description provided for @composerTitleError.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez un titre et un message.'**
  String get composerTitleError;

  /// No description provided for @composerRecipientError.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins un destinataire.'**
  String get composerRecipientError;

  /// No description provided for @composerSaveError.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement impossible.'**
  String get composerSaveError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
