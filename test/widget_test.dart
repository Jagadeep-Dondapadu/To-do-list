import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:demo1/main.dart';

void main() {
  testWidgets('displays empty state and ignores blank tasks', (tester) async {
    await tester.pumpWidget(const TodoApp());

    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.text('0 active • 0 completed'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    await tester.tap(find.text('Add'));
    await tester.pump();

    expect(find.text('No tasks yet'), findsOneWidget);
  });

  testWidgets('adds, completes, filters, deletes with undo, and clears tasks',
      (tester) async {
    await tester.pumpWidget(const TodoApp());

    // Add first task using the Add button.
    await tester.enterText(find.byType(TextField), '  Buy groceries  ');
    await tester.pump();
    await tester.tap(find.text('Add'));
    await tester.pump();

    expect(find.text('Buy groceries'), findsOneWidget);
    expect(find.text('1 active • 0 completed'), findsOneWidget);

    // Add second task using keyboard submission.
    await tester.enterText(find.byType(TextField), 'Walk the dog');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(find.text('Walk the dog'), findsOneWidget);
    expect(find.text('2 active • 0 completed'), findsOneWidget);

    // Complete "Buy groceries".
    await tester.tap(find.text('Buy groceries'));
    await tester.pump();

    expect(find.text('1 active • 1 completed'), findsOneWidget);
    expect(find.text('Clear done'), findsOneWidget);

    // Filter to Active tasks only.
    await tester.tap(find.text('Active'));
    await tester.pump();

    expect(find.text('Walk the dog'), findsOneWidget);
    expect(find.text('Buy groceries'), findsNothing);

    // Filter to Completed tasks only.
    await tester.tap(find.text('Completed'));
    await tester.pump();

    expect(find.text('Buy groceries'), findsOneWidget);
    expect(find.text('Walk the dog'), findsNothing);

    // Switch back to All.
    await tester.tap(find.text('All'));
    await tester.pump();

    // Delete "Walk the dog" and restore via Undo.
    await tester.tap(find.byTooltip('Delete task').first);
    await tester.pumpAndSettle();

    expect(find.text('Walk the dog'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.text('Walk the dog'), findsOneWidget);
    expect(find.text('1 active • 1 completed'), findsOneWidget);

    // Clear completed tasks.
    await tester.tap(find.text('Clear done'));
    await tester.pumpAndSettle();

    expect(find.text('Buy groceries'), findsNothing);
    expect(find.text('Walk the dog'), findsOneWidget);
    expect(find.text('1 active • 0 completed'), findsOneWidget);
    expect(find.text('Clear done'), findsNothing);
  });
}
