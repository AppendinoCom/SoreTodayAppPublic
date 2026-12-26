import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'reveal.dart';

/// Taps the minus or plus of the stepper row keyed [key] until it shows
/// [value]. A value that is not a number (`Suggested`) comes before the
/// numbers.
Future<void> stepTo(WidgetTester tester, String key, String value) async {
  final shown = find.byKey(ValueKey('${key}_value'));
  await reveal(tester, shown);
  for (var i = 0; i < 12; i++) {
    final now = tester.widget<Text>(shown).data!;
    if (now == value) return;
    final current = int.tryParse(now) ?? -1;
    final target = int.tryParse(value) ?? -1;
    final button = find.byKey(
      ValueKey(current > target ? '${key}_minus' : '${key}_plus'),
    );
    await tester.tap(button);
    await tester.pumpAndSettle();
  }
  fail('$key never showed $value');
}
