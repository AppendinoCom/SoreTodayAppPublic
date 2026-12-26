import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/launch/brand_mark_shapes.dart';
import 'package:soretoday/features/launch/mark_path.dart';

void main() {
  test('reads moves, lines, curves and closes with their box', () {
    final shape = MarkShape.parse('M1 2L10 2C10 5 8 9.5 1 9Z');
    expect(shape.steps.map((s) => s.kind), [
      MarkStepKind.move,
      MarkStepKind.line,
      MarkStepKind.cubic,
      MarkStepKind.close,
    ]);
    expect(shape.steps[2].points, [10, 5, 8, 9.5, 1, 9]);
    expect([shape.left, shape.top, shape.right, shape.bottom], [1, 2, 10, 9.5]);
  });

  test('rejects commands the brand tool never writes', () {
    expect(() => MarkShape.parse('M0 0Q1 1 2 2Z'), throwsFormatException);
  });

  test('the brand mark is a flame with a kettlebell at its foot', () {
    final flame = MarkShape.parse(flamePathData);
    final kettlebell = MarkShape.parse(kettlebellPathData);
    bool closes(MarkShape s) => s.steps.last.kind == MarkStepKind.close;
    expect(closes(flame) && closes(kettlebell), isTrue);
    // The box counts curve handles, which may stick out a little.
    for (final s in [flame, kettlebell]) {
      expect(s.left, greaterThan(-8));
      expect(s.top, greaterThan(-8));
      expect(s.right, lessThan(brandMarkWidth + 8));
      expect(s.bottom, lessThan(brandMarkHeight + 8));
    }
    expect(flame.top, lessThan(kettlebell.top));
    expect(kettlebell.bottom, closeTo(brandMarkHeight, 8));
  });
}
