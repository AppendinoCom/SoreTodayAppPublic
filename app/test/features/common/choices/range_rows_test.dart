import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/domain/gym/weight_series.dart';
import 'package:soretoday/features/common/choices/range_rows.dart';

import 'choices_harness.dart';

class _Dumbbells extends StatefulWidget {
  const _Dumbbells(this.onList);

  final ValueChanged<List<double>> onList;

  @override
  State<_Dumbbells> createState() => _DumbbellsState();
}

class _DumbbellsState extends State<_Dumbbells> {
  var series = WeightSeries.detect([2, 4, 5.5, 6, 8, 10])!;

  @override
  Widget build(BuildContext context) => RangeRows(
    series: series,
    choices: [for (var kg = 1.0; kg <= 20; kg += 0.5) kg],
    steps: const [1, 2, 2.5],
    number: (kg) => kg == kg.roundToDouble() ? '${kg.toInt()}' : '$kg',
    unit: 'kg',
    countLabel: (count) => '$count pairs',
    onChanged: (next) {
      setState(() => series = next);
      widget.onList(next.toList());
    },
  );
}

void main() {
  test('a long preview leaves out the middle', () {
    final values = [for (var i = 2; i <= 40; i += 2) '$i'];
    expect(
      RangeRows.preview(values, 'kg'),
      '2, 4, 6, 8, 10, 12, 14 … 36, 38, 40 kg',
    );
    expect(RangeRows.preview(['2', '4'], 'kg'), '2, 4 kg');
  });

  testWidgets('shows the range, the preview and the extras', (tester) async {
    await pumpChoice(tester, _Dumbbells((_) {}));
    expect(find.bySemanticsLabel('Lightest, 2 kg'), findsOneWidget);
    expect(find.bySemanticsLabel('Heaviest, 10 kg'), findsOneWidget);
    expect(find.bySemanticsLabel('Steps of, 2 kg'), findsOneWidget);
    expect(find.text('6 pairs'), findsOneWidget);
    expect(find.text('2, 4, 5.5, 6, 8, 10 kg'), findsOneWidget);
    expect(find.text('5.5 kg'), findsOneWidget);
  });

  testWidgets('a new heaviest, a new extra and a removed one', (tester) async {
    late List<double> list;
    await pumpChoice(tester, _Dumbbells((next) => list = next));
    await tester.tap(find.byKey(const Key('range_heaviest')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('14 kg'),
      100,
      scrollable: find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.text('14 kg'));
    await tester.pumpAndSettle();
    expect(list, [2, 4, 5.5, 6, 8, 10, 12, 14]);

    await tester.tap(find.byTooltip('Remove 5.5 kg'));
    await tester.pumpAndSettle();
    expect(list, [2, 4, 6, 8, 10, 12, 14]);

    await tester.tap(find.byKey(const Key('range_add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7.5 kg'));
    await tester.pumpAndSettle();
    expect(list, [2, 4, 6, 7.5, 8, 10, 12, 14]);
  });

  testWidgets('fits at the largest text in dark mode', (tester) async {
    await pumpChoice(
      tester,
      _Dumbbells((_) {}),
      textScale: 3.1,
      brightness: Brightness.dark,
    );
    expect(tester.takeException(), isNull);
  });
}
