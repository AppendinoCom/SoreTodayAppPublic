import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/features/common/button_pair.dart';

import 'choices/choices_harness.dart';

/// Where the glyphs of [text] are drawn on screen, on how many lines, and
/// how wide the whole label would be on one line.
({Rect ink, int lines, double whole}) _ink(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.text(text), matching: find.byType(RichText)),
  );
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: text.length),
  );
  final origin = paragraph.localToGlobal(Offset.zero);
  final rect = boxes
      .map((box) => box.toRect().shift(origin))
      .reduce((a, b) => a.expandToInclude(b));
  return (
    ink: rect,
    lines: boxes.map((box) => box.top).toSet().length,
    whole: paragraph.getMaxIntrinsicWidth(double.infinity),
  );
}

void _expectCentredOneLine(WidgetTester tester, String label, Type button) {
  final ink = _ink(tester, label);
  final box = tester.getRect(
    find.ancestor(of: find.text(label), matching: find.byType(button)),
  );
  expect(ink.lines, 1, reason: '"$label" is on one line');
  expect(
    ink.ink.width,
    moreOrLessEquals(ink.whole, epsilon: 1),
    reason: '"$label" is drawn whole',
  );
  expect(ink.ink.left, greaterThanOrEqualTo(box.left));
  expect(ink.ink.right, lessThanOrEqualTo(box.right));
  expect(ink.ink.center.dx, moreOrLessEquals(box.center.dx, epsilon: 1));
}

Widget _pair(String primary, String secondary) => Padding(
  // The card's own padding, as on the Workouts tab.
  padding: const EdgeInsets.all(16),
  child: ButtonPair(
    primaryLabel: primary,
    onPrimary: () {},
    secondaryLabel: secondary,
    onSecondary: () {},
  ),
);

void main() {
  testWidgets('a label too long for half the width is not cut off centre', (
    tester,
  ) async {
    // The Workouts tab's empty My routines: "Browse templates" used to lose
    // its second word and sit left of centre.
    await pumpChoice(tester, _pair('New routine', 'Browse templates'));
    _expectCentredOneLine(tester, 'New routine', FilledButton);
    _expectCentredOneLine(tester, 'Browse templates', OutlinedButton);
  });

  testWidgets('short labels sit side by side, each in its centre', (
    tester,
  ) async {
    await pumpChoice(tester, _pair('New', 'Browse'));
    final primary = tester.getRect(find.byType(FilledButton));
    final secondary = tester.getRect(find.byType(OutlinedButton));
    expect(primary.top, secondary.top);
    _expectCentredOneLine(tester, 'New', FilledButton);
    _expectCentredOneLine(tester, 'Browse', OutlinedButton);
  });

  testWidgets('at large text both stay whole and centred', (tester) async {
    await pumpChoice(tester, _pair('New', 'Browse'), textScale: 2);
    _expectCentredOneLine(tester, 'Browse', OutlinedButton);
  });

  test('labels fit side by side only with room for their padding', () {
    expect(labelsFitSideBySide(311, [80, 80]), isTrue);
    expect(labelsFitSideBySide(311, [80, 140]), isFalse);
  });
}
