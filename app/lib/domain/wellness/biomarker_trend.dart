import 'dart:math' as math;

import '../week_plan/calendar_day.dart';
import 'biomarker_rules.dart';
import 'biomarkers.dart';

/// The ranges of a trend page (docs/WELLNESS.md part 8).
enum TrendSpan {
  week(7),
  month(30),
  quarter(90),
  halfYear(182);

  const TrendSpan(this.days);

  final int days;

  /// One bar a week instead of one mark a day.
  bool get weekly => days > BiomarkerRules.dailyMarksUpTo;
}

/// One mark of the chart: a day's value, or a week's mean.
class TrendPoint {
  const TrendPoint({
    required this.day,
    required this.value,
    this.range,
    this.mark,
    this.count = 1,
  });

  /// The day of the value; for a week, its last day.
  final CalendarDay day;
  final double value;

  /// The normal range as it stood on [day].
  final MarkerRange? range;
  final MarkerMark? mark;

  /// The values a week's bar is the mean of.
  final int count;
}

/// Latest, average, lowest, highest and the number of days with a value,
/// over the range. Latest, lowest and highest are single days.
class TrendStats {
  const TrendStats({
    required this.latest,
    required this.average,
    required this.lowest,
    required this.highest,
    required this.days,
  });

  final double latest;
  final double average;
  final double lowest;
  final double highest;
  final int days;
}

/// The marks of a chart over a range: what a trend chart draws.
class TrendSeries {
  const TrendSeries({
    required this.span,
    required this.from,
    required this.to,
    required this.points,
  });

  final TrendSpan span;

  /// The first and the last day of the range.
  final CalendarDay from;
  final CalendarDay to;

  /// Oldest first: a mark a day, or on the longer ranges a bar a week.
  final List<TrendPoint> points;
}

/// What a trend page shows for one range.
class MarkerTrend extends TrendSeries {
  const MarkerTrend({
    required this.marker,
    required super.span,
    required super.from,
    required super.to,
    required super.points,
    this.latest,
    this.stats,
  });

  final Biomarker marker;

  /// The latest value up to [to], which sets the kind shown.
  final MarkerValue? latest;

  /// `null` without a value in the range.
  final TrendStats? stats;
}

/// The trend of [marker] over [span] ending on [on], in the kind of the
/// latest value up to [on] (a typed HRV never in a watch's line). Weeks
/// are counted back from the latest day with a value; each point carries
/// the normal range as it stood on its day.
MarkerTrend markerTrendOf(
  Biomarker marker,
  BiomarkerInputs inputs,
  CalendarDay on,
  TrendSpan span,
) {
  final from = on.addDays(1 - span.days);
  final values = markerValuesOf(marker, inputs);
  final latest = latestOn(values, on);
  if (latest == null) {
    return MarkerTrend(
      marker: marker,
      span: span,
      from: from,
      to: on,
      points: const [],
    );
  }
  final series = [
    for (final v in sameKind(values, latest))
      if (!v.day.isAfter(on)) v,
  ];
  final shown = [
    for (final v in series)
      if (!v.day.isBefore(from)) v,
  ];
  TrendPoint point(CalendarDay day, double value, [int count = 1]) {
    final range = markerRangeOn(marker, series, inputs, day);
    return TrendPoint(
      day: day,
      value: value,
      range: range,
      mark: markOf(marker, value, range),
      count: count,
    );
  }

  return MarkerTrend(
    marker: marker,
    span: span,
    from: from,
    to: on,
    latest: latest,
    stats: trendStatsOf(shown),
    points: span.weekly
        ? weeklyPointsOf(shown, from, point)
        : [for (final v in shown) point(v.day, v.value)],
  );
}

/// The summary of [shown]; `null` for none.
TrendStats? trendStatsOf(List<MarkerValue> shown) {
  if (shown.isEmpty) return null;
  final values = [for (final v in shown) v.value];
  return TrendStats(
    latest: values.last,
    average: meanOf(values)!,
    lowest: values.reduce(math.min),
    highest: values.reduce(math.max),
    days: values.length,
  );
}

/// One point a week, the mean of its values, weeks counted back from the
/// latest day with a value; a week without values has none.
List<TrendPoint> weeklyPointsOf(
  List<MarkerValue> shown,
  CalendarDay from,
  TrendPoint Function(CalendarDay day, double value, int count) point,
) {
  if (shown.isEmpty) return const [];
  final points = <TrendPoint>[];
  var end = shown.last.day;
  while (!end.isBefore(from)) {
    final start = end.addDays(1 - BiomarkerRules.weekDays);
    final week = [
      for (final v in shown)
        if (!v.day.isBefore(start) && !v.day.isAfter(end)) v.value,
    ];
    if (week.isNotEmpty) points.add(point(end, meanOf(week)!, week.length));
    end = end.addDays(-BiomarkerRules.weekDays);
  }
  return points.reversed.toList();
}
