import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/common/layout/window_shape.dart';
import 'package:soretoday/features/workout/workout_exercise_list.dart';

import '../../../support/duo.dart';

void main() {
  test('iPhone Duo is narrow closed, tall upright and wide on its side', () {
    WindowShape shapeOf(Posture posture) => WindowShape.fromSize(posture.size);
    expect(shapeOf(Posture.closed), WindowShape.narrow);
    expect(shapeOf(Posture.openUpright), WindowShape.tall);
    expect(shapeOf(Posture.openLying), WindowShape.wide);
  });

  test('every phone stays one column, also on its side', () {
    for (final size in const [
      Size(402, 874),
      Size(440, 956),
      Size(874, 402),
      Size(956, 440),
    ]) {
      expect(WindowShape.fromSize(size), WindowShape.narrow, reason: '$size');
    }
  });

  test('exercises pair up in order around one with a row of its own', () {
    List<List<int>> rows(int count, {required int open}) => pairedRows([
      for (var i = 1; i <= count; i++) i,
    ], isWide: (i) => i == open);

    expect(rows(5, open: 1), [
      [1],
      [2, 3],
      [4, 5],
    ]);
    expect(rows(5, open: 2), [
      [1],
      [2],
      [3, 4],
      [5],
    ]);
    expect(rows(4, open: 0), [
      [1, 2],
      [3, 4],
    ]);
  });
}
