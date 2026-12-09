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
}
