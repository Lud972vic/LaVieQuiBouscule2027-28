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
  String get navInvitations => 'Invitations';

  @override
  String get navInvite => 'Invite';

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
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordBody =>
      'Enter your account email. We’ll send you a link to choose a new password.';

  @override
  String get forgotPasswordSend => 'Send link';

  @override
  String get forgotPasswordSent =>
      'If an account exists for this address, an email has been sent.';

  @override
  String get forgotPasswordInvalidEmail => 'Invalid email address.';

  @override
  String get resetPasswordTitle => 'New password';

  @override
  String get resetPasswordIntro => 'Choose a new password for your account.';

  @override
  String get resetPasswordNew => 'New password';

  @override
  String get resetPasswordConfirm => 'Confirm password';

  @override
  String get resetPasswordSave => 'Save password';

  @override
  String get resetPasswordMismatch => 'Passwords do not match.';

  @override
  String get resetPasswordTooShort => 'At least 8 characters.';

  @override
  String get resetPasswordSuccess => 'Password updated. Please sign in again.';

  @override
  String get resetPasswordInvalidLink =>
      'Invalid or expired link. Request a new one.';

  @override
  String get resetPasswordBackToLogin => 'Back to sign in';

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
  String get adminBeta => 'Private beta';

  @override
  String get adminBetaSubtitle => 'Feedback, metrics and testers';

  @override
  String get adminBetaAccounts => 'Accounts';

  @override
  String get adminBetaBetaAccounts => 'Beta accounts';

  @override
  String get adminBetaCircles => 'Circles';

  @override
  String get adminBetaMessages => 'Messages';

  @override
  String get adminBetaMemories => 'Memories';

  @override
  String get adminBetaMedia => 'Media';

  @override
  String get adminBetaActive7d => 'Active 7 d';

  @override
  String get adminBetaFeedbackNew => 'Unread feedback';

  @override
  String get adminBetaNoFeedback => 'No feedback yet.';

  @override
  String get adminBetaMarkRead => 'Mark read';

  @override
  String get adminBetaMarkDone => 'Done';

  @override
  String get betaBadgeTag => 'BETA';

  @override
  String get betaRibbonTag => 'PRIVATE BETA';

  @override
  String get betaRibbonOffer => 'Family space · 180 days of Premium included';

  @override
  String get betaRibbonOfferShort => 'Family space · 180 days included';

  @override
  String get betaRibbonFeedback => 'My feedback';

  @override
  String get betaRibbonFeedbackShort => 'Feedback';

  @override
  String get betaBannerTitle => 'Private beta';

  @override
  String get betaBannerText =>
      'You are testing a work in progress. Your feedback helps us improve it.';

  @override
  String get betaFeedbackButton => 'Give feedback';

  @override
  String get betaFeedbackTitle => 'Your feedback';

  @override
  String get betaFeedbackHint => 'A bug, an idea, an impression…';

  @override
  String get betaFeedbackCategoryBug => 'Bug';

  @override
  String get betaFeedbackCategoryIdea => 'Idea';

  @override
  String get betaFeedbackCategoryOther => 'Other';

  @override
  String get betaFeedbackSend => 'Send';

  @override
  String get betaFeedbackThanks => 'Thank you, your feedback is saved.';

  @override
  String get betaFeedbackError => 'Unable to send feedback.';

  @override
  String get signupBetaCodeLabel => 'Beta invitation code';

  @override
  String get signupBetaCodeHint => 'Ask contact@laviequibouscule.fr';

  @override
  String get signupBetaConsent =>
      'I accept the beta terms and the privacy policy.';

  @override
  String get signupBetaConsentRequired => 'Please accept the beta terms.';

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
      'Activates a commercial demo: 7 circles, three generations of the Martin family, an emotional thread with photos and video, dated memories and a delivered message from Henri to Emma. “Purge” clears everything.';

  @override
  String get demoAccountsHint =>
      'Two accounts: Camille (Premium) demo.camille@laviequibouscule.test · Nina (free) demo.nina@laviequibouscule.test — password Demo1234!';

  @override
  String get demoCreate => 'Activate demo';

  @override
  String get demoProcessing => 'Creating…';

  @override
  String get demoPurge => 'Purge';

  @override
  String get demoPurgeTitle => 'Purge the demo?';

  @override
  String get demoPurgeBody =>
      'All demo families, messages, documents, media and notifications will be deleted. Your own circles and data are not affected.';

  @override
  String get demoPurged => 'Demo data deleted.';

  @override
  String get homePrivacyTitle => 'A space of your own';

  @override
  String get homePrivacyBody =>
      'Your circles are private. Nobody outside invited members can read your conversations.';

  @override
  String get conversationsEyebrow => 'Your conversations';

  @override
  String get conversationsTitle => 'Chats';

  @override
  String get conversationsSubtitle =>
      'Your circle conversations and private exchanges, all in one place.';

  @override
  String get conversationsSearchHint => 'Search a conversation…';

  @override
  String get notificationsEyebrow => 'The feed';

  @override
  String get notificationsUpToDateShort => 'Up to date';

  @override
  String get convFilterAll => 'All';

  @override
  String get convFilterCircles => 'Circles';

  @override
  String get convFilterDirect => 'Private';

  @override
  String get convFilterMedia => 'With media';

  @override
  String get convClearSearch => 'Clear search';

  @override
  String get profileHeroSubtitle =>
      'Your presence is reassuring, your words do good. Thank you for keeping this circle alive.';

  @override
  String get inboxEyebrow => 'The latest message';

  @override
  String get inboxSubtitle => 'Words entrusted to you will arrive here.';

  @override
  String get inboxButton => 'View my received messages';

  @override
  String get profilePrivacyTitle => 'Your data stays yours';

  @override
  String get profilePrivacyBody =>
      'No advertising, no resellers. Your information is only used to keep your family circles alive.';

  @override
  String get brandTagline => 'The ties that hold';

  @override
  String get shellPrivacyTitle => 'Between you';

  @override
  String get shellPrivacyBody =>
      'Your circles stay private, with no advertising.';

  @override
  String get profileDisplayNameLabel => 'Display name';

  @override
  String get profileDisplayNameHint => 'The first name your loved ones see';

  @override
  String get profileSave => 'Save';

  @override
  String get profilePrivateAccount => 'Private account';

  @override
  String get profileNameMissing => 'Choose a display name.';

  @override
  String get profileNameUpdated => 'Your name is up to date.';

  @override
  String get profileAvatarUpdated => 'Profile photo updated.';

  @override
  String get profileAvatarRemoved => 'Profile photo removed.';

  @override
  String get profileSignOutTitle => 'Sign out?';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileNameLoadError =>
      'Your name could not be loaded. You can enter it again.';

  @override
  String get chatShortHint => 'Write…';

  @override
  String get chatAttachTitle => 'Photo, video or file';

  @override
  String get chatAttachSubtitle =>
      'Images, videos, audio and documents to attach';

  @override
  String get chatDocumentAdded =>
      'Document added to the circle and shared in the conversation.';

  @override
  String get chatCaptionLabel => 'Caption (optional)';

  @override
  String get chatReact => 'React';

  @override
  String get chatOneReaction =>
      'One reaction only: choosing another replaces yours.';

  @override
  String get chatDetails => 'Details';

  @override
  String get chatMediaJoined => 'Media attached';

  @override
  String get chatLoadError => 'Unable to load. Please try again.';

  @override
  String get chatSendError => 'Unable to send. Please try again.';

  @override
  String get chatDownloaded => 'Downloaded.';

  @override
  String get chatDownloadError => 'Download failed.';

  @override
  String get chatReactionError => 'Unable to react.';

  @override
  String get contactsTitle => 'Trusted contacts';

  @override
  String get contactsSubtitle => 'Two shares of the continuity kit (A and B).';

  @override
  String get contactsDesignate => 'Designate';

  @override
  String get contactsAccept => 'Accept';

  @override
  String get contactsRefuse => 'Decline';

  @override
  String get contactsRemove => 'Remove';

  @override
  String get chatPrivate => 'Private';

  @override
  String get chatWrote => 'Wrote';

  @override
  String get chatMediaCount => 'Media';

  @override
  String get chatWriteCircleDocument => 'Write a circle document';

  @override
  String get chatMicDenied => 'Microphone access denied.';

  @override
  String get chatCancelReply => 'Cancel reply';

  @override
  String get chatDownloadPhoto => 'Download photo';

  @override
  String get chatOpenPhoto => 'Open photo';

  @override
  String get chatDownloadDocument => 'Download document';

  @override
  String get chatDownloadAudio => 'Download audio';

  @override
  String get chatFullscreenVideo => 'Play video fullscreen';

  @override
  String get chatDownloadVideo => 'Download video';

  @override
  String get chatCloseVideo => 'Close video';

  @override
  String get chatPeriod => 'Period';

  @override
  String chatNoType(Object label) {
    return 'No “$label” item';
  }

  @override
  String get chatResetFilter => 'Reset filter';

  @override
  String get chatPrivateSpace => 'Private space';

  @override
  String chatReadyTitle(Object title) {
    return '“$title” is ready for your first news.';
  }

  @override
  String get chatReadySubtitle => 'A hello, a photo, a voice note…';

  @override
  String get contactsDesignateTitle => 'Designate a contact';

  @override
  String get contactsReplaceTitle => 'Replace';

  @override
  String contactsPartHint(Object slot) {
    return 'Share $slot of the continuity kit. The person must accept this designation.';
  }

  @override
  String get contactsExample => 'E.g. sister, lifelong friend';

  @override
  String get contactsDesignated => 'Trusted contact designated.';

  @override
  String get contactsDesignationError => 'Unable to designate.';

  @override
  String get contactsRemoveTitle => 'Remove this contact?';

  @override
  String contactsRemoveBody(Object name, Object slot) {
    return '“$name” will no longer hold share $slot.';
  }

  @override
  String get contactsAccepted => 'Accepted';

  @override
  String get contactsDeclined => 'Declined';

  @override
  String get contactsAcceptedMessage => 'You are now a trusted contact.';

  @override
  String get contactsDeclinedMessage => 'Designation declined.';

  @override
  String get contactsResponseError => 'Unable to respond.';

  @override
  String contactsInvitation(Object name) {
    return '$name is designating you as a trusted contact.';
  }

  @override
  String get contactsKitSubtitle =>
      'Two shares of the continuity kit (A and B).';

  @override
  String get contactsKitHelp =>
      'These people may be asked to open the continuity kit. They must accept their designation.';

  @override
  String get circlePrivateUnavailable => 'Private conversation unavailable.';

  @override
  String get circleDeleteBody =>
      'will be permanently deleted. This action cannot be undone.';

  @override
  String circleLeaveBody(Object name) {
    return 'from “$name”. The owner will need to invite you back.';
  }

  @override
  String circleRemoveBody(Object name) {
    return '“$name” will lose access to messages, documents and memories.';
  }

  @override
  String circleRemoved(Object name) {
    return '“$name” was removed.';
  }

  @override
  String circleInvitationSent(Object email) {
    return 'Invitation sent to $email.';
  }

  @override
  String get circleInvitationError => 'Unable to invite. Please try again.';

  @override
  String circleMembers(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members gathered in a private space.',
      one: '1 member gathered in a private space.',
    );
    return '$_temp0';
  }

  @override
  String get circleAllInOne => 'The whole circle in one place';

  @override
  String get circleAlbumsSubtitle => 'Photo/video albums and family memory';

  @override
  String get circleDocsSubtitle => 'Recipes, stories and shared histories';

  @override
  String get circlePrivateChat => 'Chat privately';

  @override
  String get aiNoAnswer => 'No answer to listen to.';

  @override
  String get aiListenLast => 'Listen to the last answer';

  @override
  String get aiTitle => 'An assistant without the cloud';

  @override
  String get aiIntro =>
      'Ask about organising your memories, transmission or writing a message. The assistant does not replace a health professional or a lawyer.';

  @override
  String get aiHint => 'Write to the local assistant…';

  @override
  String get aiChecking => 'Checking local services…';

  @override
  String get aiCheckError => 'Unable to check the local AI.';

  @override
  String get aiDisabled =>
      'Local AI is disabled. Enable it in app_settings (ai_enabled = true) after starting the local AI stack (Ollama).';

  @override
  String get aiReady => 'Ollama responds';

  @override
  String get aiWhisperReady => 'Whisper ready';

  @override
  String get aiWhisperMissing => 'Whisper not configured';

  @override
  String get aiUnavailable => 'Ollama is not responding on the local server.';

  @override
  String get aiReadyBadge => 'Ollama ready · no cloud data';

  @override
  String get aiDisabledBadge => 'Local AI disabled';

  @override
  String get aiEyebrow => 'Local AI';

  @override
  String get aiSubtitle =>
      'Ollama, Whisper and Kokoro run on your server. Your memories do not go to a provider.';

  @override
  String get contactRelationshipLabel => 'Relationship (optional)';

  @override
  String get convTip =>
      'Tip: long-press a message to react, edit or delete it.';

  @override
  String get chatRoomTitle => 'The family room';

  @override
  String get chatRoomSubtitle =>
      'A space of your own for the small and big everyday news.';

  @override
  String get chatStarterHello => 'Say hello';

  @override
  String get chatStarterPhoto => 'A photo';

  @override
  String get chatStarterVoice => 'A voice note';

  @override
  String chatRoomCount(Object messages, Object people) {
    return '$messages messages · $people people wrote';
  }

  @override
  String get inboxEmptyTitle => 'No message yet';

  @override
  String get inboxEmptyMessage =>
      'It is quiet for now. Words meant for you will appear here on the day they are released, like a letter finally arriving.';

  @override
  String get adminSecurityTitle => 'Admin security';

  @override
  String get adminSecurityIntroTitle => 'Two-factor\nauthentication';

  @override
  String get adminSecurityIntroSubtitle =>
      'Protect transmission decisions with a TOTP code.';

  @override
  String get adminSecurityStep1 =>
      '1. Install an authenticator app (Aegis, 1Password, Google Authenticator…).';

  @override
  String get adminSecurityGenerate => 'Generate QR code';

  @override
  String get adminSecurityWarning =>
      '⚠️ Without MFA, certificate approval/rejection decisions are blocked. Keep a backup code offline.';

  @override
  String get adminDeathReviewTitle => 'Certificate review';

  @override
  String get adminAuditTitle => 'Audit log';

  @override
  String get adminBackupTitle => 'Local backup';

  @override
  String get adminBackupIntroTitle => 'Back up\nand restore';

  @override
  String get adminBackupIntroSubtitle =>
      'Local procedure for Postgres and Storage. Production uses Supabase backups/PITR.';

  @override
  String get adminAlertsHeaderSubtitle =>
      'Alerts are computed on demand. The audit log is append-only and exportable as CSV.';

  @override
  String get adminModerationHeaderSubtitle =>
      'Hide or delete content, or dismiss the report. Every decision is audited.';

  @override
  String get adminMfaError =>
      'Admin two-factor authentication required (TOTP).';

  @override
  String get invitationsEyebrow => 'Pending';

  @override
  String get invitationsTitle => 'Loved ones are\ninviting you';

  @override
  String get invitationsSubtitle =>
      'Accept an invitation to join a circle and meet its members.';

  @override
  String invitationsInvitedBy(Object name) {
    return 'Invited by $name';
  }

  @override
  String invitationsValidUntil(Object date) {
    return 'Invitation valid until $date';
  }

  @override
  String get invitationsRefuse => 'Decline';

  @override
  String get invitationsJoin => 'Join the circle';

  @override
  String get conversationsNoResultTitle => 'No result';

  @override
  String get conversationsNoResultMessage =>
      'Try another word or another filter.';

  @override
  String get inboxCardTitle => 'Words for you';

  @override
  String get kitTitle => 'Continuity kit';

  @override
  String get kitNoVersion => 'Two shares to give to contacts A and B';

  @override
  String kitVersion(Object date, Object version) {
    return 'Version $version active · generated on $date';
  }

  @override
  String get kitActive => 'Active';

  @override
  String get kitDescription =>
      'The kit contains two PDF shares and an encrypted archive of messages. Both shares are required to rebuild the key; the platform does not keep them.';

  @override
  String get kitNeedContacts =>
      'Contacts A and B must both accept their designation before generating the kit.';

  @override
  String get kitTest => 'Test the kit';

  @override
  String get kitGenerate => 'Generate both shares';

  @override
  String get kitRegenerate => 'Regenerate and download';

  @override
  String get profileLegacyTitle => 'My words for tomorrow';

  @override
  String get profileLegacySubtitle =>
      'Messages delivered on a chosen date or after your death';

  @override
  String get profileOpenMessages => 'Open my messages';

  @override
  String get premiumCardSubtitle => 'Active subscription';

  @override
  String get actionOpen => 'Open';

  @override
  String get toursCardTitle => 'Guided tours';

  @override
  String get toursCardSubtitle => 'Replay a page or disable automatic tours';

  @override
  String get toursAutoTitle => 'Automatic tours';

  @override
  String get toursAutoSubtitle => 'On the first visit to each page';

  @override
  String get toursReview => 'Replay a tour';

  @override
  String get adminCardSubtitle => 'Death certificate review';

  @override
  String get adminOpen => 'Open administration';

  @override
  String get adminSecurityCardSubtitle => 'TOTP two-factor authentication';

  @override
  String get adminBackupCardSubtitle => 'Postgres + Storage · testable restore';

  @override
  String get chatFamilyDiscussion => 'Family conversation';

  @override
  String get chatPrivateDiscussion => 'Private conversation';

  @override
  String get chatInfoSubtitle =>
      'All the messages in your circle, gathered in a private and warm space.';

  @override
  String get chatInfoHint =>
      'Long-press a message to react, reply, edit or delete it.';

  @override
  String get chatViewDocuments => 'View circle documents';

  @override
  String get chatSearchInDiscussion => 'Search in the conversation';

  @override
  String get chatSearchHint => 'Search in the conversation…';

  @override
  String get chatInfoTooltip => 'Conversation info';

  @override
  String get chatTypeLabel => 'Type';

  @override
  String get chatAuthorLabel => 'Author';

  @override
  String get circlesActions => 'Circle actions';

  @override
  String get circlesOpenDiscussion => 'Open conversation';

  @override
  String get notificationsMarkRead => 'Mark as read';

  @override
  String get chatLastMessages => 'Latest messages';

  @override
  String circleInvitationExtended(Object date) {
    return 'Invitation extended until $date.';
  }

  @override
  String get circleResendHint => '“Resend” extends the invitation by 14 days.';

  @override
  String get circleRoleLabel => 'Role';

  @override
  String get storyEyebrow => 'Family memory';

  @override
  String get storyIntroLine =>
      'A story, an anecdote, an event: every dated memory builds the circle’s memory.';

  @override
  String get storyEmptyMessage =>
      'Add the first family story with the button below.';

  @override
  String get storyNoResultMessage =>
      'Try another word, another year, or turn off the “Favorites” filter.';

  @override
  String storyAddedBy(Object name) {
    return 'Added by $name';
  }

  @override
  String get storyBeFirst => 'Be the first to react.';

  @override
  String get storyCommentHint => 'Write a comment…';

  @override
  String get storyTitleHint => 'E.g. The first summer in Belle-Île';

  @override
  String get storyStoryLabel => 'Story (optional)';

  @override
  String get albumsCreate => 'Create';

  @override
  String get albumsCreateError => 'Unable to create the album.';

  @override
  String get albumsExportBody =>
      'All albums, photos, videos, memories, documents and the circle conversation will be gathered in a ZIP archive.';

  @override
  String get albumsExportProgress => 'Preparing…';

  @override
  String albumsExportDone(Object files, Object size) {
    return 'Export complete: $files files, $size.';
  }

  @override
  String get albumsIntroLine =>
      'Photos and videos gathered by memory. Everyone in the circle can view and enrich the albums.';

  @override
  String get albumsOurStorySubtitle => 'Stories, anecdotes and dated memories';

  @override
  String get albumsSectionEyebrow => 'Photos and videos';

  @override
  String get albumsCreateFirst =>
      'Create an album, then add photos and videos from your memories.';

  @override
  String get albumsTryOther =>
      'Try another word or turn off the “Favorites” filter.';

  @override
  String get albumsCreateAlbum => 'Create an album';

  @override
  String albumsMediaCount(Object count) {
    return '$count media';
  }

  @override
  String get albumsBeFirst => 'Be the first to react.';

  @override
  String get albumsCommentHint => 'Write a comment…';

  @override
  String albumsStorageUsed(Object size) {
    return '$size used';
  }

  @override
  String get contactsRemoveError => 'Unable to remove.';

  @override
  String contactsDeathReported(Object count, Object name) {
    return 'Certificate submitted for $name. It will be reviewed before any release. $count message(s) affected.';
  }

  @override
  String get contactsDeathReportError => 'Unable to report.';

  @override
  String get contactsPending => 'Pending';

  @override
  String get premiumCancelTrialTitle => 'Cancel the trial?';

  @override
  String get premiumCancelTitle => 'Cancel Premium?';

  @override
  String premiumCancelTrialBody(Object date) {
    return 'You keep Premium access until $date, with no charge. No commitment will start.';
  }

  @override
  String premiumCancelBody(Object date) {
    return 'Premium remains active until $date. No further charge will be made.';
  }

  @override
  String get premiumCancelTrial => 'Cancel trial';

  @override
  String get premiumCancelConfirm => 'Cancel';

  @override
  String get premiumCanceledNotice =>
      'Payment canceled. No amount was charged.';

  @override
  String get premiumIntroSubtitle =>
      'Your whole family space, transmission and memories together. €10 per month, 12-month commitment.';

  @override
  String get premiumStripeNote =>
      'Secure payment by Stripe. In test mode, no real card is charged.';

  @override
  String get premiumTrialLine =>
      '15 days free, then a 12-month commitment from the end of the trial.';

  @override
  String get circlesCreateFirst => 'Create my first circle';

  @override
  String get circlesEmptyMessage =>
      'Gather your loved ones in a private space, then invite them by email. It all starts here.';

  @override
  String get conversationsEmptyTitle => 'No conversation yet';

  @override
  String get conversationsEmptyMessage =>
      'Open a circle conversation from its detail page to start talking.';

  @override
  String get conversationsViewCircles => 'View my circles';

  @override
  String get legacyStatusSealed => 'Sealed';

  @override
  String get legacyStatusScheduled => 'Scheduled';

  @override
  String get legacyStatusReleased => 'Released';

  @override
  String get legacyStatusCancelled => 'Cancelled';

  @override
  String get legacyStatusDisputed => 'Disputed';

  @override
  String get legacyDecryptError =>
      'Unable to decrypt this message. Check your connection.';

  @override
  String get legacyAttachments => 'Attachments';

  @override
  String get legacyDecryptDownload => 'Decrypt and download';

  @override
  String get legacyDecryptFailed => 'Unable to decrypt.';

  @override
  String get legacyDownloaded => 'Decrypted and downloaded.';

  @override
  String get legacyDeleteBody =>
      'The message and its attachments will be permanently deleted.';

  @override
  String get legacyCancelBody =>
      'The message will not be delivered. This action is final.';

  @override
  String get legacyAliveTitle => 'Are you alive?';

  @override
  String get legacyAliveBody =>
      'All current death reports will be cancelled. Your messages stay sealed and will not be released.';

  @override
  String get legacyAliveConfirmed =>
      'Report cancelled. Your messages stay sealed.';

  @override
  String get legacyInboxTooltip => 'Received messages';

  @override
  String get legacyEmptyCta => 'Write a message';

  @override
  String get legacyIntroLine =>
      'Write today a message to be delivered on a chosen date, or after your death.';

  @override
  String get legacyCardSubtitle =>
      'Messages delivered on a chosen date or after your death';

  @override
  String get legacyDeathReported => 'A death has been reported';

  @override
  String legacyAlivePrompt(Object date) {
    return 'If you are alive, confirm it now: your messages will be released after $date without an answer.';
  }

  @override
  String get composerPrivacy =>
      'The key is stored encrypted by the platform to allow recovery on another device. The team is forbidden from reading your messages; no admin screen allows it.';

  @override
  String get composerHint => 'Write what you want to pass on…';

  @override
  String get composerAddMedia => 'Add media or a document';

  @override
  String get composerDateBody => 'The message will be delivered on this date.';

  @override
  String get composerDeathBody =>
      'The message may also be delivered after a documented death.';

  @override
  String get composerTitleError => 'Add a title and a message.';

  @override
  String get composerRecipientError => 'Choose at least one recipient.';

  @override
  String get composerSaveError => 'Unable to save.';
}
