import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'reveal.dart';

/// Picks [label] (`Ride outside`, `Rowing machine`) in the activity
/// sheet's What: one of its rows, else from "More activities".
Future<void> pickActivity(WidgetTester tester, String label) async {
  final row = find.descendant(
    of: find.byKey(const ValueKey('act_sheet')),
    matching: find.text(label),
  );
  if (row.evaluate().isEmpty) {
    await reveal(tester, find.byKey(const ValueKey('act_more')));
    await tester.tap(find.byKey(const ValueKey('act_more')));
    await tester.pumpAndSettle();
    await reveal(tester, find.text(label).last);
    await tester.tap(find.text(label).last);
  } else {
    await reveal(tester, row);
    await tester.tap(row);
  }
  await tester.pumpAndSettle();
}

/// Picks the day [label] (`Wednesday 9 December`, `Today · Saturday 5
/// December`) from the activity sheet's When.
Future<void> pickActivityDay(WidgetTester tester, String label) async {
  await reveal(tester, find.byKey(const ValueKey('act_when')));
  await tester.tap(find.byKey(const ValueKey('act_when')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}
