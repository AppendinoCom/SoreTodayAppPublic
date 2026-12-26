import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'brand_mark_shapes.dart';
import 'launch_logic.dart';
import 'mark_path.dart';

final _flame = MarkShape.parse(flamePathData);
final _kettlebell = MarkShape.parse(kettlebellPathData);

/// Fire colours the flame burns in before it cools into the mark's colour.
const _fireTip = Color(0xFFFFC24A);
const _fireBody = Color(0xFFF2672E);

/// Draws one [LaunchFrame] of the mark, centred, [markHeight] tall.
class LaunchMarkPainter extends CustomPainter {
  const LaunchMarkPainter({
    required this.frame,
    required this.color,
    required this.markHeight,
  });

  final LaunchFrame frame;
  final Color color;
  final double markHeight;

  double get _scale => markHeight / brandMarkHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final s = _scale;
    final origin = Offset(
      (size.width - brandMarkWidth * s) / 2,
      (size.height - brandMarkHeight * s) / 2,
    );
    canvas
      ..save()
      ..translate(origin.dx, origin.dy)
      ..scale(s);
    if (frame.flameRise > 0) _paintFlame(canvas);
    if (frame.sparks != null) _paintSparks(canvas, frame.sparks!);
    // The fall starts with the kettlebell's top just above the screen.
    final fallFrom = origin.dy / s + _kettlebell.bottom;
    _paintKettlebell(canvas, -frame.drop * fallFrom);
    canvas.restore();
  }

  void _paintFlame(Canvas canvas) {
    final rise = frame.flameRise;
    final baseX = _flame.centerX;
    final baseY = _flame.bottom;
    final path = _path(_flame, (x, y) {
      // 1 at the tallest tip, 0 at the base: the tips flicker the most.
      final up = (baseY - y) / (baseY - _flame.top);
      final wave = frame.flicker * up;
      final dx =
          wave * 16 * math.sin(frame.flickerPhase + y * 0.035) +
          wave * 6 * math.sin(frame.flickerPhase * 1.7 + x * 0.05);
      final dy = wave * 10 * math.sin(frame.flickerPhase * 1.3 + x * 0.03);
      return Offset(
        baseX + (x + dx - baseX) * (0.55 + 0.45 * math.min(rise, 1)),
        baseY + (y + dy - baseY) * rise,
      );
    });
    // The fire cools from the base up: the green line climbs to the tips,
    // so the colours never mix into a muddy middle.
    final line = (-0.25 + 1.5 * frame.heat).clamp(0.0, 1.0);
    final paint = Paint()
      // With a shader only the colour's alpha counts: a soft start.
      ..color = Color.fromRGBO(0, 0, 0, math.min(1, rise * 3))
      ..shader = ui.Gradient.linear(
        // The gradient grows with the flame, so a young flame is all fire.
        Offset(0, baseY - (baseY - _flame.top) * math.max(rise, 0.05)),
        Offset(0, baseY),
        [_fireTip, _fireBody, color, color],
        [0, (line - 0.16).clamp(0.0, 1.0), line, 1],
      );
    canvas.drawPath(path, paint);
  }

  void _paintSparks(Canvas canvas, double t) {
    final fade = 1 - t;
    final paint = Paint()..color = _fireTip.withValues(alpha: fade);
    for (var i = 0; i < _sparkAngles.length; i++) {
      final angle = _sparkAngles[i];
      final speed = 150 + 60 * ((i * 37) % 5) / 4;
      // They start at the kettlebell's rim, not in a clump under it.
      final reach = 70 + speed * t;
      final x = _kettlebell.centerX + math.cos(angle) * reach;
      final y =
          _kettlebell.bottom - math.sin(angle) * reach * 0.6 + 140 * t * t;
      canvas.drawCircle(Offset(x, y), 12 * fade + 3, paint);
    }
  }

  void _paintKettlebell(Canvas canvas, double fallOffset) {
    final pivot = Offset(_kettlebell.centerX, _kettlebell.bottom);
    canvas
      ..save()
      ..translate(pivot.dx, pivot.dy + fallOffset)
      ..rotate(frame.tilt)
      ..scale(1 + frame.squash * 0.6, 1 - frame.squash)
      ..translate(-pivot.dx, -pivot.dy);
    canvas.drawPath(_path(_kettlebell, Offset.new), Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(LaunchMarkPainter old) =>
      old.frame != frame || old.color != color || old.markHeight != markHeight;
}

/// Sparks fly up and out from under the kettlebell, both sides.
const _sparkAngles = [0.15, 0.5, 0.95, 2.2, 2.65, 3.0];

Path _path(MarkShape shape, Offset Function(double x, double y) at) {
  final path = Path()..fillType = PathFillType.evenOdd;
  for (final step in shape.steps) {
    final p = step.points;
    switch (step.kind) {
      case MarkStepKind.move:
        final o = at(p[0], p[1]);
        path.moveTo(o.dx, o.dy);
      case MarkStepKind.line:
        final o = at(p[0], p[1]);
        path.lineTo(o.dx, o.dy);
      case MarkStepKind.cubic:
        final a = at(p[0], p[1]);
        final b = at(p[2], p[3]);
        final c = at(p[4], p[5]);
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, c.dx, c.dy);
      case MarkStepKind.close:
        path.close();
    }
  }
  return path;
}
