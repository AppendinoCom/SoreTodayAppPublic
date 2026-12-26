import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A small line of [values], oldest first, with a soft fill under it and
/// a dot on the latest. Nothing is drawn with fewer than two values.
class Sparkline extends StatelessWidget {
  const Sparkline({
    required this.values,
    required this.color,
    this.width = 96,
    this.height = 40,
    super.key,
  });

  final List<double> values;
  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: width,
      height: height,
      child: values.length < 2
          ? null
          : CustomPaint(painter: _LinePainter(values, color)),
    ),
  );
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values, this.color);

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final span = high - low == 0 ? 1.0 : high - low;
    const pad = 4.0;
    Offset at(int i) => Offset(
      pad + (size.width - 2 * pad) * i / (values.length - 1),
      pad + (size.height - 2 * pad) * (1 - (values[i] - low) / span),
    );
    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    final fill = Path.from(line)
      ..lineTo(at(values.length - 1).dx, size.height)
      ..lineTo(at(0).dx, size.height)
      ..close();
    canvas
      ..drawPath(fill, Paint()..color = color.withValues(alpha: 0.12))
      ..drawPath(
        line,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(at(values.length - 1), 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.color != color || !_same(old.values, values);
}

/// Small bars of [values], oldest first; the latest in the full colour.
class MiniBars extends StatelessWidget {
  const MiniBars({
    required this.values,
    required this.color,
    this.width = 112,
    this.height = 36,
    super.key,
  });

  final List<double> values;
  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _BarsPainter(values, color)),
    ),
  );
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.values, this.color);

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final high = values.reduce(math.max);
    const gap = 4.0;
    final barWidth = (size.width - gap * (values.length - 1)) / values.length;
    for (final (i, value) in values.indexed) {
      final share = high == 0 ? 0.0 : value / high;
      final barHeight = math.max(3.0, size.height * share);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          i * (barWidth + gap),
          size.height - barHeight,
          barWidth,
          barHeight,
        ),
        const Radius.circular(3),
      );
      final last = i == values.length - 1;
      canvas.drawRRect(
        rect,
        Paint()..color = last ? color : color.withValues(alpha: 0.3),
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.color != color || !_same(old.values, values);
}

bool _same(List<double> a, List<double> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
