import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/choices/choice_progress.dart';
import '../../domain/model/choice_scale.dart';
import '../common/choices/choice_look.dart';
import '../common/formatting.dart';

/// The hardest value of each workout as steps on the list: one row per
/// value, the hardest at the top, one column per workout (the latest
/// [maxPoints]), the reps above each dot.
class ChoiceStepChart extends StatelessWidget {
  const ChoiceStepChart({
    required this.points,
    required this.scale,
    this.maxPoints = 12,
    super.key,
  });

  /// Oldest first.
  final List<ChoiceSet> points;
  final ChoiceScale scale;
  final int maxPoints;

  static const _rowHeight = 30.0;
  static const _labelWidth = 84.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final shown = points.length > maxPoints
        ? points.sublist(points.length - maxPoints)
        : points;
    final easiestFirst = scale.easiestFirst;
    // Rows from one below the easiest used to one above the hardest used,
    // so a long list keeps to what matters.
    final low = math.max(
      0,
      shown.map((p) => p.difficulty).reduce(math.min) - 1,
    );
    final high = math.min(
      easiestFirst.length - 1,
      shown.map((p) => p.difficulty).reduce(math.max) + 1,
    );
    final rows = [for (var d = high; d >= low; d--) easiestFirst[d]];
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        SizedBox(
          height: rows.length * _rowHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: _labelWidth,
                child: Column(
                  children: [
                    for (final value in rows)
                      SizedBox(
                        height: _rowHeight,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ChoiceChipLabel(
                            label: value.label,
                            value: value,
                            style: AppText.caption.copyWith(color: c.mu),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: CustomPaint(
                  painter: _StepPainter(
                    points: shown,
                    high: high,
                    rowHeight: _rowHeight,
                    colorOf: (difficulty) =>
                        colorOfHex(easiestFirst[difficulty].color) ?? c.ac,
                    line: c.ac,
                    grid: c.divider,
                    text: AppText.caption.copyWith(color: c.tx, fontSize: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: _labelWidth, top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDay(shown.first.at, locale),
                style: AppText.caption.copyWith(color: c.mu, fontSize: 11),
              ),
              if (shown.length > 1)
                Text(
                  formatDay(shown.last.at, locale),
                  style: AppText.caption.copyWith(color: c.mu, fontSize: 11),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepPainter extends CustomPainter {
  _StepPainter({
    required this.points,
    required this.high,
    required this.rowHeight,
    required this.colorOf,
    required this.line,
    required this.grid,
    required this.text,
  });

  final List<ChoiceSet> points;
  final int high;
  final double rowHeight;
  final Color Function(int difficulty) colorOf;
  final Color line;
  final Color grid;
  final TextStyle text;

  double _y(int difficulty) => (high - difficulty + 0.5) * rowHeight;

  double _x(int index, Size size) {
    const inset = 12.0;
    if (points.length == 1) return size.width / 2;
    return inset + index * (size.width - 2 * inset) / (points.length - 1);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var row = 0; row * rowHeight < size.height; row++) {
      final y = (row + 0.5) * rowHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final path = Path();
    for (final (index, point) in points.indexed) {
      final x = _x(index, size), y = _y(point.difficulty);
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        // A step: across at the last value, then up or down to this one.
        path
          ..lineTo(x, _y(points[index - 1].difficulty))
          ..lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line.withValues(alpha: 0.6)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    for (final (index, point) in points.indexed) {
      final center = Offset(_x(index, size), _y(point.difficulty));
      canvas
        ..drawCircle(center, 6, Paint()..color = colorOf(point.difficulty))
        ..drawCircle(
          center,
          6,
          Paint()
            ..color = grid
            ..style = PaintingStyle.stroke,
        );
      final reps = point.reps;
      if (reps == null) continue;
      final label = TextPainter(
        text: TextSpan(text: '$reps', style: text),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, center - Offset(label.width / 2, label.height + 7));
    }
  }

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.points != points || old.high != high || old.line != line;
}
