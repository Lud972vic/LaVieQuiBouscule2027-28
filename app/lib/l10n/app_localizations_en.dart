// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'La vie qui bouscule';

  @override
  String get navHome => 'Home';

  @override
  String get navCircles => 'Circles';

  @override
  String get navDiscussions => 'Chats';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profile';

  @override
  String get navAdmin => 'Admin';

  @override
  String get profileIdentityEyebrow => 'Your identity';

  @override
  String get profileIdentityTitle => 'What should we call you?';

  @override
  String get profileAccountEyebrow => 'Your account';

  @override
  String get profileAccountTitle => 'Sign-in address';

  @override
  String get profileEmailPrivate => 'Visible only to you';

  @override
  String get profileLogout => 'Sign out';

  @override
  String get profileGroupTransmission => 'Transmission';

  @override
  String get profileGroupTransmissionSubtitle =>
      'Trusted contacts, continuity kit and messages for tomorrow';

  @override
  String get profileGroupPreferences => 'Preferences';

  @override
  String get profileGroupPreferencesSubtitle =>
      'Premium, local assistant and guided tours';

  @override
  String get profileGroupAdmin => 'Administration';

  @override
  String get profileGroupAdminSubtitle =>
      'Certificates, security, backup and audit';

  @override
  String get languageTitle => 'Interface language';

  @override
  String get languageSubtitle =>
      'French remains the project’s reference language.';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSaved => 'Language saved.';
}
