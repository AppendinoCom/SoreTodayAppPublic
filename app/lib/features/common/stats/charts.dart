import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';

/// A value over time: one dot per session, joined by a line over a soft
/// fill. Touching a dot shows its date and value.
class TrendChart extends StatelessWidget {
  const TrendChart({
    required this.points,
    required this.formatValue,
    this.formatAxis,
    this.color,
    this.height = 180,
    this.marked = const {},
    this.markColor,
    super.key,
  });

  /// Indexes of [points] drawn as filled dots in [markColor]: sessions of
  /// an intro or a deload week.
  final Set<int> marked;
  final Color? markColor;

  /// Moments with their values, oldest first.
  final List<(DateTime at, double value)> points;
  final String Function(double value) formatValue;

  /// How the value axis is labelled; a short number when `null`.
  final String Function(double value)? formatAxis;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final line = color ?? c.ac;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final values = [for (final point in points) point.$2];
    final low = values.reduce(math.min), high = values.reduce(math.max);
    // Room above and below, so the line never rides the frame.
    final pad = math.max((high - low) * 0.18, high * 0.04 + 0.5);
    final caption = AppText.caption.copyWith(color: c.mu, fontSize: 11);
    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minX: -0.3,
          maxX: math.max(points.length - 1, 1) + 0.3,
          minY: math.max(0, low - pad),
          maxY: high + pad,
          clipData: const FlClipData.none(),
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: c.bds, strokeWidth: 1, dashArray: const [3, 4]),
          ),
          borderData: FlBorderData(show: false),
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
                    formatAxis?.call(value) ?? _axisNumber(value, locale),
                    style: caption,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: 1,
                getTitlesWidget: (value, meta) =>
                    _dateTitle(value, meta, caption, locale),
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            getTouchedSpotIndicator: (bar, indexes) => [
              for (final _ in indexes)
                TouchedSpotIndicatorData(
                  FlLine(color: line.withValues(alpha: 0.35), strokeWidth: 1),
                  FlDotData(
                    getDotPainter: (spot, percent, bar, index) =>
                        FlDotCirclePainter(
                          radius: 5,
                          color: line,
                          strokeWidth: 2,
                          strokeColor: c.card,
                        ),
                  ),
                ),
            ],
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => c.inverse,
              tooltipBorderRadius: BorderRadius.circular(10),
              tooltipPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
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
                        text: DateFormat.yMMMd(locale)
                            .format(points[spot.spotIndex].$1.toLocal()),
                        style: AppText.caption.copyWith(
                          color: c.onInverse.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (final (index, value) in values.indexed)
                  FlSpot(index.toDouble(), value),
              ],
              color: line,
              barWidth: 2.5,
              isCurved: true,
              curveSmoothness: 0.22,
              preventCurveOverShooting: true,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: points.length <= 24 || marked.isNotEmpty,
                checkToShowDot: (spot, bar) =>
                    points.length <= 24 || marked.contains(spot.x.round()),
                getDotPainter: (spot, percent, bar, index) =>
                    marked.contains(index)
                    ? FlDotCirclePainter(
                        radius: 4,
                        color: markColor ?? c.bl,
                        strokeWidth: 2,
                        strokeColor: c.card,
                      )
                    : FlDotCirclePainter(
                        radius: 3,
                        color: c.card,
                        strokeWidth: 2,
                        strokeColor: line,
                      ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    line.withValues(alpha: 0.22),
                    line.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Dates under the first, the last and a few dots in between.
  Widget _dateTitle(
    double value,
    TitleMeta meta,
    TextStyle style,
    String locale,
  ) {
    final index = value.round();
    if (value != index || index < 0 || index >= points.length) {
      return const SizedBox.shrink();
    }
    final step = math.max(1, ((points.length - 1) / 3).ceil());
    final isShown =
        index % step == 0 && points.length - 1 - index >= step ||
        index == points.length - 1;
    if (!isShown) return const SizedBox.shrink();
    return SideTitleWidget(
      meta: meta,
      fitInside: SideTitleFitInsideData.fromTitleMeta(
        meta,
        distanceFromEdge: 0,
      ),
      child: Text(
        DateFormat.MMMd(locale).format(points[index].$1.toLocal()),
        style: style,
      ),
    );
  }
}

/// One bar per week, the running week in the accent and the others muted.
/// Touching a bar shows its week and value.
class WeekBars extends StatelessWidget {
  const WeekBars({
    required this.weeks,
    required this.formatValue,
    this.color,
    this.height = 150,
    this.maxValue,
    super.key,
  });

  /// Week starts with their values, oldest first; the last is the running
  /// week.
  final List<(DateTime weekStart, double value)> weeks;
  final String Function(double value) formatValue;
  final Color? color;
  final double height;

  /// Top of the scale, when it should not follow the tallest bar.
  final double? maxValue;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final bar = color ?? c.ac;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final tallest = weeks.fold<double>(0, (m, w) => math.max(m, w.$2));
    final top = maxValue ?? (tallest <= 0 ? 1.0 : tallest * 1.15);
    final caption = AppText.caption.copyWith(color: c.mu, fontSize: 11);
    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: top,
          alignment: BarChartAlignment.spaceBetween,
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: c.bds, strokeWidth: 1, dashArray: const [3, 4]),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                maxIncluded: false,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(_axisNumber(value, locale), style: caption),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (value, meta) {
                  final index = value.round();
                  final step = math.max(1, (weeks.length / 4).ceil());
                  // Counted from the running week, so it always has a date.
                  if ((weeks.length - 1 - index) % step != 0) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      DateFormat.Md(locale).format(weeks[index].$1),
                      style: caption,
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => c.inverse,
              tooltipBorderRadius: BorderRadius.circular(10),
              tooltipPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                  BarTooltipItem(
                    '${formatValue(rod.toY)}\n',
                    AppText.secondary.copyWith(
                      color: c.onInverse,
                      fontWeight: FontWeight.w600,
                    ),
                    children: [
                      TextSpan(
                        text: _weekRange(weeks[groupIndex].$1, locale),
                        style: AppText.caption.copyWith(
                          color: c.onInverse.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
            ),
          ),
          barGroups: [
            for (final (index, week) in weeks.indexed)
              BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: week.$2,
                    width: math.min(18, 220 / weeks.length),
                    color: index == weeks.length - 1
                        ? bar
                        : bar.withValues(alpha: 0.42),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(5),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

String _weekRange(DateTime weekStart, String locale) {
  final end = DateTime(weekStart.year, weekStart.month, weekStart.day + 6);
  final format = DateFormat.MMMd(locale);
  return '${format.format(weekStart)} – ${format.format(end)}';
}

/// `850`, `1.2k`, `12k`: short enough for an axis.
String _axisNumber(double value, String locale) => value.abs() >= 1000
    ? NumberFormat.compact(locale: locale).format(value)
    : NumberFormat('#.#', locale).format(value);
