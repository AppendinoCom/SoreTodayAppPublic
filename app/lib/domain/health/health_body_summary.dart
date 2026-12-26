import '../week_plan/calendar_day.dart';
import 'health_body.dart';

/// What the app holds of one metric from the health store: how many
/// readings, from which day to which, and how many no neighbour supports.
/// Counts and days only, never a value: the lifter can tell what was read
/// without the numbers leaving the page.
class BodyMetricSummary {
  const BodyMetricSummary({
    required this.count,
    required this.leftOut,
    this.first,
    this.last,
  });

  /// Every reading kept on the phone, left-out ones included.
  final int count;

  /// Readings left out as outliers ([outlierIds]).
  final int leftOut;

  /// The day of the oldest and the newest reading; `null` without any.
  final CalendarDay? first;
  final CalendarDay? last;
}

/// [BodyMetricSummary] of each metric in [samples].
Map<HealthBodyMetric, BodyMetricSummary> summarizeBodySamples(
  Iterable<HealthBodySample> samples,
) {
  final all = samples.toList();
  return {
    for (final metric in HealthBodyMetric.values) metric: _summary(all, metric),
  };
}

BodyMetricSummary _summary(
  List<HealthBodySample> all,
  HealthBodyMetric metric,
) {
  final days = [
    for (final sample in all)
      if (sample.metric == metric) sample.day,
  ]..sort();
  return BodyMetricSummary(
    count: days.length,
    leftOut: outlierIds(all, metric).length,
    first: days.firstOrNull,
    last: days.lastOrNull,
  );
}
