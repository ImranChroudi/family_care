import 'package:app_medicament/app.dart';
import 'package:app_medicament/core/router/app_router.dart';
import 'package:app_medicament/features/auth/presentation/auth_routes.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_in_page.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_up_page.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/test_app.dart';

void main() {
  testWidgets('signed-out launch redirects to Sign in', (tester) async {
    await pumpFamilyCareApp(tester, authRepository: FakeAuthRepository());

    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
    expect(find.byKey(HomePage.pageKey), findsNothing);
  });

  testWidgets('signed-out users are redirected to Sign in from app routes', (
    tester,
  ) async {
    await pumpFamilyCareApp(tester, authRepository: FakeAuthRepository());
    final container = ProviderScope.containerOf(
      tester.element(find.byType(FamilyCareApp)),
      listen: false,
    );

    container.read(appRouterProvider).go('/home');
    await tester.pumpAndSettle();

    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
    expect(find.byKey(HomePage.pageKey), findsNothing);
  });

  testWidgets('signed-in users are redirected away from auth routes', (
    tester,
  ) async {
    await pumpFamilyCareApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(FamilyCareApp)),
      listen: false,
    );
    final router = container.read(appRouterProvider);

    router.go(AuthRoutes.signIn);
    await tester.pumpAndSettle();
    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(find.byKey(SignInPage.pageKey), findsNothing);

    router.go(AuthRoutes.signUp);
    await tester.pumpAndSettle();
    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(find.byKey(SignUpPage.pageKey), findsNothing);
  });
}
