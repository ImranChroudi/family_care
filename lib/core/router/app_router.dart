import 'package:app_medicament/core/firebase/debug/emulator_check_page.dart';
import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_destinations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/app_shell.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/features/appointments/presentation/pages/appointments_page.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_in_page.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_up_page.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/presentation/pages/invite_family_setup_page.dart';
import 'package:app_medicament/features/care_space/presentation/pages/recipient_setup_page.dart';
import 'package:app_medicament/features/dads_view/presentation/pages/dads_view_page.dart';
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
  final refresh = _RouterRefreshNotifier();
  ref.listen<SessionState>(sessionProvider, (_, _) => refresh.refresh());

  final router = GoRouter(
    initialLocation: AppRoutes.root,
    refreshListenable: refresh,
    redirect: (context, state) {
      return _redirectForSession(ref.read(sessionProvider), state.uri.path);
    },
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => const _SessionGatePage(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpPage(),
      ),
      GoRoute(
        path: AppRoutes.recipientSetup,
        builder: (context, state) => const RecipientSetupPage(),
      ),
      GoRoute(
        path: AppRoutes.inviteSetup,
        builder: (context, state) => const InviteFamilySetupPage(),
      ),
      GoRoute(
        path: AppRoutes.dadsView,
        builder: (context, state) => const DadsViewPage(),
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
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

String? _redirectForSession(SessionState session, String location) {
  switch (session) {
    case SessionLoading(:final hasUser):
      if (location == AppRoutes.root) {
        return null;
      }
      // Keep the setup step visible while the space membership is reloaded
      // right after createFamilySpace succeeds.
      if (hasUser &&
          (location == AppRoutes.recipientSetup ||
              location == AppRoutes.inviteSetup)) {
        return null;
      }
      return AppRoutes.root;
    case SessionFailure():
      return location == AppRoutes.root ? null : AppRoutes.root;
    case SessionSignedOut():
      return location == AppRoutes.signIn || location == AppRoutes.signUp
          ? null
          : AppRoutes.signIn;
    case SessionSignedIn(:final membership):
      if (membership == null) {
        return location == AppRoutes.recipientSetup
            ? null
            : AppRoutes.recipientSetup;
      }
      final destination = switch (membership.role) {
        SpaceRole.careRecipient => AppRoutes.dadsView,
        _ => AppDestination.home.path,
      };
      final isEntryOrSetup =
          location == AppRoutes.root ||
          location == AppRoutes.signIn ||
          location == AppRoutes.signUp ||
          location == AppRoutes.recipientSetup;
      if (isEntryOrSetup) {
        return destination;
      }
      if (membership.role == SpaceRole.careRecipient) {
        return location == AppRoutes.dadsView ? null : AppRoutes.dadsView;
      }
      if (location == AppRoutes.inviteSetup &&
          membership.role != SpaceRole.admin) {
        return AppDestination.home.path;
      }
      return null;
  }
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

class _SessionGatePage extends ConsumerWidget {
  const _SessionGatePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);

    if (session is SessionFailure) {
      return Scaffold(
        body: SafeArea(
          child: ErrorState(
            title: l10n.sessionErrorTitle,
            message: l10n.sessionErrorMessage,
            onRetry: () {
              ref.invalidate(authUserProvider);
              ref.invalidate(spaceMembershipProvider);
            },
          ),
        ),
      );
    }

    final tokens = AppThemeExtension.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: l10n.loading,
                child: const CircularProgressIndicator(),
              ),
              SizedBox(height: tokens.spacing.lg),
              Text(l10n.loading, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}

StatefulShellBranch _branch(AppDestination destination, Widget page) {
  return StatefulShellBranch(
    routes: [
      GoRoute(path: destination.path, builder: (context, state) => page),
    ],
  );
}
