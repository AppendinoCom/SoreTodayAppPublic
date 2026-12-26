import '../epley.dart';
import '../library/equipment.dart';
import '../library/movement.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/workout.dart';
import '../profile/training_profile.dart';
import '../progression/estimated_max.dart';
import '../progression/next_step.dart';
import '../progression/progression_rule.dart';
import '../progression/rule_sessions.dart';
import '../settings/weight_unit.dart';
import '../tips/readiness_tips.dart' show easedWeight;
import '../tips/tip_history.dart';
import '../tips/weight_grid.dart';
import '../wellness/workout_readiness.dart';

/// Where a suggested weight comes from.
enum LoadSource {
  /// The progression rule applied to the last sessions.
  progression,

  /// The estimated one-rep max, for a rep range the lifter has not used
  /// lately.
  estimatedMax,

  /// A like exercise the lifter has done (same movement, same kind of
  /// equipment), a little lighter.
  related,

  /// Never done: a light start to find the working weight from.
  starter,
}

/// The weight proposed for the working sets of one exercise, in kilograms.
class LoadSuggestion {
  const LoadSuggestion({
    required this.kilograms,
    required this.source,
    this.held = false,
  });

  final double kilograms;
  final LoadSource source;

  /// The progression asked for more, and Readiness kept last time's
  /// weight (or less, on a lighter day) instead.
  final bool held;
}

/// The weights the lifter can load for an exercise: the bar and plates or
/// the steps of the gym. The data layer gives the lifter's plates; a gym
/// that knows its own weights can give those instead.
typedef LoadGrid = WeightGrid Function(Exercise exercise);

/// A grid of 2.5 kg steps for every exercise.
WeightGrid plainGrid(Exercise exercise) => const WeightGrid(WeightUnit.kg);

/// Suggests working weights from the lifter's own log.
class LoadAdvisor {
  LoadAdvisor({
    required Iterable<Workout> workouts,
    required this.exercises,
    required this.now,
    this.level = ExperienceLevel.intermediate,
    this.grid = plainGrid,
    this.barWeight = 20,
  }) : _history = TrainingHistory(workouts: workouts.toList());

  final TrainingHistory _history;
  final Map<String, Exercise> exercises;
  final DateTime now;
  final ExperienceLevel level;
  final LoadGrid grid;

  /// The lifter's barbell, the light start of a barbell lift.
  final double barWeight;

  /// The weight for [working] sets of [exercise] under [rule]; `null`
  /// where a weight makes no sense (bodyweight, bands) or the plan has no
  /// rep target. On a Readiness day ([ease], READINESS_PLAN.md §11.6) a
  /// step that would raise the weight gives last time's instead, and on a
  /// lighter day a set without a RIR target about 95 % of it.
  LoadSuggestion? suggest(
    Exercise exercise,
    List<PlannedSet> working, {
    ProgressionRule rule = ProgressionRule.doubleProgression,
    ReadinessEase ease = ReadinessEase.none,
  }) {
    final reps = working.firstOrNull?.reps;
    if (reps == null || !reps.isNumeric) return null;
    final weights = grid(exercise);
    final history = _history.of(exercise.id);
    final sessions = ruleSessions(history);
    final last = sessions.lastOrNull;
    if (last != null && last.weight > 0) {
      final lastReps = last.reps(1).first;
      if (lastReps >= reps.min! - 2 && lastReps <= reps.max! + 3) {
        final step = nextRuleStep(
          rule: rule,
          working: working,
          history: history,
          grid: weights,
        );
        if (step?.weight case final weight? when weight > 0) {
          if (ease == ReadinessEase.none) {
            return LoadSuggestion(
              kilograms: weight,
              source: LoadSource.progression,
            );
          }
          return _eased(
            ease,
            weights,
            working,
            weight: weight,
            last: step!.outcome.isIncrease
                ? (step.baseWeight ?? last.weight)
                : null,
            reset: step.outcome.isReset,
          );
        }
      }
    }
    final targetReps = reps.max! + (working.first.rir?.round() ?? 1);
    final max = _estimate(exercise.id);
    if (max != null) {
      return _fromMax(max, targetReps, weights, LoadSource.estimatedMax);
    }
    if (_isUnloaded(exercise)) return null;
    final related = _relatedMax(exercise);
    if (related != null) {
      return _fromMax(related * 0.8, targetReps, weights, LoadSource.related);
    }
    return _starter(exercise, weights);
  }

