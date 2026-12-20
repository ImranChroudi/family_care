import 'dart:async';

import 'package:app_medicament/features/auth/domain/auth_result.dart';
import 'package:app_medicament/features/auth/domain/failures/auth_failure.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_in_page.dart';
import 'package:app_medicament/features/auth/presentation/widgets/sign_out_button.dart';
import 'package:app_medicament/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/test_app.dart';

Future<void> _openProfile(
  WidgetTester tester,
  FakeAuthRepository repository,
) async {
  await pumpFamilyCareApp(tester, authRepository: repository);
  await tester.tap(find.byIcon(Icons.person_outline));
  await tester.pumpAndSettle();
  expect(find.byKey(ProfilePage.pageKey), findsOneWidget);
}

void main() {
  testWidgets('signs out from Profile and returns to Sign in', (tester) async {
    final repository = FakeAuthRepository(initialUser: testAuthUser);
    await _openProfile(tester, repository);

    expect(find.byKey(SignOutButton.buttonKey), findsOneWidget);
    await tester.tap(find.byKey(SignOutButton.buttonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
    expect(find.byKey(ProfilePage.pageKey), findsNothing);
    expect(repository.signOutCalls, 1);
  });

  testWidgets(
    'shows a friendly error and stays signed in when sign out fails',
    (tester) async {
      final repository = FakeAuthRepository(initialUser: testAuthUser);
      repository.onSignOut = () async =>
          const AuthFailureResult(AuthFailure.network);
      await _openProfile(tester, repository);

      await tester.tap(find.byKey(SignOutButton.buttonKey));
      await tester.pumpAndSettle();

      expect(find.byKey(ProfilePage.pageKey), findsOneWidget);
      expect(find.byKey(SignOutButton.errorBannerKey), findsOneWidget);
      expect(
        find.text('Check your internet connection and try again.'),
        findsOneWidget,
      );
      final button = tester.widget<OutlinedButton>(
        find.byKey(SignOutButton.buttonKey),
      );
      expect(button.onPressed, isNotNull);
    },
  );

  testWidgets('shows progress and blocks double sign out submissions', (
    tester,
  ) async {
    final repository = FakeAuthRepository(initialUser: testAuthUser);
    final completer = Completer<AuthResult<void>>();
    repository.onSignOut = () => completer.future;
    await _openProfile(tester, repository);

    await tester.tap(find.byKey(SignOutButton.buttonKey));
    await tester.pump();

    expect(repository.signOutCalls, 1);
    expect(find.text('Signing out…'), findsOneWidget);
    final button = tester.widget<OutlinedButton>(
      find.byKey(SignOutButton.buttonKey),
    );
    expect(button.onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byKey(SignOutButton.buttonKey), warnIfMissed: false);
    await tester.pump();
    expect(repository.signOutCalls, 1);

    completer.complete(const AuthSuccess<void>(null));
    await tester.pumpAndSettle();

    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
  });
}
