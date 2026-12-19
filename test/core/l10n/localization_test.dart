import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('English locale renders left-to-right with English labels', (
    tester,
  ) async {
    await pumpFamilyCareApp(tester, locale: const Locale('en'));

    expect(
      Directionality.of(tester.element(find.byKey(HomePage.pageKey))),
      TextDirection.ltr,
    );
    expect(find.text('Medications'), findsOneWidget);
    expect(find.text('الأدوية'), findsNothing);
  });

  testWidgets('Arabic locale renders right-to-left with Arabic labels', (
    tester,
  ) async {
    await pumpFamilyCareApp(tester, locale: const Locale('ar'));

    expect(
      Directionality.of(tester.element(find.byKey(HomePage.pageKey))),
      TextDirection.rtl,
    );
    expect(find.text('الأدوية'), findsOneWidget);
    expect(find.text('الرئيسية'), findsWidgets);
    expect(find.text('Medications'), findsNothing);
  });
}
