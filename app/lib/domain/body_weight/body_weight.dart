import '../week_plan/calendar_day.dart';

/// Where a weigh-in came from.
enum WeighInSource {
  /// Typed in this app (or restored from a backup or the account).
  typed,

  /// Read from the phone's health store; kept on this device only.
  health,
}

/// One weigh-in: the lifter's body weight on a day, stored in kilograms.
/// A day has at most one.
class WeighIn {
  const WeighIn({
    required this.id,
    required this.day,
    required this.kilograms,
    this.source = WeighInSource.typed,
  });

  factory WeighIn.fromJson(Map<String, Object?> json) => WeighIn(
    id: json['id']! as String,
    day: CalendarDay.parse(json['day']! as String),
    kilograms: (json['kg']! as num).toDouble(),
  );

  final String id;
  final CalendarDay day;
  final double kilograms;
  final WeighInSource source;

  /// Read from the health store, not typed: it cannot be edited here.
  bool get isFromHealth => source == WeighInSource.health;

  WeighIn copyWith({CalendarDay? day, double? kilograms}) => WeighIn(
    id: id,
    day: day ?? this.day,
    kilograms: kilograms ?? this.kilograms,
    source: source,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'day': day.toIso(),
    'kg': kilograms,
  };
}

/// How a change of body weight stands to the lifter's goal.
enum WeightTrend {
  /// Closer to the goal than before.
  toward,

  /// Further from the goal than before.
  away,

  /// No goal, or too small a change to count.
  neutral,
}

/// Smaller changes than this many kilograms (50 g) are no change.
const weightChangeTolerance = 0.05;

/// Whether going from [before] to [after] kilograms moves toward [goal].
/// Overshooting the goal counts as toward while the distance shrinks.
WeightTrend trendOf({
  required double before,
  required double after,
  required double? goal,
}) {
  if (goal == null || (after - before).abs() < weightChangeTolerance) {
    return WeightTrend.neutral;
  }
  return (after - goal).abs() < (before - goal).abs()
      ? WeightTrend.toward
      : WeightTrend.away;
}

/// A weigh-in with how it differs from the one before.
class WeighInChange {
  const WeighInChange({
    required this.weighIn,
    this.change,
    required this.trend,
  });

  final WeighIn weighIn;

  /// Kilograms since the weigh-in before; `null` for the first one.
  final double? change;
  final WeightTrend trend;
}

/// Every weigh-in, oldest first, with its change since the previous one.
List<WeighInChange> weighInChanges(
  Iterable<WeighIn> weighIns, {
  required double? goal,
}) {
  final ordered = sortedByDay(weighIns);
  return [
    for (final (index, weighIn) in ordered.indexed)
      if (index == 0)
        WeighInChange(weighIn: weighIn, trend: WeightTrend.neutral)
      else
        WeighInChange(
          weighIn: weighIn,
          change: weighIn.kilograms - ordered[index - 1].kilograms,
          trend: trendOf(
            before: ordered[index - 1].kilograms,
            after: weighIn.kilograms,
            goal: goal,
          ),
        ),
  ];
}

/// Weigh-ins further apart than this many days are not compared: the
/// change between them says nothing of how the weight moves now.
const comparableWeighInGap = 28;

/// The latest weigh-in with its change since the one before, when that
/// one is at most [maxGapDays] earlier; else with no change. `null`
/// without weigh-ins.
WeighInChange? latestWeighInChange(
  Iterable<WeighIn> weighIns, {
  required double? goal,
  int maxGapDays = comparableWeighInGap,
}) {
  final ordered = sortedByDay(weighIns);
  final latest = ordered.lastOrNull;
  if (latest == null) return null;
  final before = ordered.length < 2 ? null : ordered[ordered.length - 2];
  if (before == null || before.day.daysUntil(latest.day) > maxGapDays) {
    return WeighInChange(weighIn: latest, trend: WeightTrend.neutral);
  }
  return WeighInChange(
    weighIn: latest,
    change: latest.kilograms - before.kilograms,
    trend: trendOf(
      before: before.kilograms,
      after: latest.kilograms,
      goal: goal,
    ),
  );
}

/// [weighIns] oldest first.
List<WeighIn> sortedByDay(Iterable<WeighIn> weighIns) =>
    [...weighIns]..sort((a, b) => a.day.compareTo(b.day));

/// What is left to the goal from the latest weigh-in, in kilograms:
/// positive to gain, negative to lose; `null` without a goal or weigh-in.
double? toGoal(Iterable<WeighIn> weighIns, double? goal) {
  if (goal == null || weighIns.isEmpty) return null;
  return goal - sortedByDay(weighIns).last.kilograms;
}

/// Reads a weight the lifter typed, with a dot or a comma; `null` for
/// anything that is not a sensible body weight in their unit (1 to 1000).
double? parseBodyWeight(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || !value.isFinite || value < 1 || value > 1000) {
    return null;
  }
  return value;
}
