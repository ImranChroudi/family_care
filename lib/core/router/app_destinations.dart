import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Navigation destinations in shell branch order.
enum AppDestination {
  home,
  medications,
  family,
  appointments,
  profile,
  healthRecords,
}

extension AppDestinationX on AppDestination {
  String get path => switch (this) {
    AppDestination.home => '/home',
    AppDestination.medications => '/medications',
    AppDestination.family => '/family',
    AppDestination.appointments => '/appointments',
    AppDestination.profile => '/profile',
    AppDestination.healthRecords => '/health-records',
  };

  IconData get icon => switch (this) {
    AppDestination.home => Icons.home_outlined,
    AppDestination.medications => Icons.medication_outlined,
    AppDestination.family => Icons.people_outline,
    AppDestination.appointments => Icons.calendar_month_outlined,
    AppDestination.profile => Icons.person_outline,
    AppDestination.healthRecords => Icons.folder_shared_outlined,
  };

  IconData get selectedIcon => switch (this) {
    AppDestination.home => Icons.home,
    AppDestination.medications => Icons.medication,
    AppDestination.family => Icons.people,
    AppDestination.appointments => Icons.calendar_month,
    AppDestination.profile => Icons.person,
    AppDestination.healthRecords => Icons.folder_shared,
  };

  String label(AppLocalizations l10n) => switch (this) {
    AppDestination.home => l10n.navHome,
    AppDestination.medications => l10n.navMedications,
    AppDestination.family => l10n.navFamily,
    AppDestination.appointments => l10n.navAppointments,
    AppDestination.profile => l10n.navProfile,
    AppDestination.healthRecords => l10n.navHealthRecords,
  };

  bool get isMobileDestination => this != AppDestination.healthRecords;
}

const List<AppDestination> mobileDestinations = [
  AppDestination.home,
  AppDestination.medications,
  AppDestination.family,
  AppDestination.appointments,
  AppDestination.profile,
];
