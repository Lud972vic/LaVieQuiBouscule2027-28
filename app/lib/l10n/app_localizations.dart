import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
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
