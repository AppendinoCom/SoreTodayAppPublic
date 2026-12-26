import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/features/common/choices/choice_group.dart';
import 'package:soretoday/features/common/choices/value_row.dart';
import 'package:soretoday/features/common/option_sheet.dart';

import 'choices_harness.dart';

class _Goal extends StatefulWidget {
  const _Goal();

  @override
  State<_Goal> createState() => _GoalState();
}

class _GoalState extends State<_Goal> {
  var goal = 'Build muscle';

  @override
  Widget build(BuildContext context) => ChoiceGroup(
    children: [
      ValueRow(
        key: const Key('goal'),
        label: 'What do you train for?',
        value: goal,
        onTap: () async {
          final picked = await pickOne<String>(
            context,
            title: 'Goal',
            selected: goal,
            options: const [
              SheetOption('Build muscle', 'Build muscle'),
              SheetOption('Get stronger', 'Get stronger'),
            ],
          );
          if (picked != null) setState(() => goal = picked);
        },
      ),
    ],
  );
}

void main() {
  testWidgets('shows the value and changes it through the list', (
    tester,
  ) async {
    await pumpChoice(tester, const _Goal());
    expect(find.text('Build muscle'), findsOneWidget);
    expect(
      find.bySemanticsLabel('What do you train for?, Build muscle'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('goal')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get stronger'));
    await tester.pumpAndSettle();
    expect(find.text('Get stronger'), findsOneWidget);
    expect(find.text('Build muscle'), findsNothing);
  });

  for (final brightness in Brightness.values) {
    testWidgets('label and value stay readable at the largest text, '
        '${brightness.name}', (tester) async {
      await pumpChoice(
        tester,
        const _Goal(),
        textScale: 3.1,
        brightness: brightness,
      );
      expect(tester.takeException(), isNull);
      final label = tester.getRect(find.text('What do you train for?'));
      final value = tester.getRect(find.text('Build muscle'));
      // Stacked: the value sits under the label.
      expect(value.top, greaterThanOrEqualTo(label.bottom - 1));
    });
  }
}
