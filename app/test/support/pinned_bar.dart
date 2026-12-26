import 'package:flutter_test/flutter_test.dart';

/// Scrolls [page] far down and checks that [control] in a pinned filter
/// bar came up to the top, stays there as the list goes on, and can still
/// be tapped. Gives back where it rests pinned.
Future<double> expectPinnedAfterScroll(
  WidgetTester tester,
  Finder control, {
  required Finder page,
}) async {
  final resting = tester.getTopLeft(control).dy;
  await tester.drag(page, const Offset(0, -3000));
  await tester.pumpAndSettle();
  final pinned = tester.getTopLeft(control).dy;
  expect(pinned, lessThanOrEqualTo(resting));
  expect(control.hitTestable(), findsOneWidget);
  await tester.drag(page, const Offset(0, -600));
  await tester.pumpAndSettle();
  expect(tester.getTopLeft(control).dy, pinned);
  expect(control.hitTestable(), findsOneWidget);
  return pinned;
}
