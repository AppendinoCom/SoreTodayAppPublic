import '../cardio/cardio_metrics.dart';

/// What the lifter entered for a set. The weight is in kilograms.
class SetEntry {
  const SetEntry({
    this.weight,
    this.weightText,
    this.reps,
    this.seconds,
    this.meters,
    this.rir,
    this.cardio,
  });

  final num? weight;
  final String? weightText;
  final int? reps;

  /// How long a hold was kept, or how long a set logged by distance took.
  final int? seconds;

  /// The distance of a set logged by distance, in metres.
  final num? meters;
  final num? rir;

  /// Cardio details to lay over the set's own (a GPS-recorded climb and
  /// splits); `null` keeps what the set has.
  final CardioMetrics? cardio;

  /// A set needs a load, a count, a time or a distance; RIR alone is not
  /// one.
  bool get isEmpty =>
      weight == null &&
      weightText == null &&
      reps == null &&
      seconds == null &&
      meters == null;
}

/// The reps a set starts from: inside the plan's range last time's count,
/// held in the range; a single target as it is; without a plan, last
/// time's.
int? startReps(int? min, int? max, int? last) {
  if (min == null || max == null) return last;
  if (last == null) return min;
  return last.clamp(min, max);
}
