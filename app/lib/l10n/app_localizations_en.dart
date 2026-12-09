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

  @override
  String get albumsTitle => 'Memories';

  @override
  String get albumsNew => 'New album';

  @override
  String get albumsIntroTitle => 'The circle’s\nalbums';

  @override
  String get albumsIntroSubtitle =>
      'Photos and videos gathered by memory. Everyone in the circle can view and enrich the albums.';

  @override
  String get albumsSectionTitle => 'Albums';

  @override
  String get albumsAll => 'All';

  @override
  String get albumsFavorites => 'Favorites';

  @override
  String get albumsSearchHint => 'Search an album…';

  @override
  String get albumsEmpty => 'No album yet';

  @override
  String get albumsNoResult => 'No album found';

  @override
  String get albumsLike => 'Like';

  @override
  String get albumsComment => 'Comment';

  @override
  String get albumsOurStory => 'Open Our story';

  @override
  String get albumsExport => 'Export the circle’s memories (ZIP)';

  @override
  String get storyTitle => 'Our story';

  @override
  String get storyIntroTitle => 'Tell your\nstory';

  @override
  String get storyIntroSubtitle =>
      'Stories, anecdotes and dated memories, year after year.';

  @override
  String get storyAdd => 'Add a memory';

  @override
  String get storyAll => 'All';

  @override
  String get storyFavorites => 'Favorites';

  @override
  String get storySearchHint => 'Search a memory…';

  @override
  String get storyEmpty => 'No memory yet';

  @override
  String get storyNoResult => 'No memory found';

  @override
  String get storyComments => 'Comments';

  @override
  String get storySend => 'Send';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get documentsNew => 'New document';

  @override
  String get documentsIntroTitle => 'Write, tell,\nkeep';

  @override
  String get documentsIntroSubtitle =>
      'The circle’s writings, in rich text and shareable in the chat.';

  @override
  String get documentsEmpty => 'No document yet';

  @override
  String get documentsSectionTitle => 'The circle’s writings';

  @override
  String documentsSectionSubtitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents shared by members.',
      one: '1 document shared by members.',
    );
    return '$_temp0';
  }

  @override
  String get documentsShare => 'Share in the circle chat';

  @override
  String get documentsSave => 'Save';

  @override
  String get documentsDelete => 'Delete document';

  @override
  String get transmissionTitle => 'My words for tomorrow';

  @override
  String get transmissionWrite => 'Write';

  @override
  String get transmissionIntroTitle => 'Words\nfor later';

  @override
  String get transmissionIntroSubtitle =>
      'Sealed messages, delivered on a chosen date or after your death.';

  @override
  String get transmissionEmpty => 'No message yet';

  @override
  String get transmissionEmptyMessage =>
      'Your first message will be encrypted before storage and can be recovered on another device.';

  @override
  String get transmissionInbox => 'Received messages';

  @override
  String get transmissionContacts => 'Trusted contacts';

  @override
  String get transmissionKit => 'Continuity kit';

  @override
  String get transmissionComposerTitle => 'New message';

  @override
  String get transmissionComposerIntro => 'A word\nfor tomorrow';

  @override
  String get transmissionComposerSubtitle =>
      'It will be delivered on the chosen date, or after your death. The text is encrypted before storage.';

  @override
  String get transmissionSeal => 'Seal';

  @override
  String get transmissionDate => 'On a date';

  @override
  String get transmissionDeath => 'On death';

  @override
  String get transmissionRecipients => 'Recipients';

  @override
  String get commonClose => 'Close';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumSubtitle => 'A simple subscription for a lasting promise.';

  @override
  String get premiumActive => 'Premium active';

  @override
  String get premiumTrial => 'Premium trial';

  @override
  String get premiumManage => 'Manage my subscription';

  @override
  String get premiumCancel => 'Cancel';

  @override
  String get premiumStart => 'Go Premium';

  @override
  String get premiumDiscover => 'Discover';

  @override
  String get premiumView => 'View';

  @override
  String get adminTitle => 'Administration';

  @override
  String get adminIntroTitle => 'Run the\nplatform';

  @override
  String get adminIntroSubtitle =>
      'Overview and access to trust, audit, email and backup tools.';

  @override
  String get adminReserved => 'This section is reserved for administrators.';

  @override
  String get adminMfaRequired =>
      'MFA required: admin lists stay empty until TOTP is enabled.';

  @override
  String get adminConfigure => 'Set up';

  @override
  String get adminUsers => 'Users';

  @override
  String get adminUsersSubtitle => 'Search, suspend, roles and MFA';

  @override
  String get adminSubscriptions => 'Subscriptions';

  @override
  String get adminSubsSubtitle => 'Trials, commercial gestures and history';

  @override
  String get adminModeration => 'Moderation';

  @override
  String get adminModerationSubtitle => 'Reports, hiding and deletion';

  @override
  String get adminAlerts => 'Alerts';

  @override
  String get adminAlertsSubtitle =>
      'Certificates, emails, backups and audit export';

  @override
  String get adminDeaths => 'Death certificates';

  @override
  String get adminDeathsSubtitle => 'Review, approve or reject a certificate';

  @override
  String get adminSecurity => 'Security and MFA';

  @override
  String get adminSecuritySubtitle => 'Administrator two-factor authentication';

  @override
  String get adminAudit => 'Audit log';

  @override
  String get adminAuditSubtitle => 'Sensitive views and decisions';

  @override
  String get adminEmails => 'Email monitoring';

  @override
  String get adminEmailsSubtitle => 'Delivery, bounces and complaints';

  @override
  String get adminBackup => 'Local backup';

  @override
  String get adminBackupSubtitle => 'Back up, verify and restore';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get faqIntroTitle => 'Frequently\nasked questions';

  @override
  String get faqIntroSubtitle =>
      'Answers about the project, accounts, circles, transmission, Premium and security.';

  @override
  String get faqSearchHint => 'Search a question…';

  @override
  String get faqNoResult => 'No question found.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsIntroSubtitle =>
      'News from your circles, all in one place.';

  @override
  String get notificationsMarkAll => 'Mark all as read';

  @override
  String get notificationsUnread => 'Unread';

  @override
  String get notificationsAll => 'All';

  @override
  String get notificationsUpToDate => 'You are up to date';

  @override
  String get notificationsEmpty => 'No notification';

  @override
  String get notificationsEmptyUnread => 'No unread notification';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingTitle1 => 'Your family,\nin one place';

  @override
  String get onboardingTitle2 => 'Stories\nthat remain';

  @override
  String get onboardingTitle3 => 'Words\nfor tomorrow';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourNext => 'Next';

  @override
  String get tourPrevious => 'Previous';

  @override
  String get tourFinish => 'Finish';

  @override
  String get tourGuided => 'Guided tour';

  @override
  String get demoToolsTitle => 'Test tools';

  @override
  String get demoToolsSubtitle => 'Demo data, local only';

  @override
  String get demoToolsDescription =>
      'Creates 5 families with guests, messages, photos, videos, documents, reactions and notifications. “Purge” clears everything and resets the space.';

  @override
  String get demoCreate => 'Create demo';

  @override
  String get demoProcessing => 'Working…';

  @override
  String get demoPurge => 'Purge';

  @override
  String get demoPurgeTitle => 'Purge the demo?';

  @override
  String get demoPurgeBody =>
      'All demo families, messages, documents, media and notifications will be deleted. Your own circles and data are not affected.';

  @override
  String get demoPurged => 'Demo data deleted.';
}
