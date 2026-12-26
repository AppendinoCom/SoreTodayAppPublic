/// One drawing step of the mark: a move, a line, a cubic curve or a close.
/// [points] holds the step's x, y pairs in mark units (y grows downwards).
class MarkStep {
  const MarkStep(this.kind, this.points);

  final MarkStepKind kind;
  final List<double> points;
}

enum MarkStepKind { move, line, cubic, close }

/// The steps of a shape and the box around its points.
class MarkShape {
  MarkShape._(this.steps, this.left, this.top, this.right, this.bottom);

  /// Reads absolute SVG path data made of M, L, C and Z commands, as
  /// app/tool/brand/render_brand.py writes it.
  factory MarkShape.parse(String data) {
    final tokens = RegExp(r'[MLCZ]|-?\d+(?:\.\d+)?')
        .allMatches(data)
        .map((m) => m.group(0)!)
        .toList();
    final steps = <MarkStep>[];
    var i = 0;
    while (i < tokens.length) {
      final kind = switch (tokens[i++]) {
        'M' => MarkStepKind.move,
        'L' => MarkStepKind.line,
        'C' => MarkStepKind.cubic,
        'Z' => MarkStepKind.close,
        final other => throw FormatException('Unknown path command $other'),
      };
      final count = switch (kind) {
        MarkStepKind.cubic => 6,
        MarkStepKind.close => 0,
        _ => 2,
      };
      final points = [
        for (var k = 0; k < count; k++) double.parse(tokens[i + k]),
      ];
      i += count;
      steps.add(MarkStep(kind, points));
    }
    return MarkShape._fromSteps(steps);
  }

  factory MarkShape._fromSteps(List<MarkStep> steps) {
    final xs = [
      for (final s in steps)
        for (var k = 0; k < s.points.length; k += 2) s.points[k],
    ];
    final ys = [
      for (final s in steps)
        for (var k = 1; k < s.points.length; k += 2) s.points[k],
    ];
    double min(List<double> v) => v.reduce((a, b) => a < b ? a : b);
    double max(List<double> v) => v.reduce((a, b) => a > b ? a : b);
    return MarkShape._(steps, min(xs), min(ys), max(xs), max(ys));
  }

  final List<MarkStep> steps;
  final double left;
  final double top;
  final double right;
  final double bottom;

  double get centerX => (left + right) / 2;
}
