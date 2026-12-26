import 'dart:async';

import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:app_medicament/features/care_space/presentation/pages/invite_family_setup_page.dart';
import 'package:app_medicament/features/care_space/presentation/pages/recipient_setup_page.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_care_space_repository.dart';
import '../../../helpers/fake_space_membership_repository.dart';
import '../../../helpers/test_app.dart';

void main() {
  Future<FakeSpaceMembershipRepository> pumpSetup(
    WidgetTester tester, {
    required FakeCareSpaceRepository careSpace,
    FakeSpaceMembershipRepository? membership,
    Locale? locale,
  }) async {
    final membershipRepository = membership ?? FakeSpaceMembershipRepository();
    await pumpFamilyCareApp(
      tester,
      locale: locale,
      authRepository: FakeAuthRepository(currentUser: testAuthUser),
      membershipRepository: membershipRepository,
      careSpaceRepository: careSpace,
    );
    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);
    return membershipRepository;
  }

  Future<void> fillName(WidgetTester tester, String name) async {
    await tester.enterText(find.byType(TextFormField).first, name);
  }

  testWidgets('validates recipient name and required relationship', (
    tester,
  ) async {
    final careSpace = FakeCareSpaceRepository();
    await pumpSetup(tester, careSpace: careSpace);

    expect(find.text('Step 1 of 2'), findsOneWidget);
    expect(find.text('Who are you caring for?'), findsOneWidget);
    for (final label in [
      'Dad',
      'Mom',
      'Parent',
      'Partner',
      'Other loved one',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.byKey(RecipientSetupPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.text("Enter the care recipient's name."), findsOneWidget);
    expect(find.text('Choose a relationship.'), findsOneWidget);
    expect(careSpace.createCalls, 0);
  });

  testWidgets('Other loved one opens a validated custom relationship field', (
    tester,
  ) async {
    final careSpace = FakeCareSpaceRepository();
    await pumpSetup(tester, careSpace: careSpace);

    await fillName(tester, 'Youssef Bennani');
    await tester.tap(find.text('Other loved one'));
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(2));
    await tester.tap(find.byKey(RecipientSetupPage.submitButtonKey));
    await tester.pumpAndSettle();
    expect(find.text('Describe your relationship.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'a' * 41);
    await tester.tap(find.byKey(RecipientSetupPage.submitButtonKey));
    await tester.pumpAndSettle();
    expect(
      find.text('Relationship must be 40 characters or fewer.'),
      findsOneWidget,
    );
    expect(careSpace.createCalls, 0);
  });

  testWidgets(
    'creates the space with trimmed values, guards double submit, and '
    'continues through invite to Home',
    (tester) async {
      final pending = Completer<void>();
      final careSpace = FakeCareSpaceRepository(recipient: testCareRecipient)
        ..createPending = pending;
      final membership = await pumpSetup(tester, careSpace: careSpace);

      // The real function creates the mirror; simulate it becoming visible
      // once the controller invalidates the membership provider.
      membership.membership = testSpaceMembership;

      await fillName(tester, '  Youssef Bennani  ');
      await tester.tap(find.text('Dad'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(RecipientSetupPage.submitButtonKey));
      await tester.pump();

      expect(careSpace.createCalls, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.byKey(RecipientSetupPage.submitButtonKey),
      );
      expect(button.onPressed, isNull);

      await tester.tap(
        find.byKey(RecipientSetupPage.submitButtonKey),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(careSpace.createCalls, 1);

      pending.complete();
      await tester.pumpAndSettle();

      expect(careSpace.lastSpaceName, 'Family of Youssef Bennani');
      expect(careSpace.lastRecipientName, 'Youssef Bennani');
      expect(careSpace.lastRelationshipLabel, 'Dad');
      expect(careSpace.lastFullName, 'Test User');
      expect(find.byKey(InviteFamilySetupPage.pageKey), findsOneWidget);
      expect(find.text('Step 2 of 2'), findsOneWidget);

      await tester.tap(find.byKey(InviteFamilySetupPage.skipButtonKey));
      await tester.pumpAndSettle();

      expect(find.byKey(HomePage.pageKey), findsOneWidget);
      expect(find.text('Hello, Test User'), findsOneWidget);
      expect(find.text('Youssef Bennani'), findsOneWidget);
      expect(find.text('Relationship: Dad'), findsOneWidget);
    },
  );

  testWidgets('submits the custom relationship text', (tester) async {
    final careSpace = FakeCareSpaceRepository();
    final membership = await pumpSetup(tester, careSpace: careSpace);
    membership.membership = testSpaceMembership;

    await fillName(tester, 'Youssef Bennani');
    await tester.tap(find.text('Other loved one'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), ' Grandmother ');
    await tester.tap(find.byKey(RecipientSetupPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(careSpace.lastRelationshipLabel, 'Grandmother');
    expect(find.byKey(InviteFamilySetupPage.pageKey), findsOneWidget);
  });

  testWidgets('shows a friendly error on failure and can retry', (
    tester,
  ) async {
    final careSpace = FakeCareSpaceRepository()
      ..createFailureCode = CareSpaceFailureCode.unavailable;
    final membership = await pumpSetup(tester, careSpace: careSpace);

    await fillName(tester, 'Youssef Bennani');
    await tester.tap(find.text('Mom'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RecipientSetupPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);
    expect(careSpace.createCalls, 1);

    careSpace.createFailureCode = null;
    membership.membership = testSpaceMembership;
    await tester.tap(find.byKey(RecipientSetupPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(careSpace.createCalls, 2);
    expect(find.byKey(InviteFamilySetupPage.pageKey), findsOneWidget);
  });

  testWidgets('refreshes membership when a space already exists', (
    tester,
  ) async {
    final careSpace = FakeCareSpaceRepository()
      ..createFailureCode = CareSpaceFailureCode.alreadyHasSpace;
    final membership = await pumpSetup(tester, careSpace: careSpace);
    membership.membership = testSpaceMembership;

    await fillName(tester, 'Youssef Bennani');
    await tester.tap(find.text('Partner'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RecipientSetupPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
  });

  testWidgets('renders Arabic labels right-to-left', (tester) async {
    final careSpace = FakeCareSpaceRepository();
    await pumpSetup(tester, careSpace: careSpace, locale: const Locale('ar'));

    expect(find.text('من الذي تعتني به؟'), findsOneWidget);
    expect(find.text('الأب'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byKey(RecipientSetupPage.pageKey))),
      TextDirection.rtl,
    );
  });
}
