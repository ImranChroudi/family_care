import 'dart:async';

import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:app_medicament/features/home/presentation/widgets/care_profile_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_care_space_repository.dart';
import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows greeting, real name, and relationship', (tester) async {
    final careSpace = FakeCareSpaceRepository(
      recipient: const CareRecipient(
        id: 'recipient-1',
        fullName: 'Fatima Zahra',
        relationshipLabel: 'Mom',
      ),
    );
    await pumpFamilyCareApp(tester, careSpaceRepository: careSpace);

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(find.text('Hello, Test User'), findsOneWidget);
    expect(find.text('Fatima Zahra'), findsOneWidget);
    expect(find.text('Relationship: Mom'), findsOneWidget);
    expect(find.byKey(CareProfileCard.cardKey), findsOneWidget);
    expect(careSpace.lastSpaceId, 'test-space');
    expect(careSpace.lastUid, 'test-user');
  });

  testWidgets('shows skeleton placeholders while the recipient loads', (
    tester,
  ) async {
    final pending = Completer<void>();
    final careSpace = FakeCareSpaceRepository(recipient: testCareRecipient)
      ..recipientPending = pending;
    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: careSpace,
      settle: false,
    );
    for (var i = 0; i < 5; i++) {
      if (find.byKey(HomePage.pageKey).evaluate().isNotEmpty) {
        break;
      }
      await tester.pump();
    }

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(find.byType(LoadingSkeleton), findsWidgets);
    expect(find.text('Youssef Bennani'), findsNothing);

    pending.complete();
    await tester.pumpAndSettle();

    expect(find.text('Youssef Bennani'), findsOneWidget);
    expect(find.text('Relationship: Dad'), findsOneWidget);
  });

  testWidgets('shows an error state and retries', (tester) async {
    final careSpace = FakeCareSpaceRepository(recipient: testCareRecipient)
      ..recipientFailureCode = CareSpaceFailureCode.unavailable;
    await pumpFamilyCareApp(tester, careSpaceRepository: careSpace);

    expect(
      find.text(
        "Couldn't load the care profile. Check your connection and try again.",
      ),
      findsOneWidget,
    );
    expect(find.byKey(CareProfileCard.cardKey), findsNothing);

    careSpace.recipientFailureCode = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(careSpace.recipientCalls, 2);
    expect(find.text('Youssef Bennani'), findsOneWidget);
  });

  testWidgets('shows the empty state when the space has no recipient', (
    tester,
  ) async {
    final careSpace = FakeCareSpaceRepository();
    await pumpFamilyCareApp(tester, careSpaceRepository: careSpace);

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(
      find.text('No care recipient is set up for this family yet.'),
      findsOneWidget,
    );
    expect(find.byKey(CareProfileCard.cardKey), findsNothing);
  });

  testWidgets('renders the care profile card in Arabic right-to-left', (
    tester,
  ) async {
    await pumpFamilyCareApp(
      tester,
      locale: const Locale('ar'),
      careSpaceRepository: FakeCareSpaceRepository(
        recipient: const CareRecipient(
          id: 'recipient-1',
          fullName: 'يوسف بناني',
          relationshipLabel: 'الأب',
        ),
      ),
    );

    expect(find.text('يوسف بناني'), findsOneWidget);
    expect(find.text('صلة القرابة: الأب'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byKey(HomePage.pageKey))),
      TextDirection.rtl,
    );
  });
}
