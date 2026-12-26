import '../library/movement.dart';
import '../model/exercise.dart';
import '../model/percent_target.dart';
import '../tips/tip_history.dart';
import '../tips/weight_grid.dart';
import 'estimated_max.dart';

/// What a percentage of the lifter's one-rep max comes to in kilograms:
/// the weight the sets of a slot planned that way ask for.
class PercentLoad {
  const PercentLoad({required this.max, required this.grid});

  /// The one-rep max the percentages count from (see [recentMax]).
  final double max;

  /// What can be loaded for the exercise of the slot.
  final WeightGrid grid;

  /// The weights of [percent], both the same for a single number: the
  /// heaviest loadable ones not over it, as for every weight worked out
  /// from a maximum ([WeightGrid.atMost]).
  ({double from, double to}) of(PercentTarget percent) =>
      (from: _at(percent.min), to: _at(percent.max));

  double _at(double percent) => grid.atMost(max * percent / 100);
}

/// What percentages come to for [exercise], counted from the maximum of
/// the exercise [history] is of (the same one, or `Slot.percentOf`).
///
/// `null` where no weight can be told: the maximum is not known, or it is
/// a bodyweight exercise, whose log holds the added weight alone.
PercentLoad? percentLoadOf(
  Exercise? exercise, {
  required ExerciseHistory history,
  required WeightGrid grid,
  required DateTime now,
}) {
  if (isBodyweightExercise(exercise)) return null;
  final max = recentMax(history, now: now);
  return max == null ? null : PercentLoad(max: max, grid: grid);
}
