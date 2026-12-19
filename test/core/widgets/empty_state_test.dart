import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows title, message, and action callback', (tester) async {
    var tapped = false;

    await pumpLocalizedWidget(
      tester,
      EmptyState(
        title: 'No tasks yet',
        message: 'Add a task to share the work.',
        actionLabel: 'Add task',
        onAction: () => tapped = true,
      ),
    );

    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.text('Add a task to share the work.'), findsOneWidget);
    expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);

    await tester.tap(find.text('Add task'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('hides the action when no callback is given', (tester) async {
    await pumpLocalizedWidget(
      tester,
      const EmptyState(
        message: 'Nothing here yet.',
        actionLabel: 'Hidden action',
      ),
    );

    expect(find.text('Nothing here yet.'), findsOneWidget);
    expect(find.text('Hidden action'), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });
}
