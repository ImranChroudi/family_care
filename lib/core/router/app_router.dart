import 'package:app_medicament/core/firebase/debug/emulator_check_page.dart';
import 'package:app_medicament/core/router/app_destinations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/widgets/app_shell.dart';
import 'package:app_medicament/features/appointments/presentation/pages/appointments_page.dart';
import 'package:app_medicament/features/documents/presentation/pages/health_records_page.dart';
import 'package:app_medicament/features/family_tasks/presentation/pages/family_page.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:app_medicament/features/medications/presentation/pages/medications_page.dart';
import 'package:app_medicament/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppDestination.home.path,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          _branch(AppDestination.home, const HomePage()),
          _branch(AppDestination.medications, const MedicationsPage()),
          _branch(AppDestination.family, const FamilyPage()),
          _branch(AppDestination.appointments, const AppointmentsPage()),
          _branch(AppDestination.profile, const ProfilePage()),
          _branch(AppDestination.healthRecords, const HealthRecordsPage()),
        ],
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.emulatorCheck,
          builder: (context, state) => const EmulatorCheckPage(),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(AppDestination destination, Widget page) {
  return StatefulShellBranch(
    routes: [
      GoRoute(path: destination.path, builder: (context, state) => page),
    ],
  );
}
