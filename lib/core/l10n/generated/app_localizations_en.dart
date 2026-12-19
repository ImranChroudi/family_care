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
}
