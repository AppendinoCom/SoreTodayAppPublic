import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/features/common/choices/choice_group.dart';
import 'package:soretoday/features/common/choices/stepper_row.dart';

import 'choices_harness.dart';

class _Cardio extends StatefulWidget {
  const _Cardio();

  @override
  State<_Cardio> createState() => _CardioState();
}

class _CardioState extends State<_Cardio> {
  int? count;

  @override
  Widget build(BuildContext context) => ChoiceGroup(
    children: [
      StepperRow<int?>(
        key: const ValueKey('cardio'),
        label: 'Cardio sessions a week',
        hint: 'Suggested picks the number for your goal',
        values: const [null, 0, 1, 2],
        value: count,
        labelOf: (v) => v == null ? 'Suggested' : '$v',
        onChanged: (v) => setState(() => count = v),
      ),
    ],
  );
}

void main() {
  testWidgets('steps through the values in order and stops at the ends', (
    tester,
  ) async {
    await pumpChoice(tester, const _Cardio());
    final minus = find.byKey(const ValueKey('cardio_minus'));
    final plus = find.byKey(const ValueKey('cardio_plus'));
    expect(find.text('Suggested'), findsOneWidget);
    await tester.tap(minus);
    await tester.pump();
    expect(find.text('Suggested'), findsOneWidget);
    for (final expected in ['0', '1', '2', '2']) {
      await tester.tap(plus);
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('cardio_value'))).data,
        expected,
      );
    }
    await tester.tap(minus);
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('screen readers hear the value and can step it', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpChoice(tester, const _Cardio());
    final node = tester.getSemantics(find.byType(StepperRow<int?>));
    expect(node.label, 'Cardio sessions a week');
    expect(node.value, 'Suggested');
    expect(node.increasedValue, '0');
    handle.dispose();
  });

  testWidgets('fits at the largest text', (tester) async {
    await pumpChoice(tester, const _Cardio(), textScale: 3.1);
    expect(tester.takeException(), isNull);
    expect(find.text('Suggested'), findsOneWidget);
  });
}
