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
}
