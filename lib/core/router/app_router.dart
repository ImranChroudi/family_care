import 'package:app_medicament/core/router/app_destinations.dart';
import 'package:app_medicament/core/widgets/app_shell.dart';
import 'package:app_medicament/features/appointments/presentation/pages/appointments_page.dart';
import 'package:app_medicament/features/auth/presentation/auth_routes.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_in_page.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_up_page.dart';
import 'package:app_medicament/features/auth/presentation/providers/auth_controller.dart';
import 'package:app_medicament/features/auth/presentation/widgets/sign_out_button.dart';
import 'package:app_medicament/features/documents/presentation/pages/health_records_page.dart';
import 'package:app_medicament/features/family_tasks/presentation/pages/family_page.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:app_medicament/features/medications/presentation/pages/medications_page.dart';
import 'package:app_medicament/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppDestination.home.path,
    redirect: (context, state) {
      final isSignedIn = ref.read(authControllerProvider).isAuthenticated;
      final location = state.matchedLocation;
      final isAuthRoute =
          location == AuthRoutes.signIn || location == AuthRoutes.signUp;
      if (!isSignedIn) {
        return isAuthRoute ? null : AuthRoutes.signIn;
      }
      return isAuthRoute ? AppDestination.home.path : null;
    },
    routes: [
      GoRoute(
        path: AuthRoutes.signIn,
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: AuthRoutes.signUp,
        builder: (context, state) => const SignUpPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          _branch(AppDestination.home, const HomePage()),
          _branch(AppDestination.medications, const MedicationsPage()),
          _branch(AppDestination.family, const FamilyPage()),
          _branch(AppDestination.appointments, const AppointmentsPage()),
          _branch(
            AppDestination.profile,
            const ProfilePage(footer: SignOutButton()),
          ),
          _branch(AppDestination.healthRecords, const HealthRecordsPage()),
        ],
      ),
    ],
  );
  ref.listen<AuthState>(authControllerProvider, (previous, next) {
    if (previous?.user != next.user) {
      router.refresh();
    }
  });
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
