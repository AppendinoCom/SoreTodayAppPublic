import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/biomarker_trend.dart';
import '../../../domain/wellness/biomarkers.dart';

/// The chart of a trend page (board B2, B3): the normal band as it stood
/// on each day, then a mark a day joined by a line, or on the longer
/// ranges a bar a week. Marks on the worse side of their band are amber;
/// the latest is the strongest. With [bars] the days are bars too (Strain
/// on the Wellness trends); a [compact] chart draws no value axis.
class MarkerChart extends StatelessWidget {
  const MarkerChart({
    required this.trend,
    required this.label,
    required this.semantics,
    this.height = 190,
    this.bars = false,
    this.compact = false,
    this.color,
    super.key,
  });

  final TrendSeries trend;

  /// A number on the value axis, as the marker writes it.
  final String Function(double value) label;
  final String semantics;
  final double height;
  final bool bars;
  final bool compact;

  /// The line's colour; the accent by default.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      label: semantics,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          key: key == null ? const Key('marker_chart') : null,
          painter: _ChartPainter(
            trend: trend,
            label: label,
            bars: bars,
            compact: compact,
            colors: (
              line: color ?? c.ac,
              band: (color ?? c.ac).withValues(alpha: 0.16),
              worse: c.am,
              grid: c.bds,
              text: c.mu,
              rim: c.card,
            ),
          ),
        ),
      ),
    );
  }
}

typedef _Colors = ({
  Color line,
  Color band,
  Color worse,
  Color grid,
  Color text,
  Color rim,
});

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.trend,
    required this.label,
    required this.colors,
    required this.bars,
    required this.compact,
  });

  final TrendSeries trend;
  final String Function(double value) label;
  final _Colors colors;
  final bool bars;
  final bool compact;

  static const _top = 8.0, _bottom = 6.0;

  double get _left => compact ? 0 : 34;

  @override
  void paint(Canvas canvas, Size size) {
    final points = trend.points;
    if (points.isEmpty) return;
    final (low, high) = _bounds(points);
    final chart = Rect.fromLTRB(_left, _top, size.width, size.height - _bottom);
    double y(double v) =>
        chart.bottom - (v - low) / (high - low) * chart.height;
    final days = trend.span.days;
    final slot = chart.width / days;
    double x(TrendPoint p) =>
        chart.left + (trend.from.daysUntil(p.day) + 0.5) * slot;
    if (!compact) _grid(canvas, chart, low, high, y);
    if (trend.span.weekly) {
      _weeks(canvas, points, x, y, slot, chart.bottom);
    } else if (bars) {
      _dayBars(canvas, points, x, y, slot, chart.bottom);
    } else {
      _days(canvas, points, x, y, slot);
    }
  }

  (double, double) _bounds(List<TrendPoint> points) {
    var low = bars ? 0.0 : double.infinity, high = -double.infinity;
    for (final p in points) {
      low = math.min(low, math.min(p.value, p.range?.low ?? p.value));
      high = math.max(high, math.max(p.value, p.range?.high ?? p.value));
    }
    final pad = high == low
        ? math.max(1.0, high.abs() * 0.1)
        : (high - low) * 0.12;
    return (low - pad, high + pad);
  }

  void _grid(
    Canvas canvas,
    Rect chart,
    double low,
    double high,
    double Function(double) y,
  ) {
    final paint = Paint()
      ..color = colors.grid
      ..strokeWidth = 1;
    for (final f in const [0.2, 0.5, 0.8]) {
      final v = low + (high - low) * f;
      final at = y(v);
      for (var dx = chart.left; dx < chart.right; dx += 7) {
        canvas.drawLine(Offset(dx, at), Offset(dx + 3, at), paint);
      }
      final text = TextPainter(
        text: TextSpan(
          text: label(v),
          style: AppText.caption.copyWith(color: colors.text, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: _left - 4);
      text.paint(canvas, Offset(_left - 6 - text.width, at - text.height / 2));
    }
  }

  void _band(
    Canvas canvas,
    Iterable<(double, MarkerRange)> stops,
    double half,
    double Function(double) y,
  ) {
    final paint = Paint()..color = colors.band;
    for (final (at, range) in stops) {
      canvas.drawRect(
        Rect.fromLTRB(at - half, y(range.high), at + half, y(range.low)),
        paint,
      );
    }
  }

  void _days(
    Canvas canvas,
    List<TrendPoint> points,
    double Function(TrendPoint) x,
    double Function(double) y,
    double slot,
  ) {
    _band(
      canvas,
      [
        for (final p in points)
          if (p.range case final range?) (x(p), range),
      ],
      slot / 2 + 0.5,
      y,
    );
    final line = Path();
    for (final (i, p) in points.indexed) {
      final o = Offset(x(p), y(p.value));
      i == 0 ? line.moveTo(o.dx, o.dy) : line.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = colors.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    for (final (i, p) in points.indexed) {
      final last = i == points.length - 1;
      final color = p.mark == MarkerMark.worse ? colors.worse : colors.line;
      final o = Offset(x(p), y(p.value));
      canvas
        ..drawCircle(
          o,
          last ? 6 : 4,
          Paint()..color = last ? color : colors.rim,
        )
        ..drawCircle(
          o,
          last ? 6 : 4,
          Paint()
            ..color = color
            ..style = last ? PaintingStyle.fill : PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }
  }

  void _weeks(
    Canvas canvas,
    List<TrendPoint> points,
    double Function(TrendPoint) x,
    double Function(double) y,
    double slot,
    double floor,
  ) {
    final week = slot * 7;
    // A bar sits over its seven days, ending on its last one.
    double centre(TrendPoint p) => x(p) - week / 2 + slot / 2;
    _band(
      canvas,
      [
        for (final p in points)
          if (p.range case final range?) (centre(p), range),
      ],
      week / 2,
      y,
    );
    for (final (i, p) in points.indexed) {
      final last = i == points.length - 1;
      final color = p.mark == MarkerMark.worse ? colors.worse : colors.line;
      final at = centre(p);
      canvas.drawRRect(
        RRect.fromLTRBR(
          at - week / 2 + 2,
          y(p.value),
          at + week / 2 - 2,
          floor,
          const Radius.circular(2.5),
        ),
        Paint()..color = color.withValues(alpha: last ? 1 : 0.55),
      );
    }
  }

  void _dayBars(
    Canvas canvas,
    List<TrendPoint> points,
    double Function(TrendPoint) x,
    double Function(double) y,
    double slot,
    double floor,
  ) {
    final half = math.max(1.0, slot / 2 - 1.5);
    for (final (i, p) in points.indexed) {
      final last = i == points.length - 1;
      final at = x(p);
      canvas.drawRRect(
        RRect.fromLTRBR(
          at - half,
          y(p.value),
          at + half,
          floor,
          const Radius.circular(2),
        ),
        Paint()..color = colors.line.withValues(alpha: last ? 1 : 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.trend != trend ||
      old.colors != colors ||
      old.bars != bars ||
      old.compact != compact;
}
