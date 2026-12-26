import 'dart:math' as math;
import 'dart:ui';

/// Draws one equipment glyph.
typedef GlyphDrawing = void Function(GlyphPen pen);

/// The strokes equipment glyphs are made of: one colour, one stroke
/// weight, round ends, on a 24 by 24 grid.
class GlyphPen {
  GlyphPen(this.canvas, Color color)
    : _stroke = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
      _fill = Paint()..color = color;

  final Canvas canvas;
  final Paint _stroke;
  final Paint _fill;

  void line(double x1, double y1, double x2, double y2) =>
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), _stroke);

  void box(double l, double t, double r, double b, [double radius = 1.2]) =>
      canvas.drawRRect(
        RRect.fromLTRBR(l, t, r, b, Radius.circular(radius)),
        _stroke,
      );

  /// A solid box, for small parts a stroke would blur.
  void solidBox(
    double l,
    double t,
    double r,
    double b, [
    double radius = 0.6,
  ]) => canvas.drawRRect(
    RRect.fromLTRBR(l, t, r, b, Radius.circular(radius)),
    _fill,
  );

  void circle(double x, double y, double r) =>
      canvas.drawCircle(Offset(x, y), r, _stroke);

  void dot(double x, double y, [double r = 1]) =>
      canvas.drawCircle(Offset(x, y), r, _fill);

  /// The head of a stick figure.
  void head(double x, double y) => dot(x, y, 1.9);

  void oval(double l, double t, double r, double b) =>
      canvas.drawOval(Rect.fromLTRB(l, t, r, b), _stroke);

  /// A part of the circle around ([x], [y]), from [startDegrees] turning
  /// [sweepDegrees] clockwise; 0 degrees points right.
  void arc(
    double x,
    double y,
    double r,
    double startDegrees,
    double sweepDegrees,
  ) => canvas.drawArc(
    Rect.fromCircle(center: Offset(x, y), radius: r),
    startDegrees * math.pi / 180,
    sweepDegrees * math.pi / 180,
    false,
    _stroke,
  );

  /// A cushion from ([x1], [y1]) to ([x2], [y2]): a pill [thickness] wide
  /// along that line.
  void pad(double x1, double y1, double x2, double y2, [double thickness = 3]) {
    final dx = x2 - x1;
    final dy = y2 - y1;
    final half = thickness / 2;
    canvas
      ..save()
      ..translate(x1, y1)
      ..rotate(math.atan2(dy, dx))
      ..drawRRect(
        RRect.fromLTRBR(
          -half,
          -half,
          math.sqrt(dx * dx + dy * dy) + half,
          half,
          Radius.circular(half),
        ),
        _stroke,
      )
      ..restore();
  }

  /// A line from ([x1], [y1]) with an arrowhead at ([x2], [y2]).
  void arrow(double x1, double y1, double x2, double y2, [double head = 2]) {
    final angle = math.atan2(y2 - y1, x2 - x1);
    Offset barb(double turn) => Offset(
      x2 - head * math.cos(angle + turn),
      y2 - head * math.sin(angle + turn),
    );
    line(x1, y1, x2, y2);
    path(
      Path()
        ..moveTo(barb(0.6).dx, barb(0.6).dy)
        ..lineTo(x2, y2)
        ..lineTo(barb(-0.6).dx, barb(-0.6).dy),
    );
  }

  /// An [arc] with an arrowhead where it ends.
  void arcArrow(
    double x,
    double y,
    double r,
    double startDegrees,
    double sweepDegrees, [
    double head = 2,
  ]) {
    arc(x, y, r, startDegrees, sweepDegrees);
    final end = (startDegrees + sweepDegrees) * math.pi / 180;
    final tipX = x + r * math.cos(end);
    final tipY = y + r * math.sin(end);
    // The direction the arc runs in where it ends.
    final turn = sweepDegrees.sign;
    final dx = -math.sin(end) * turn;
    final dy = math.cos(end) * turn;
    arrow(tipX - dx * 0.1, tipY - dy * 0.1, tipX, tipY, head);
  }

  void path(Path path) => canvas.drawPath(path, _stroke);

  /// Straight lines through the points [xy] (x1, y1, x2, y2, ...).
  void polyline(List<double> xy) => path(_through(xy));

  /// A closed outline through the points [xy] (x1, y1, x2, y2, ...).
  void polygon(List<double> xy) => path(_through(xy)..close());

  /// A solid shape through the points [xy] (x1, y1, x2, y2, ...).
  void solid(List<double> xy) => canvas.drawPath(_through(xy)..close(), _fill);

  /// Draws [body] turned by [degrees] around the middle of the grid.
  void turned(double degrees, void Function() body) {
    canvas
      ..save()
      ..translate(12, 12)
      ..rotate(degrees * math.pi / 180)
      ..translate(-12, -12);
    body();
    canvas.restore();
  }

  static Path _through(List<double> xy) {
    assert(xy.length >= 4 && xy.length.isEven, 'pairs of x and y');
    final path = Path()..moveTo(xy[0], xy[1]);
    for (var i = 2; i < xy.length; i += 2) {
      path.lineTo(xy[i], xy[i + 1]);
    }
    return path;
  }
}
