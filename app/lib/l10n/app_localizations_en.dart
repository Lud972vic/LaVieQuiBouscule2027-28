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

  @override
  String get loginEyebrow => 'Family space';

  @override
  String get loginTitle => 'Find your people again.';

  @override
  String get loginSubtitle =>
      'Sign in to find your circles, your conversations and the little everyday moments.';

  @override
  String get loginNoAccount => 'No account yet? Create one';

  @override
  String get authEmailLabel => 'Email address';

  @override
  String get authEmailHint => 'name@example.com';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginSecurity =>
      'Your password is encrypted and never leaves your family space servers.';

  @override
  String get loginError => 'Unable to sign in. Please try again.';

  @override
  String get signupEyebrow => 'Welcome';

  @override
  String get signupAlmostThere => 'Almost there';

  @override
  String get signupTitle => 'Join the family';

  @override
  String get signupTitleCreated => 'Check your inbox';

  @override
  String get signupSubtitle =>
      'A private space for your memories, news and words.';

  @override
  String get signupSubtitleCreated =>
      'One last step to activate your private space.';

  @override
  String get signupSpam => 'Remember to check your spam folder.';

  @override
  String get signupHaveAccount => 'Already have an account? Sign in';

  @override
  String get signupNameLabel => 'Your first name';

  @override
  String get signupNameHint => 'Camille';

  @override
  String get signupPasswordHelper => 'At least 8 characters';

  @override
  String get signupButton => 'Create my account';

  @override
  String get signupError => 'Unable to sign up. Please try again.';

  @override
  String get signupLinkSent => 'A link has just been sent';

  @override
  String get signupOpenMessage => 'Open the message sent to';

  @override
  String get signupYourEmail => 'your email address';

  @override
  String get signupConfirmHelp =>
      'Click the confirmation link to activate your account, then come back and sign in.';

  @override
  String get signupBackLogin => 'Back to sign in';

  @override
  String get signupOtherEmail => 'Use another address';

  @override
  String get homeEyebrow => 'Everyday';

  @override
  String get homeSectionTitle => 'Your whole space';

  @override
  String get homeMyCircles => 'My circles';

  @override
  String get homeCreateFirstCircle => 'Create your first circle';

  @override
  String homeMyCirclesSubtitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count circles to stay connected',
      one: '1 circle to stay connected',
      zero: 'Your family space',
    );
    return '$_temp0';
  }

  @override
  String get homeDiscussions => 'Chats';

  @override
  String get homeDiscussionsSubtitle =>
      'Your conversations, photos and voice notes';

  @override
  String get homeInvitations => 'Invitations';

  @override
  String get homeNoInvitations => 'No pending invitation';

  @override
  String homeInvitationsPending(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting for your answer',
      one: '1 waiting for your answer',
    );
    return '$_temp0';
  }

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeAllUpToDate => 'Everything is up to date';

  @override
  String homeNewCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new items',
      one: '1 new item',
    );
    return '$_temp0';
  }

  @override
  String get homeMyProfile => 'My profile';

  @override
  String get homeMyProfileSubtitle => 'Your name, address and settings';

  @override
  String get homeGoodMorning => 'Hello';

  @override
  String get homeGoodEvening => 'Good evening';

  @override
  String get homeHeroSubtitle =>
      'Here is what is happening in your family today.';

  @override
  String get homePrivacy =>
      'A space of your own. Your circles are private. Nobody outside invited members can read your conversations.';

  @override
  String homeCirclesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count circles',
      one: '1 circle',
      zero: '0 circle',
    );
    return '$_temp0';
  }

  @override
  String get circlesEyebrow => 'Your families';

  @override
  String get circlesTitle => 'The circles that bring you together';

  @override
  String get circlesSubtitle =>
      'Each circle is a private space for your loved ones. Invite, talk and stay connected.';

  @override
  String get circlesNew => 'New circle';

  @override
  String get circlesEmptyTitle => 'Your first circle is waiting';

  @override
  String get circlesPrivate => 'Private space';

  @override
  String get circlesOwner => 'Owner';

  @override
  String get circlesAdmin => 'Admin';

  @override
  String get circlesMember => 'Member';

  @override
  String get circlesGuest => 'Guest';

  @override
  String get circlesRename => 'Rename';

  @override
  String get circlesLeave => 'Leave circle';

  @override
  String get circlesDelete => 'Delete';

  @override
  String get chatComposerHint => 'Write to the family…';

  @override
  String get chatComposerPrivateHint => 'Write a message…';

  @override
  String get chatFilterAll => 'All';

  @override
  String get chatFilterText => 'Text';

  @override
  String get chatFilterImages => 'Images';

  @override
  String get chatFilterVideos => 'Videos';

  @override
  String get chatFilterAudio => 'Audio';

  @override
  String get chatFilterFiles => 'Files';

  @override
  String get chatAttachFile => 'Attach a file';

  @override
  String get chatWriteDocument => 'Write a document';

  @override
  String get chatVoiceMessage => 'Voice message';

  @override
  String get chatEdit => 'Edit';

  @override
  String get chatDelete => 'Delete';

  @override
  String get chatReport => 'Report';

  @override
  String get chatReply => 'Reply';

  @override
  String get chatSend => 'Send';

  @override
  String get chatListen => 'Listen to this message';
}