  /// The progression's [weight] on a Readiness day: [last] (last time's
  /// weight) when the step raised it, and on a lighter day about 95 % of
  /// it where the sets have no RIR target, as the tips give it. A reset
  /// is lighter already.
  LoadSuggestion _eased(
    ReadinessEase ease,
    WeightGrid weights,
    List<PlannedSet> working, {
    required double weight,
    double? last,
    bool reset = false,
  }) {
    final held = last != null && last < weight ? last : weight;
    final noTarget = working.every((set) => set.rir == null);
    final kilograms = ease == ReadinessEase.lighter && noTarget && !reset
        ? easedWeight(weights, held)
        : held;
    return LoadSuggestion(
      kilograms: kilograms,
      source: LoadSource.progression,
      held: held < weight,
    );
  }

  LoadSuggestion? _fromMax(
    double max,
    int reps,
    WeightGrid weights,
    LoadSource source,
  ) {
    final kilograms = weights.atMost(epleyWeightFor(max, reps));
    if (kilograms <= 0) return null;
    return LoadSuggestion(kilograms: kilograms, source: source);
  }

  double? _estimate(String exerciseId) =>
      recentMax(_history.of(exerciseId), now: now);

  /// The best estimate among exercises of the same movement on the same
  /// kind of equipment, the closest kind of strength the log knows.
  double? _relatedMax(Exercise exercise) {
    final family = movementOf(exercise);
    if (family == MovementFamily.other) return null;
    final equipment = exercise.equipment.firstOrNull;
    double? best;
    for (final other in exercises.values) {
      if (other.id == exercise.id) continue;
      if (movementOf(other) != family) continue;
      if (other.equipment.firstOrNull != equipment) continue;
      final max = _estimate(other.id);
      if (max != null && (best == null || max > best)) best = max;
    }
    return best;
  }

  /// A light start for an exercise never done: the empty bar, light
  /// dumbbells, a light stack. A beginner starts lighter still.
  LoadSuggestion? _starter(Exercise exercise, WeightGrid weights) {
    final compound = movementOf(exercise).isCompound;
    final factor = switch (level) {
      ExperienceLevel.beginner => 1.0,
      ExperienceLevel.intermediate => 1.5,
      ExperienceLevel.advanced => 2.0,
    };
    final kilograms = switch (exercise.equipment.firstOrNull) {
      Equipment.barbell || Equipment.smithMachine => barWeight,
      Equipment.ezBar => 10.0,
      Equipment.trapBar => 25.0,
      Equipment.dumbbell ||
      Equipment.kettlebell => (compound ? 8.0 : 4.0) * factor,
      Equipment.machine ||
      Equipment.cable ||
      Equipment.sledMachine => (compound ? 20.0 : 10.0) * factor,
      _ => null,
    };
    if (kilograms == null) return null;
    final rounded = weights.nearest(kilograms);
    return rounded <= 0
        ? null
        : LoadSuggestion(kilograms: rounded, source: LoadSource.starter);
  }
}

/// Exercises done without a load to add: the body alone, or a band.
bool _isUnloaded(Exercise exercise) {
  final equipment = exercise.equipment;
  if (equipment.isEmpty) return true;
  return equipment.every(
    (id) =>
        id == Equipment.bodyweight ||
        id == Equipment.band ||
        id == Equipment.pullUpBar ||
        id == Equipment.dipStation ||
        id == Equipment.bench ||
        id == Equipment.abWheel ||
        id == Equipment.stabilityBall,
  );
}
