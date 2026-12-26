import 'package:app_medicament/core/firebase/firebase_startup_result.dart';
import 'package:app_medicament/core/firebase/startup_error_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows the not configured startup error', (tester) async {
    var retries = 0;

    await pumpLocalizedWidget(
      tester,
      StartupErrorScreen(
        kind: FirebaseStartupFailureKind.notConfigured,
        onRetry: () => retries++,
      ),
    );

    expect(find.text('Firebase is not configured'), findsOneWidget);
    expect(
      find.text(
        'Start the local Firebase emulators and run the app with '
        'USE_FIREBASE_EMULATORS=true.',
      ),
      findsOneWidget,
    );
    expect(find.text('Firebase failed to initialize'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(retries, 1);
  });

  testWidgets('shows the initialization failed startup error', (tester) async {
    await pumpLocalizedWidget(
      tester,
      StartupErrorScreen(
        kind: FirebaseStartupFailureKind.initializationFailed,
        onRetry: () {},
      ),
    );

    expect(find.text('Firebase failed to initialize'), findsOneWidget);
    expect(
      find.text(
        'Check that the Firebase emulators are running, then try again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Firebase is not configured'), findsNothing);
  });

  testWidgets('shows the Arabic startup error', (tester) async {
    await pumpLocalizedWidget(
      tester,
      StartupErrorScreen(
        kind: FirebaseStartupFailureKind.notConfigured,
        onRetry: () {},
      ),
      locale: const Locale('ar'),
    );

    expect(find.text('لم يتم إعداد Firebase'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
  });
}
