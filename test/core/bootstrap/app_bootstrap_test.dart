import 'package:app_medicament/core/bootstrap/app_bootstrap.dart';
import 'package:app_medicament/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows loading then a retryable configuration error', (
    tester,
  ) async {
    await tester.pumpWidget(const AppBootstrap(config: AppConfig()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading'), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text("Couldn't start the app"), findsOneWidget);
    expect(
      find.text(
        "The app isn't configured yet. Check the setup steps and try again.",
      ),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't start the app"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
