import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'under_bars.dart';

/// Builds [target] in the page's vertical list if it is not built yet
/// (lazy lists leave rows far below the fold unbuilt), then scrolls it
/// into view.
Future<void> reveal(WidgetTester tester, Finder target) async {
  // A notice floats over the top of the list: throw it away first.
  await throwNoticeAway(tester);
  if (_missing(target)) {
    final list = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );
    for (final delta in [300.0, -300.0]) {
      if (!_missing(target)) break;
      try {
        await scrollClear(
          tester,
          target,
          delta,
          scrollable: list.first,
          maxScrolls: 40,
        );
      } on StateError {
        // Not that way: try the other direction.
      }
    }
  }
  await revealClear(tester, target);
  await tester.pumpAndSettle();
}

/// Whether [target] finds nothing; a `.first` finder throws instead.
bool _missing(Finder target) {
  try {
    return target.evaluate().isEmpty;
  } on StateError {
    return true;
  }
}

/// Swipes away the notice at the top, if one is shown, as the lifter would
/// before tapping what lies beneath it.
Future<void> throwNoticeAway(WidgetTester tester) async {
  final notice = find.byKey(const ValueKey('notice_text'));
  if (notice.evaluate().isEmpty) return;
  await tester.drag(notice.first, const Offset(0, -80));
  await tester.pumpAndSettle();
}
