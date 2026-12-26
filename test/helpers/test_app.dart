import 'package:app_medicament/app.dart';
import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/repositories/auth_repository.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/space_membership_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth_repository.dart';
import 'fake_space_membership_repository.dart';

const Size narrowSize = Size(400, 800);
const Size wideSize = Size(1200, 900);

const AuthUser testAuthUser = AuthUser(
  uid: 'test-user',
  email: 'test.user@example.test',
  fullName: 'Test User',
  emailVerified: true,
);

const SpaceMembership testSpaceMembership = SpaceMembership(
  spaceId: 'test-space',
  spaceName: 'Test Family',
  role: SpaceRole.admin,
);

Future<void> pumpFamilyCareApp(
  WidgetTester tester, {
  Locale? locale,
  Size size = narrowSize,
  AuthRepository? authRepository,
  SpaceMembershipRepository? membershipRepository,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final auth = authRepository ?? FakeAuthRepository(currentUser: testAuthUser);
  final membership =
      membershipRepository ??
      FakeSpaceMembershipRepository(membership: testSpaceMembership);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        spaceMembershipRepositoryProvider.overrideWithValue(membership),
      ],
      child: FamilyCareApp(locale: locale),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pumpLocalizedWidget(
  WidgetTester tester,
  Widget child, {
  Locale? locale,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
  await tester.pumpAndSettle();
}
