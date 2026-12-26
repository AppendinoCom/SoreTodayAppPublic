import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../domain/week_plan/calendar_day.dart';

/// A value per day over time (body weight, a measurement), spaced by the
/// days between entries, with an optional goal as a dashed line. Values
/// are already in the lifter's unit.
class DayValueChart extends StatelessWidget {
  const DayValueChart({
    required this.points,
    required this.formatValue,
    this.goal,
    this.height = 200,
    super.key,
  });

  /// Oldest first; at least two.
  final List<(CalendarDay, double)> points;
  final String Function(double shown) formatValue;

  /// The goal, in the shown unit.
  final double? goal;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final first = points.first.$1;
    final spots = [
      for (final (day, value) in points)
        FlSpot(first.daysUntil(day).toDouble(), value),
    ];
    final goalShown = goal;
    final values = [for (final spot in spots) spot.y, ?goalShown];
    final low = values.reduce(math.min), high = values.reduce(math.max);
    final pad = math.max((high - low) * 0.15, 1.0);
    final span = math.max(spots.last.x, 1.0);
    final caption = AppText.caption.copyWith(color: c.mu, fontSize: 11);
    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: span,
          minY: (low - pad).floorToDouble(),
          maxY: (high + pad).ceilToDouble(),
          clipData: const FlClipData.all(),
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: c.bds, strokeWidth: 1, dashArray: const [3, 4]),
          ),
          borderData: FlBorderData(show: false),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (goalShown != null)
                HorizontalLine(
                  y: goalShown,
                  color: c.am,
                  strokeWidth: 1.5,
                  dashArray: const [6, 4],
                ),
            ],
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                maxIncluded: false,
                minIncluded: false,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(
                    NumberFormat('#0.#', locale).format(value),
                    style: caption,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: span,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  fitInside: SideTitleFitInsideData.fromTitleMeta(
                    meta,
                    distanceFromEdge: 0,
                  ),
                  child: Text(
                    DateFormat.MMMd(locale)
                        .format(first.addDays(value.round()).at(12, 0)),
                    style: caption,
                  ),
                ),
              ),
            ),
          ),
          lineTouchData: _touch(context, locale),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              color: c.ac,
              barWidth: 2.5,
              isCurved: true,
              curveSmoothness: 0.2,
              preventCurveOverShooting: true,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: spots.length <= 31,
                getDotPainter: (spot, percent, bar, index) =>
                    FlDotCirclePainter(
                      radius: 3,
                      color: c.card,
                      strokeWidth: 2,
                      strokeColor: c.ac,
                    ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    c.ac.withValues(alpha: 0.2),
                    c.ac.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineTouchData _touch(BuildContext context, String locale) {
    final c = context.c;
    return LineTouchData(
      touchTooltipData: LineTouchTooltipData(
        getTooltipColor: (_) => c.inverse,
        tooltipBorderRadius: BorderRadius.circular(10),
        fitInsideHorizontally: true,
        fitInsideVertically: true,
        getTooltipItems: (spots) => [
          for (final spot in spots)
            LineTooltipItem(
              '${formatValue(spot.y)}\n',
              AppText.secondary.copyWith(
                color: c.onInverse,
                fontWeight: FontWeight.w600,
              ),
              children: [
                TextSpan(
                  text: DateFormat.yMMMd(
                    locale,
                  ).format(points.first.$1.addDays(spot.x.round()).at(12, 0)),
                  style: AppText.caption.copyWith(
                    color: c.onInverse.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
