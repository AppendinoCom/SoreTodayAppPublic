import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// One score as an open ring: the track, the part filled by [value]
/// (0–100) and the number in the middle. Without a value the ring is drawn
/// empty and [center] (a counter, or nothing) takes the number's place.
class WellnessDial extends StatelessWidget {
  const WellnessDial({
    required this.color,
    required this.track,
    this.value,
    this.center,
    this.size = 92,
    this.target,
    super.key,
  });

  final Color color;
  final Color track;
  final int? value;
  final String? center;
  final double size;

  /// A range to aim for (0–100), drawn on the track (the Strain target).
  final ({double low, double high})? target;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final value = this.value;
    final big = size > 120;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _DialPainter(
          color: color,
          track: track,
          fill: value == null ? 0 : value.clamp(0, 100) / 100,
          stroke: big ? 18 : 11,
          target: target,
        ),
        child: Center(
          child: value != null
              ? Text(
                  '$value',
                  style: (big ? AppText.big : AppText.screenTitle).copyWith(
                    color: c.tx,
                    fontSize: big ? 64 : 30,
                    height: 1,
                  ),
                )
              : Text(
                  center ?? '–',
                  style: AppText.cardTitle.copyWith(color: c.mu),
                ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.color,
    required this.track,
    required this.fill,
    required this.stroke,
    this.target,
  });

  final Color color;
  final Color track;
  final double fill;
  final double stroke;
  final ({double low, double high})? target;

  /// The ring leaves a gap at the bottom: it starts at 135° and runs 270°.
  static const _start = math.pi * 3 / 4;
  static const _sweep = math.pi * 3 / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    Paint paint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, _start, _sweep, false, paint(track));
    if (target case (:final low, :final high)) {
      final from = low.clamp(0, 100) / 100;
      final to = high.clamp(0, 100) / 100;
      canvas.drawArc(
        rect,
        _start + _sweep * from,
        _sweep * (to - from),
        false,
        paint(color.withValues(alpha: 0.3))..strokeCap = StrokeCap.butt,
      );
    }
    if (fill > 0) {
      canvas.drawArc(rect, _start, _sweep * fill, false, paint(color));
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.color != color ||
      old.track != track ||
      old.fill != fill ||
      old.stroke != stroke ||
      old.target != target;
}

/// A dial with its name and one short line under it.
class LabelledDial extends StatelessWidget {
  const LabelledDial({
    required this.dial,
    required this.name,
    required this.line,
    required this.lineColor,
    this.onTap,
    super.key,
  });

  final WellnessDial dial;
  final String name;
  final String line;
  final Color lineColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            dial,
            const SizedBox(height: 6),
            Text(name, style: AppText.cardTitleSm.copyWith(color: c.tx)),
            Text(
              line,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: AppText.caption.copyWith(color: lineColor),
            ),
          ],
        ),
      ),
    );
  }
}
