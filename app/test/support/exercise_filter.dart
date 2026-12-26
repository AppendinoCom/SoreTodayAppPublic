import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Something in the open filter sheet (or a list pushed inside it).
Finder inFilter(String text) =>
    find.descendant(of: find.byType(BottomSheet), matching: find.text(text));

/// Opens the filter sheet of an exercise list.
Future<void> openFilter(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('exercise_filter_button')));
  await tester.pumpAndSettle();
}

/// Taps [key] inside the open filter sheet, scrolled into view first.
Future<void> tapInFilter(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

/// Closes the open filter sheet with Done.
Future<void> filterDone(WidgetTester tester) =>
    tapInFilter(tester, const Key('exercise_filter_done'));

/// Shows the exercises of [scope] (`all`, `used`, `mine`, `library`).
Future<void> showScope(WidgetTester tester, String scope) async {
  await openFilter(tester);
  await tapInFilter(tester, Key('exercise_scope_$scope'));
  await filterDone(tester);
}

/// Ticks the muscle named [label] (or `All muscles`, which unticks every
/// one) in the list pushed inside the filter sheet, goes back and closes
/// the sheet.
Future<void> pickMuscle(WidgetTester tester, String label) async {
  await openFilter(tester);
  await tapInFilter(tester, const Key('exercise_filter_muscle'));
  final option = inFilter(label);
  await tester.scrollUntilVisible(
    option,
    200,
    scrollable: find
        .descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        )
        .last,
  );
  await tester.tap(option);
  await tester.pumpAndSettle();
  await tapInFilter(tester, const Key('choice_list_back'));
  await filterDone(tester);
}
