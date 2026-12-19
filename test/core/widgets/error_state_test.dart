import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows localized defaults and calls onRetry', (tester) async {
    var retryCount = 0;

    await pumpLocalizedWidget(tester, ErrorState(onRetry: () => retryCount++));

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Please try again.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(retryCount, 1);
  });

  testWidgets('shows custom messages and Arabic retry label', (tester) async {
    await pumpLocalizedWidget(
      tester,
      ErrorState(
        title: 'تعذر التحميل',
        message: 'تحقق من الاتصال.',
        onRetry: () {},
      ),
      locale: const Locale('ar'),
    );

    expect(find.text('تعذر التحميل'), findsOneWidget);
    expect(find.text('تحقق من الاتصال.'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
  });
}
