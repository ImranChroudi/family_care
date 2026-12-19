import 'package:app_medicament/core/router/app_destinations.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('app launches on Home with the five mobile destinations', (
    tester,
  ) async {
    await pumpFamilyCareApp(tester);

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.byType(NavigationRail), findsNothing);

    for (final destination in mobileDestinations) {
      final expectedIcon = destination == AppDestination.home
          ? destination.selectedIcon
          : destination.icon;
      expect(find.byIcon(expectedIcon), findsOneWidget);
    }
  });
}
