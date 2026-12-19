import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/app_status.dart';
import 'package:app_medicament/core/widgets/status_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows icon, label, and status color for Taken', (tester) async {
    final semantics = tester.ensureSemantics();

    await pumpLocalizedWidget(
      tester,
      const StatusChip(status: AppStatus.taken),
    );

    expect(find.text('Taken'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.bySemanticsLabel('Taken'), findsOneWidget);

    final icon = tester.widget<Icon>(find.byIcon(Icons.check_circle));
    final context = tester.element(find.byType(StatusChip));
    expect(icon.color, AppThemeExtension.of(context).statusColors.taken);
    semantics.dispose();
  });

  testWidgets('shows Not confirmed with the unconfirmed status color', (
    tester,
  ) async {
    await pumpLocalizedWidget(
      tester,
      const StatusChip(status: AppStatus.notConfirmed),
    );

    expect(find.text('Not confirmed'), findsOneWidget);
    expect(find.byIcon(Icons.help_outline), findsOneWidget);

    final icon = tester.widget<Icon>(find.byIcon(Icons.help_outline));
    final context = tester.element(find.byType(StatusChip));
    expect(icon.color, AppThemeExtension.of(context).statusColors.unconfirmed);
  });

  testWidgets('renders every status with an icon and a label', (tester) async {
    for (final status in AppStatus.values) {
      await pumpLocalizedWidget(tester, StatusChip(status: status));

      expect(find.byType(StatusChip), findsOneWidget);
      expect(find.byIcon(status.icon), findsOneWidget);
      final context = tester.element(find.byType(StatusChip));
      expect(
        find.text(status.label(AppLocalizations.of(context))),
        findsOneWidget,
      );
    }
  });
}
