import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/common/glass/reveal.dart';

/// [WidgetTester.ensureVisible], then clear of the floating bars: the
/// stock call may park the widget beneath the glass header.
Future<void> revealClear(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await _clear(tester, finder);
}

/// [WidgetTester.scrollUntilVisible], then clear of the floating bars.
Future<void> scrollClear(
  WidgetTester tester,
  Finder finder,
  double delta, {
  Finder? scrollable,
  int maxScrolls = 50,
  Duration duration = const Duration(milliseconds: 50),
}) async {
  await tester.scrollUntilVisible(
    finder,
    delta,
    scrollable: scrollable,
    maxScrolls: maxScrolls,
    duration: duration,
  );
  await _clear(tester, finder);
}

Future<void> _clear(WidgetTester tester, Finder finder) async {
  // Kept, not looked up again after each scroll: an empty widget at the very
  // edge of the list counts as offstage there and would not be found.
  var element = tester.element(finder);
  for (final policy in [
    ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    ScrollPositionAlignmentPolicy.keepVisibleAtStart,
  ]) {
    if (!element.mounted) element = tester.element(finder);
    await revealUnderBars(element, policy: policy);
    await tester.pump();
  }
}
