import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The window of iPhone Duo as measured on its simulator, and a plain
/// iPhone to compare with.
enum Posture {
  closed(Size(466, 678), EdgeInsets.only(right: 84, bottom: 34)),
  openUpright(Size(669, 951), EdgeInsets.only(top: 82, bottom: 34)),
  openLying(Size(951, 669), EdgeInsets.only(right: 84, bottom: 34)),
  iPhone(Size(402, 874), EdgeInsets.only(top: 62, bottom: 34));

  const Posture(this.size, this.padding);

  final Size size;
  final EdgeInsets padding;

  /// Where the system's strip starts, and with it the end of the content.
  double get contentRight => size.width - padding.right;
}

/// Puts the app in the window of [posture], as opening, closing or turning
/// the phone does while it runs.
Future<void> fold(WidgetTester tester, Posture posture) async {
  const ratio = 3.0;
  final insets = FakeViewPadding(
    left: posture.padding.left * ratio,
    top: posture.padding.top * ratio,
    right: posture.padding.right * ratio,
    bottom: posture.padding.bottom * ratio,
  );
  tester.view.devicePixelRatio = ratio;
  tester.view.physicalSize = posture.size * ratio;
  tester.view.padding = insets;
  tester.view.viewPadding = insets;
  addTearDown(tester.view.reset);
  await tester.pumpAndSettle();
}
