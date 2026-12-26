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
}
