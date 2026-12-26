import 'package:collection/collection.dart';

import '../epley.dart';
import '../stats/exercise_sessions.dart';
import '../stats/one_rep_max.dart';
import '../stats/training_sets.dart';
import '../tips/tip_history.dart';
import '../tips/weight_grid.dart';

/// How far back sessions tell what the lifter can do now. After about four
/// months an old best is a memory, not a strength to plan from.
const recentMaxDays = 120;

/// An estimated one-rep max and the set it comes from.
class EstimatedMax {
  const EstimatedMax({
    required this.estimate,
    required this.weight,
    required this.reps,
    required this.at,
    required this.workoutId,
  });

  /// In kilograms, like [weight].
  final double estimate;
  final double weight;
  final int reps;

  /// Start of the workout the set was done in, and its id.
  final DateTime at;
  final String workoutId;
}

/// The highest one-rep max the work sets of [sessions] stand for; of equal
/// ones the earliest, the day it was first reached. `null` when no set
/// gives an estimate.
EstimatedMax? bestEstimatedMax(Iterable<ExerciseSession> sessions) {
  EstimatedMax? best;
  for (final session in sessions.sortedBy((session) => session.at)) {
    for (final set in session.workSets) {
      final estimate = estimateOneRepMax(set.weight, set.reps);
      if (estimate == null) continue;
      if (best != null && estimate <= best.estimate) continue;
      best = EstimatedMax(
        estimate: estimate,
        weight: set.weight!.toDouble(),
        reps: set.reps!,
        at: session.at,
        workoutId: session.workoutId,
      );
    }
  }
  return best;
}

/// The one-rep max to plan from, in kilograms: the highest estimate of the
/// last [recentMaxDays] days before [now] among the sessions of [history]
/// that still count. `null` when none of them gives one.
double? recentMax(ExerciseHistory history, {required DateTime now}) {
  final since = now.subtract(const Duration(days: recentMaxDays));
  return [
    for (final session in history.counted)
      if (session.at.isAfter(since))
        for (final set in session.sets)
          if (isWorkSet(set)) ?estimateOneRepMax(set.weight, set.reps),
  ].maxOrNull;
}

/// The one-rep max of a set as typed into the calculator; `null` for one
/// that gives no estimate.
double? oneRepMaxOf(num weight, int reps) => estimateOneRepMax(weight, reps);

/// A row of [loadTable]: the weight, in kilograms, to do [reps] with.
typedef LoadForReps = ({int reps, double weight});

/// The weights for 1 to [oneRepMaxRepCap] reps at a known [oneRepMax], each
/// as the nearest one on the [grid]. One rep is the maximum itself.
List<LoadForReps> loadTable(double oneRepMax, WeightGrid grid) => [
  for (var reps = 1; reps <= oneRepMaxRepCap; reps++)
    (
      reps: reps,
      weight: grid.nearest(
        reps == 1 ? oneRepMax : epleyWeightFor(oneRepMax, reps),
      ),
    ),
];
