import '../cardio/cardio.dart';
import '../model/workout.dart';
import '../stats/one_rep_max.dart';
import '../stats/training_sets.dart';

/// The one line an exercise gets on a shared workout: its best set, read
/// from what was logged, so it works for any kind of exercise.
sealed class BestSet {
  const BestSet();
}

/// A loaded set: [weightKg] for [reps]. [oneRepMaxKg] is its Epley
/// estimate when the reps allow one.
class WeightedBest extends BestSet {
  const WeightedBest({
    required this.weightKg,
    required this.reps,
    this.oneRepMaxKg,
  });

  final num weightKg;
  final int reps;
  final double? oneRepMaxKg;
}

/// Repetitions alone: a body-weight set, or a loaded one with the weights
/// hidden.
class RepsBest extends BestSet {
  const RepsBest(this.reps);

  final int reps;
}

/// A held or timed set, in seconds.
class TimedBest extends BestSet {
  const TimedBest(this.seconds);

  final int seconds;
}

/// A set whose load is words (a band colour, a picked choice), with its
/// reps when it has them.
class LabelBest extends BestSet {
  const LabelBest(this.label, {this.reps});

  final String label;
  final int? reps;
}

/// An exercise done as cardio: its time and distance added up. The pace
/// is worked out from the two where it is shown, in the reader's unit.
class CardioBest extends BestSet {
  const CardioBest({required this.seconds, required this.meters});

  final int seconds;
  final num meters;
}

/// The best set of [exercise], warm-ups aside; `null` when nothing counts.
/// A cardio exercise ([isCardioExercise] with [distanceIds]) adds up its
/// time and distance. With [hideWeights] a loaded set reads as its reps.
/// With [warmups] only the warm-ups count, for a workout of nothing else.
BestSet? bestSetOf(
  WorkoutExercise exercise, {
  Set<String> distanceIds = const {},
  bool hideWeights = false,
  bool warmups = false,
}) {
  if (isCardioExercise(exercise, distanceIds)) {
    final totals = CardioTotals.of(exercise.sets);
    if (totals.isEmpty) return null;
    return CardioBest(seconds: totals.seconds, meters: totals.meters);
  }
  final sets = exercise.sets.where(warmups ? isDoneWarmup : isWorkSet).toList();
  if (sets.isEmpty) return null;
  final weighted = _bestWeighted(sets);
  if (weighted != null) {
    return hideWeights ? RepsBest(weighted.reps) : weighted;
  }
  final labelled = _most(
    sets.where((set) => set.weightText != null),
    (set) => set.reps ?? 0,
  );
  if (labelled != null) {
    return LabelBest(labelled.weightText!, reps: labelled.reps);
  }
  final reps = _most(sets.where((set) => set.reps != null), (s) => s.reps!);
  if (reps != null) return RepsBest(reps.reps!);
  final timed = _most(
    sets.where((set) => set.seconds != null),
    (set) => set.seconds!,
  );
  return timed == null ? null : TimedBest(timed.seconds!);
}

/// The set with the best one-rep-max estimate; without any estimate (all
/// sets past the rep cap) the heaviest, more reps breaking a tie.
WeightedBest? _bestWeighted(List<LoggedSet> sets) {
  final loaded = [
    for (final set in sets)
      if ((set.weight ?? 0) > 0 && (set.reps ?? 0) > 0) set,
  ];
  if (loaded.isEmpty) return null;
  LoggedSet? best;
  double? bestEstimate;
  for (final set in loaded) {
    final estimate = estimateOneRepMax(set.weight, set.reps);
    if (estimate != null && (bestEstimate == null || estimate > bestEstimate)) {
      best = set;
      bestEstimate = estimate;
    }
  }
  best ??= _most(loaded, (set) => set.weight! * 1000 + set.reps!);
  return WeightedBest(
    weightKg: best!.weight!,
    reps: best.reps!,
    oneRepMaxKg: bestEstimate,
  );
}

/// The first of [sets] with the most [score]; `null` for none.
LoggedSet? _most(Iterable<LoggedSet> sets, num Function(LoggedSet) score) {
  LoggedSet? best;
  for (final set in sets) {
    if (best == null || score(set) > score(best)) best = set;
  }
  return best;
}
