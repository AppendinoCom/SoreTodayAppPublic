import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/features/common/choices/choice_pager.dart';

import 'choices_harness.dart';

class _Weeks extends StatefulWidget {
  const _Weeks();

  @override
  State<_Weeks> createState() => _WeeksState();
}

class _WeeksState extends State<_Weeks> {
  var week = 1;

  @override
  Widget build(BuildContext context) => ChoicePager(
    title: 'Week $week of 3',
    subtitle: 'Normal week',
    onPrevious: week > 1 ? () => setState(() => week--) : null,
    onNext: week < 3 ? () => setState(() => week++) : null,
  );
}

void main() {
  testWidgets('steps one at a time and stops at the ends', (tester) async {
    await pumpChoice(tester, const _Weeks());
    expect(find.text('Week 1 of 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pager_previous')));
    await tester.pump();
    expect(find.text('Week 1 of 3'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('pager_next')));
      await tester.pump();
    }
    expect(find.text('Week 3 of 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pager_previous')));
    await tester.pump();
    expect(find.text('Week 2 of 3'), findsOneWidget);
  });

  testWidgets('the arrows are named for screen readers', (tester) async {
    await pumpChoice(tester, const _Weeks());
    expect(find.bySemanticsLabel('Previous'), findsOneWidget);
    expect(find.bySemanticsLabel('Next'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('fits at the largest text, ${brightness.name}', (tester) async {
      await pumpChoice(
        tester,
        const _Weeks(),
        textScale: 3.1,
        brightness: brightness,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
