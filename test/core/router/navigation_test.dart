import 'package:app_medicament/features/appointments/presentation/pages/appointments_page.dart';
import 'package:app_medicament/features/documents/presentation/pages/health_records_page.dart';
import 'package:app_medicament/features/family_tasks/presentation/pages/family_page.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:app_medicament/features/medications/presentation/pages/medications_page.dart';
import 'package:app_medicament/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  group('mobile navigation (under 900 dp)', () {
    testWidgets('shows five destinations and no Health records', (
      tester,
    ) async {
      await pumpFamilyCareApp(tester);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(5));
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.text('Health records'), findsNothing);
    });

    testWidgets('switches between all five pages', (tester) async {
      await pumpFamilyCareApp(tester);

      await tester.tap(find.byIcon(Icons.medication_outlined));
      await tester.pumpAndSettle();
      expect(find.byKey(MedicationsPage.pageKey), findsOneWidget);

      await tester.tap(find.byIcon(Icons.people_outline));
      await tester.pumpAndSettle();
      expect(find.byKey(FamilyPage.pageKey), findsOneWidget);

      await tester.tap(find.byIcon(Icons.calendar_month_outlined));
      await tester.pumpAndSettle();
      expect(find.byKey(AppointmentsPage.pageKey), findsOneWidget);

      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(find.byKey(ProfilePage.pageKey), findsOneWidget);

      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();
      expect(find.byKey(HomePage.pageKey), findsOneWidget);
    });
  });

  group('wide navigation (900 dp and over)', () {
    testWidgets('shows a sidebar with Health records', (tester) async {
      await pumpFamilyCareApp(tester, size: wideSize);

      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.destinations, hasLength(6));
      expect(rail.selectedIndex, 0);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Health records'), findsOneWidget);
    });

    testWidgets('switches between destinations including Health records', (
      tester,
    ) async {
      await pumpFamilyCareApp(tester, size: wideSize);

      await tester.tap(find.text('Medications'));
      await tester.pumpAndSettle();
      expect(find.byKey(MedicationsPage.pageKey), findsOneWidget);

      await tester.tap(find.text('Health records'));
      await tester.pumpAndSettle();
      expect(find.byKey(HealthRecordsPage.pageKey), findsOneWidget);

      await tester.tap(find.text('Family'));
      await tester.pumpAndSettle();
      expect(find.byKey(FamilyPage.pageKey), findsOneWidget);
    });
  });
}
