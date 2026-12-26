import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/cardio/target_range.dart';
import 'package:soretoday/features/cardio/cardio.dart';

final _zones = HeartZones([118, 136, 154, 172]);

Future<void> _pump(WidgetTester tester, {int? bpm, ZoneSpan? target}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: appTheme(Brightness.dark),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 320,
            child: ZoneRow(
              zones: _zones,
              bpm: bpm,
              label: (zone) => 'ZONE $zone',
              height: 48,
              target: target,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the target bracket spans the blocks of its zones, the wide '
      'current one included', (tester) async {
    await _pump(tester, bpm: 160, target: (from: 3, to: 4));
    final bracket = tester.getRect(find.byKey(const Key('zone_target')));
    final three = tester.getRect(find.byKey(const Key('zone_block_3')));
    final four = tester.getRect(find.byKey(const Key('zone_block_4')));
    expect(bracket.left, moreOrLessEquals(three.left));
    expect(bracket.right, moreOrLessEquals(four.right));
    expect(bracket.bottom, lessThanOrEqualTo(four.top), reason: 'above');
    expect(find.text('ZONE 4'), findsOneWidget);
  });

  testWidgets('without a target there is no bracket and no room for one', (
    tester,
  ) async {
    await _pump(tester, bpm: 160);
    expect(find.byKey(const Key('zone_target')), findsNothing);
    final row = tester.getSize(find.byKey(const Key('zone_row')));
    await _pump(tester, bpm: 160, target: (from: 2, to: 2));
    final withTarget = tester.getSize(find.byKey(const Key('zone_row')));
    expect(withTarget.height, greaterThan(row.height));
  });
}
