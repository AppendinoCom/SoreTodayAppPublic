import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/common/glass/page_rail.dart';
import 'package:soretoday/features/common/glass/side_rail.dart';

import '../../../support/duo.dart';

void main() {
  SideRail? railOf(Posture posture) =>
      SideRail.fromWindow(posture.size, posture.padding);

  test('iPhone Duo has a rail closed and open on its side, not upright', () {
    expect(railOf(Posture.closed)!.isLeft, isFalse);
    expect(railOf(Posture.closed)!.top, 173);
    expect(railOf(Posture.openLying)!.isLeft, isFalse);
    expect(railOf(Posture.openLying)!.top, 121);
    expect(railOf(Posture.openUpright), isNull);
    expect(railOf(Posture.iPhone), isNull);
  });

  test('a phone on its side keeps the same room on both and has none', () {
    expect(
      SideRail.fromWindow(
        const Size(874, 402),
        const EdgeInsets.fromLTRB(62, 0, 62, 21),
      ),
      isNull,
    );
  });

  test('the strip of the left one of two apps is on the left', () {
    final rail = SideRail.fromWindow(
      const Size(475, 669),
      const EdgeInsets.only(left: 84, bottom: 34),
    );
    expect(rail!.isLeft, isTrue);
  });

  test('a button stands in line with the clock', () {
    expect(railOf(Posture.closed)!.edgeGap(48), 24);
  });

  test('buttons move closer before one is left out', () {
    expect(railFit(2, 300), (count: 2, gap: 10.0));
    final tight = railFit(4, 204);
    expect(tight.count, 4);
    expect(tight.gap, 4);
    expect(railFit(4, 150).count, 3);
    expect(railFit(4, 20).count, 0);
  });
}
