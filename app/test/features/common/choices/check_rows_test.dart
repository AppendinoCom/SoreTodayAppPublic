import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/features/common/choices/check_rows.dart';

import 'choices_harness.dart';

void main() {
  Widget rows(Set<int> on, ValueChanged<int> onTap) => StatefulBuilder(
    builder: (context, setState) => CheckRows<int>(
      values: const [5, 10, 15],
      isOn: on.contains,
      labelOf: (v) => '$v kg',
      onTap: (v) => setState(() => onTap(v)),
      keyPrefix: 'w',
    ),
  );

  testWidgets('a tap turns a value on and off, and the tick shows it', (
    tester,
  ) async {
    final on = {10};
    await pumpChoice(
      tester,
      rows(on, (v) => on.contains(v) ? on.remove(v) : on.add(v)),
    );
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.tap(find.byKey(const Key('w_5')));
    await tester.pumpAndSettle();
    expect(on, {5, 10});
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('w_10')));
    await tester.pumpAndSettle();
    expect(on, {5});
    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byKey(const Key('w_5'))),
      matchesSemantics(
        label: '5 kg',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('rows fit at the largest text, in the dark', (tester) async {
    await pumpChoice(
      tester,
      rows({5}, (_) {}),
      textScale: 3,
      brightness: Brightness.dark,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('15 kg'), findsOneWidget);
  });
}
