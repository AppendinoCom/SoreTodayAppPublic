import '../week_plan/calendar_day.dart';
import 'body_weight.dart';

/// How fast the lifter's body weight moves, from the weigh-ins of the
/// last weeks.
class WeightRate {
  const WeightRate({
    required this.kilogramsPerWeek,
    required this.latest,
    required this.weighIns,
    required this.days,
  });

  /// Change per week of the straight line through the weigh-ins (least
  /// squares), so that one heavy or light morning moves it little;
  /// negative when the lifter loses weight.
  final double kilogramsPerWeek;

  /// The latest weigh-in.
  final WeighIn latest;

  /// How many weigh-ins and over how many days the rate comes from.
  final int weighIns;
  final int days;

  /// Weeks to [goal] at this rate; `null` when the rate does not move
  /// toward it or is too slow to say (under 0.05 kg a week).
  double? weeksTo(double goal) {
    final left = goal - latest.kilograms;
    if (kilogramsPerWeek.abs() < 0.05 || left == 0) return null;
    if (left.sign != kilogramsPerWeek.sign) return null;
    return left / kilogramsPerWeek;
  }
}

/// The rate of the weigh-ins of the [weeks] weeks up to [today]; `null`
/// with fewer than [minWeighIns] of them or when they span fewer than
/// [minDays] days: two weigh-ins a few days apart say more about water than
/// about the trend.
WeightRate? weightRateOf(
  Iterable<WeighIn> weighIns, {
  required CalendarDay today,
  int weeks = 4,
  int minWeighIns = 3,
  int minDays = 10,
}) {
  final from = today.addDays(-7 * weeks);
  final recent = sortedByDay(weighIns)
      .where((w) => w.day.compareTo(from) >= 0 && w.day.compareTo(today) <= 0);
  final points = recent.toList();
  if (points.length < minWeighIns) return null;
  final span = points.first.day.daysUntil(points.last.day);
  if (span < minDays) return null;
  final xs = [for (final p in points) points.first.day.daysUntil(p.day)];
  final meanX = xs.reduce((a, b) => a + b) / xs.length;
  final meanY =
      points.map((p) => p.kilograms).reduce((a, b) => a + b) / points.length;
  var numerator = 0.0, denominator = 0.0;
  for (final (i, p) in points.indexed) {
    numerator += (xs[i] - meanX) * (p.kilograms - meanY);
    denominator += (xs[i] - meanX) * (xs[i] - meanX);
  }
  return WeightRate(
    kilogramsPerWeek: numerator / denominator * 7,
    latest: points.last,
    weighIns: points.length,
    days: span,
  );
}

/// Why there is no rate of the last weeks.
enum WeightRateGap {
  /// No weigh-in at all.
  noWeighIns,

  /// None in the span: the latest is older.
  noneRecent,

  /// Some in the span, but fewer than the rate needs or over too few days.
  tooFew,
}

/// Why [weightRateOf] of the same arguments gave no rate.
WeightRateGap weightRateGap(
  Iterable<WeighIn> weighIns, {
  required CalendarDay today,
  int weeks = 4,
}) {
  final latest = sortedByDay(weighIns).lastOrNull;
  if (latest == null) return WeightRateGap.noWeighIns;
  return latest.day.compareTo(today.addDays(-7 * weeks)) < 0
      ? WeightRateGap.noneRecent
      : WeightRateGap.tooFew;
}
