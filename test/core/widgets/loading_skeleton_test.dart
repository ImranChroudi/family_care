import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('renders a sized skeleton with the loading semantic label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await pumpLocalizedWidget(
      tester,
      const LoadingSkeleton(width: 120, height: 20),
    );

    expect(find.byType(LoadingSkeleton), findsOneWidget);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(tester.getSize(find.byType(LoadingSkeleton)), const Size(120, 20));

    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(LoadingSkeleton),
        matching: find.byType(Container),
      ),
    );
    final decoration = container.decoration! as BoxDecoration;
    final context = tester.element(find.byType(LoadingSkeleton));
    final theme = Theme.of(context);
    expect(decoration.color, theme.colorScheme.surfaceContainerHighest);
    expect(
      decoration.borderRadius,
      BorderRadius.circular(AppThemeExtension.of(context).inputRadius),
    );
    semantics.dispose();
  });
}
