import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/features/common/choices/filter_button.dart';

import 'choices_harness.dart';

void main() {
  testWidgets('the badge counts the filters that are on', (tester) async {
    var taps = 0;
    await pumpChoice(tester, FilterButton(count: 3, onTap: () => taps++));
    expect(find.text('Filter'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.bySemanticsLabel('Filter, 3 on'), findsOneWidget);
    await tester.tap(find.byType(FilterButton));
    expect(taps, 1);
  });

  testWidgets('no badge with no filter on', (tester) async {
    await pumpChoice(tester, FilterButton(count: 0, onTap: () {}));
    expect(find.byKey(const Key('filter_button_badge')), findsNothing);
  });

  testWidgets('the summary is one line with Clear', (tester) async {
    var cleared = false;
    await pumpChoice(
      tester,
      FilterSummary(
        parts: const ['Chest', 'Dumbbell', 'A gym with a very long name'],
        onClear: () => cleared = true,
      ),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    final summary = tester.widget<Text>(
      find.byKey(const Key('filter_summary')),
    );
    expect(summary.maxLines, 1);
    await tester.tap(find.text('Clear'));
    expect(cleared, isTrue);
  });

  testWidgets('no summary without filters', (tester) async {
    await pumpChoice(tester, FilterSummary(parts: const [], onClear: () {}));
    expect(find.text('Clear'), findsNothing);
  });
}
