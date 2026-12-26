import 'dart:math' as math;

import '../week_plan/calendar_day.dart';
import 'biomarker_trend.dart';
import 'biomarkers.dart';
import 'check_in.dart';

/// The numbers behind the Wellness trends of Wellness focus
/// (docs/APP_FOCUS.md part 4, W1).
abstract final class TrendRules {
  /// The days before a day whose scores make its normal band.
  static const normalDays = 28;

  /// Scores the normal band needs.
  static const normalMinimum = 7;

  /// Marks a chart needs to draw a line; fewer show the number alone.
  static const lineMinimum = 2;

  /// Nights the bedtime and wake time spread needs.
  static const spreadMinimum = 3;

  /// Rows of the Days list before *Show all*.
  static const daysShown = 7;
}

/// A day series over a range: the marks a chart draws, the summary of the
/// range, and whether the series has any value at all up to its last day.
class DayTrend extends TrendSeries {
  const DayTrend({
    required super.span,
    required super.from,
    required super.to,
    required super.points,
    required this.everSeen,
    this.stats,
    this.normal,
  });

  /// `null` without a value in the range.
  final TrendStats? stats;

  /// The normal band as it stands on the last day; `null` without one.
  final MarkerRange? normal;

  /// A value exists on or before the last day, in the range or not.
  final bool everSeen;

  /// Enough marks in the range for a line.
  bool get hasLine => points.length >= TrendRules.lineMinimum;

  /// Days with a value in the range.
  int get days => stats?.days ?? 0;
}

/// The series of [values] (day → value) over [span] ending on [on]: a mark
/// a day, or on the longer ranges the mean of each week, weeks counted back
/// from the latest day with a value. With [band] each mark carries the
/// normal band as it stood on its day ([scoreNormalOn]), and a mark under
/// it is marked worse (a score: higher is better).
DayTrend dayTrendOf(
  Map<CalendarDay, double> values,
  CalendarDay on,
  TrendSpan span, {
  bool band = false,
}) {
  final from = on.addDays(1 - span.days);
  final days = [
    for (final day in values.keys)
      if (!day.isAfter(on)) day,
  ]..sort();
  final shown = [
    for (final day in days)
      if (!day.isBefore(from)) MarkerValue(day: day, value: values[day]!),
  ];
  TrendPoint point(CalendarDay day, double value, [int count = 1]) {
    final range = band ? scoreNormalOn(values, day) : null;
    return TrendPoint(
      day: day,
      value: value,
      range: range,
      mark: range != null && value < range.low ? MarkerMark.worse : null,
      count: count,
    );
  }

  return DayTrend(
    span: span,
    from: from,
    to: on,
    everSeen: days.isNotEmpty,
    stats: trendStatsOf(shown),
    normal: band ? scoreNormalOn(values, on.addDays(1)) : null,
    points: span.weekly
        ? weeklyPointsOf(shown, from, point)
        : [for (final v in shown) point(v.day, v.value)],
  );
}

/// The normal band of a score on [day]: `mean ± 1 sd` of the scores of the
/// [TrendRules.normalDays] days before it, held within 1 … 100; `null`
/// with fewer than [TrendRules.normalMinimum].
MarkerRange? scoreNormalOn(Map<CalendarDay, double> scores, CalendarDay day) {
  final start = day.addDays(-TrendRules.normalDays);
  final window = [
    for (final MapEntry(key: d, :value) in scores.entries)
      if (d.isBefore(day) && !d.isBefore(start)) value,
  ];
  if (window.length < TrendRules.normalMinimum) return null;
  final mean = meanOf(window)!;
  final variance =
      window.map((v) => (v - mean) * (v - mean)).reduce((a, b) => a + b) /
      window.length;
  final sd = math.sqrt(variance);
  return (
    low: math.max(1, mean - sd).toDouble(),
    high: math.min(100, mean + sd).toDouble(),
  );
}

/// The check-in's three answers as lines over a range.
class CheckInTrends {
  const CheckInTrends({
    required this.soreness,
    required this.rested,
    required this.stress,
  });

  final DayTrend soreness;
  final DayTrend rested;
  final DayTrend stress;

  /// Any check-in up to the last day.
  bool get everSeen => soreness.everSeen;
}

/// The soreness, rested and stress lines of [checkIns] over [span] ending
/// on [on].
CheckInTrends checkInTrendsOf(
  Iterable<CheckIn> checkIns,
  CalendarDay on,
  TrendSpan span,
) {
  DayTrend line(int Function(CheckIn c) answer) => dayTrendOf(
    {for (final c in checkIns) c.day: answer(c).toDouble()},
    on,
    span,
  );
  return CheckInTrends(
    soreness: line((c) => c.soreness),
    rested: line((c) => c.rested),
    stress: line((c) => c.stress),
  );
}
