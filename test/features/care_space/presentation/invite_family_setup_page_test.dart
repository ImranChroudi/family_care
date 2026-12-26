import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/features/care_space/presentation/pages/invite_family_setup_page.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../helpers/test_app.dart';

void main() {
  testWidgets('admin can open the invite placeholder and skip to Home', (
    tester,
  ) async {
    await pumpFamilyCareApp(tester);

    final context = tester.element(find.byKey(HomePage.pageKey));
    GoRouter.of(context).go(AppRoutes.inviteSetup);
    await tester.pumpAndSettle();

    expect(find.byKey(InviteFamilySetupPage.pageKey), findsOneWidget);
    expect(find.text('Step 2 of 2'), findsOneWidget);
    expect(find.text('Invite family'), findsWidgets);

    await tester.tap(find.byKey(InviteFamilySetupPage.skipButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
  });
}
