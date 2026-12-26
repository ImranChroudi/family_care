// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FamilyCare';

  @override
  String get navHome => 'Home';

  @override
  String get navMedications => 'Medications';

  @override
  String get navFamily => 'Family';

  @override
  String get navAppointments => 'Appointments';

  @override
  String get navProfile => 'Profile';

  @override
  String get navHealthRecords => 'Health records';

  @override
  String get placeholderMessage => 'This section is coming soon.';

  @override
  String get loading => 'Loading';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorMessage => 'Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get statusTaken => 'Taken';

  @override
  String get statusDone => 'Done';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusNeedsAttention => 'Needs attention';

  @override
  String get statusNotConfirmed => 'Not confirmed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusEnded => 'Ended';

  @override
  String get startupNotConfiguredTitle => 'Firebase is not configured';

  @override
  String get startupNotConfiguredMessage =>
      'Start the local Firebase emulators and run the app with USE_FIREBASE_EMULATORS=true.';

  @override
  String get startupInitFailedTitle => 'Firebase failed to initialize';

  @override
  String get startupInitFailedMessage =>
      'Check that the Firebase emulators are running, then try again.';

  @override
  String get emulatorCheckEntry => 'Emulator check (debug)';

  @override
  String get emulatorCheckTitle => 'Emulator check (temporary)';

  @override
  String get emulatorCheckWarning =>
      'Temporary debug check. Not available in release builds.';

  @override
  String get emulatorCheckDescription =>
      'Verify anonymous sign-in, Firestore, Cloud Functions, and Storage against the local emulators.';

  @override
  String get emulatorCheckRun => 'Run check';

  @override
  String get emulatorCheckAuth => 'Anonymous sign-in';

  @override
  String get emulatorCheckFirestore => 'Firestore write and read';

  @override
  String get emulatorCheckFunctions => 'Cloud Functions ping';

  @override
  String get emulatorCheckStorage => 'Storage upload';

  @override
  String get emulatorCheckPassed => 'Passed';

  @override
  String get emulatorCheckFailed => 'Failed';

  @override
  String get emulatorCheckRunning => 'Running...';

  @override
  String get emulatorCheckNotStarted => 'Not started';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle => 'Welcome back to FamilyCare';

  @override
  String get signUpTitle => 'Create account';

  @override
  String get signUpSubtitle => 'Start sharing care with your family.';

  @override
  String get nameLabel => 'Full name';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signUpButton => 'Create account';

  @override
  String get signUpLink => 'Create an account';

  @override
  String get signInLink => 'Back to sign in';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get passwordHelper => 'At least 6 characters.';

  @override
  String get verificationEmailNotice =>
      'We will send a verification email after you sign up.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get nameRequired => 'Enter your full name.';

  @override
  String get nameTooLong => 'Name must be 100 characters or fewer.';

  @override
  String get emailRequired => 'Enter your email.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters.';

  @override
  String get authErrorInvalidEmail => 'The email address is not valid.';

  @override
  String get authErrorWeakPassword =>
      'The password is too weak. Use at least 6 characters.';

  @override
  String get authErrorEmailInUse => 'An account already exists for this email.';

  @override
  String get authErrorWrongPassword => 'Incorrect password. Please try again.';

  @override
  String get authErrorUserNotFound => 'No account found for this email.';

  @override
  String get authErrorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please wait and try again.';

  @override
  String get authErrorNetwork => 'Check your connection and try again.';

  @override
  String get authErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordDescription =>
      'Enter your email and we will send you a link to reset your password.';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get resetLinkSentTitle => 'Check your email';

  @override
  String get resetLinkSentMessage =>
      'If an account exists for this email, a password reset link has been sent.';

  @override
  String get emailVerificationBannerTitle => 'Verify your email';

  @override
  String get emailVerificationBannerMessage =>
      'We sent a verification link to your email. You can keep using the app while unverified.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutError => 'Couldn\'t sign out. Please try again.';

  @override
  String get sessionErrorTitle => 'Couldn\'t load your account';

  @override
  String get sessionErrorMessage => 'Check your connection and try again.';

  @override
  String get recipientSetupTitle => 'Care recipient';

  @override
  String get recipientSetupHeading => 'Who are you caring for?';

  @override
  String get recipientSetupIntro =>
      'Enter their name and how they are related to you.';

  @override
  String setupStepIndicator(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get recipientNameLabel => 'Care recipient\'s name';

  @override
  String get recipientNameRequired => 'Enter the care recipient\'s name.';

  @override
  String get recipientNameTooLong => 'Name must be 100 characters or fewer.';

  @override
  String get relationshipLabel => 'Relationship';

  @override
  String get relationshipRequired => 'Choose a relationship.';

  @override
  String get relationshipDad => 'Dad';

  @override
  String get relationshipMom => 'Mom';

  @override
  String get relationshipParent => 'Parent';

  @override
  String get relationshipPartner => 'Partner';

  @override
  String get relationshipOtherLovedOne => 'Other loved one';

  @override
  String get relationshipCustomLabel => 'Relationship';

  @override
  String get relationshipCustomHelper =>
      'For example: Grandmother, Uncle, Friend';

  @override
  String get relationshipCustomRequired => 'Describe your relationship.';

  @override
  String get relationshipTooLong =>
      'Relationship must be 40 characters or fewer.';

  @override
  String familyOfName(String name) {
    return 'Family of $name';
  }

  @override
  String get saveAndContinue => 'Save and continue';

  @override
  String get careSpaceErrorInvalidInput => 'Check the details and try again.';

  @override
  String get careSpaceErrorAlreadyHasSpace =>
      'A care space already exists for this account.';

  @override
  String get careSpaceErrorUnauthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get careSpaceErrorPermissionDenied =>
      'You don\'t have permission to do this.';

  @override
  String get careSpaceErrorUnavailable =>
      'Check your connection and try again.';

  @override
  String get careSpaceErrorInvalidData =>
      'Something went wrong. Please try again.';

  @override
  String get careSpaceErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get inviteFamilyTitle => 'Invite family';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get dadsViewTitle => 'Dad\'s view';

  @override
  String get dadsViewPlaceholderMessage => 'Dad\'s view is coming soon.';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeCareProfileTitle => 'Care profile';

  @override
  String homeRelationship(String relationship) {
    return 'Relationship: $relationship';
  }

  @override
  String get homeCareProfileLoadError =>
      'Couldn\'t load the care profile. Check your connection and try again.';

  @override
  String get homeNoCareRecipient =>
      'No care recipient is set up for this family yet.';

  @override
  String get homeComingSoonMessage =>
      'Dose, task, and appointment summaries will appear here soon.';

  @override
  String get inviteFamilyHeading => 'Invite your family';

  @override
  String get inviteFamilyIntro =>
      'Add family members by email. You can invite several people and remove anyone before sending.';

  @override
  String get inviteFamilyLocalNote =>
      'Local development: invitation links are printed in the Functions emulator log instead of being emailed.';

  @override
  String get inviteEmailLabel => 'Email address';

  @override
  String get inviteEmailHelper => 'Invitations are sent when you tap Continue.';

  @override
  String get inviteAddButton => 'Add';

  @override
  String get inviteEmailRequired => 'Enter an email address.';

  @override
  String get inviteEmailInvalid => 'Enter a valid email address.';

  @override
  String get inviteEmailTooLong => 'Email must be 254 characters or fewer.';

  @override
  String get inviteEmailDuplicate => 'This email is already in the list.';

  @override
  String get inviteFamilyEmptyList => 'No family members added yet.';

  @override
  String get inviteRemoveEmailTooltip => 'Remove email';

  @override
  String get inviteContinueButton => 'Continue';

  @override
  String get inviteErrorInvalidInput =>
      'Check the email addresses and try again.';

  @override
  String get inviteErrorInvalidInvitation =>
      'This invitation can\'t be used. It may have expired, been revoked, or already belong to another family.';

  @override
  String get inviteErrorWrongAccount =>
      'Sign in with the email address you were invited at and verify it first.';

  @override
  String get inviteErrorPermissionDenied =>
      'You don\'t have permission to do this.';

  @override
  String get inviteErrorAlreadyPending =>
      'An invitation is already pending for this email.';

  @override
  String get inviteErrorUnauthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get inviteErrorUnavailable => 'Check your connection and try again.';

  @override
  String get inviteErrorInvalidData =>
      'Something went wrong. Please try again.';

  @override
  String get inviteErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get familyPendingInvitationsTitle => 'Pending invitations';

  @override
  String get familyNoPendingInvitations => 'No pending invitations.';

  @override
  String get familyInvitationsLoadError =>
      'Couldn\'t load invitations. Check your connection and try again.';

  @override
  String get familyRevoke => 'Revoke';

  @override
  String get familyRevoking => 'Revoking...';

  @override
  String get familyRevokeConfirmTitle => 'Revoke invitation?';

  @override
  String familyRevokeConfirmMessage(String email) {
    return 'Revoke the invitation for $email? They will no longer be able to join.';
  }

  @override
  String get familyRevokeConfirmButton => 'Revoke';

  @override
  String get acceptInvitationTitle => 'Join your family';

  @override
  String get acceptInvitationIntro =>
      'Paste the invitation link or code you received to join your family\'s care space.';

  @override
  String get acceptInvitationCodeLabel => 'Invitation link or code';

  @override
  String get acceptInvitationCodeRequired =>
      'Paste the invitation link or code.';

  @override
  String get acceptInvitationCodeInvalid =>
      'This link or code doesn\'t look right. Check it and try again.';

  @override
  String get acceptInvitationButton => 'Accept invitation';

  @override
  String get acceptInvitationVerificationRequired =>
      'Verify your email address before accepting this invitation.';

  @override
  String get recipientSetupHaveInvitation =>
      'Have an invitation? Join a family';
}
