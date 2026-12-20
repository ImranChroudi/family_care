import 'package:app_medicament/app.dart';
import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme.dart';
import 'package:app_medicament/features/auth/domain/repositories/auth_repository.dart';
import 'package:app_medicament/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth_repository.dart';

const Size narrowSize = Size(400, 800);
const Size wideSize = Size(1200, 900);

Future<void> pumpFamilyCareApp(
  WidgetTester tester, {
  Locale? locale,
  Size size = narrowSize,
  AuthRepository? authRepository,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final repository =
      authRepository ?? FakeAuthRepository(initialUser: testAuthUser);
  if (repository is FakeAuthRepository) {
    addTearDown(repository.close);
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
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
