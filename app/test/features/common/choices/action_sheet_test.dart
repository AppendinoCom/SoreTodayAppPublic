import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/features/common/choices/action_sheet.dart';

import 'choices_harness.dart';

enum _Act { edit, delete }

void main() {
  testWidgets('opens from the bottom, closes on a pick and says which', (
    tester,
  ) async {
    _Act? picked;
    await pumpChoice(
      tester,
      Align(
        alignment: Alignment.topRight,
        child: ActionSheetButton<_Act>(
          key: const Key('more'),
          tooltip: 'More',
          title: 'Push day',
          onSelected: (action) => picked = action,
          actions: () => const [
            SheetAction(value: _Act.edit, icon: Icons.edit, label: 'Edit'),
            SheetAction(
              value: _Act.delete,
              icon: Icons.delete,
              label: 'Delete',
              isDestructive: true,
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('more')));
    await tester.pumpAndSettle();
    expect(find.text('Push day'), findsOneWidget);
    final screen = tester.getSize(find.byType(MaterialApp));
    // The rows sit in the lower part of the screen, not by the button.
    expect(
      tester.getTopLeft(find.text('Edit')).dy,
      greaterThan(screen.height / 2),
    );
    expect(tester.getTopLeft(find.text('Edit')).dx, lessThan(screen.width / 3));

    final delete = tester.widget<Text>(find.text('Delete'));
    final edit = tester.widget<Text>(find.text('Edit'));
    expect(delete.style?.color, isNot(edit.style?.color));
    expect(delete.style?.color, appTheme(Brightness.light).colorScheme.error);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(picked, _Act.delete);
    expect(find.text('Edit'), findsNothing);
  });

  testWidgets('leaving the sheet picks nothing', (tester) async {
    _Act? picked;
    await pumpChoice(
      tester,
      ActionSheetButton<_Act>(
        key: const Key('more'),
        tooltip: 'More',
        onSelected: (action) => picked = action,
        actions: () => const [SheetAction(value: _Act.edit, label: 'Edit')],
      ),
    );
    await tester.tap(find.byKey(const Key('more')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsNothing);
    expect(picked, isNull);
  });
}
