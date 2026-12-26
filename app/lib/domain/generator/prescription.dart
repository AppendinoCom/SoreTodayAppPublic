import '../library/movement.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/rep_target.dart';

/// Fewest and most working sets a generated slot gets.
const minWorkingSets = 2;
const maxWorkingSets = 4;
const defaultWorkingSets = 3;

/// The working set a generated workout prescribes for [exercise]: heavy
/// and long-rested for the big lifts, lighter and brisker the smaller
/// the movement. A target RIR only when the lifter asked for one.
PlannedSet workingSetFor(Exercise exercise, {required bool withRir}) {
  final family = movementOf(exercise);
  final isBodyweight = equipmentClassOf(exercise) == EquipmentClass.bodyweight;
  final (reps, rest) = switch (family) {
    MovementFamily.squat ||
    MovementFamily.hinge ||
    MovementFamily.power => (const RepTarget.range(6, 10), 150),
    MovementFamily.horizontalPress ||
    MovementFamily.overheadPress ||
    MovementFamily.pullUp ||
    MovementFamily.pulldown ||
    MovementFamily.row ||
    MovementFamily.dip => (const RepTarget.range(6, 10), 120),
    MovementFamily.lunge ||
    MovementFamily.bridge ||
    MovementFamily.uprightRow => (const RepTarget.range(8, 12), 90),
    MovementFamily.calfRaise ||
    MovementFamily.core ||
    MovementFamily.forearm ||
    MovementFamily.hipIsolation => (const RepTarget.range(12, 20), 60),
    _ => (const RepTarget.range(10, 15), 75),
  };
  return PlannedSet(
    // Without a load to add, more repetitions do the work.
    reps: isBodyweight && family.isCompound
        ? const RepTarget.range(8, 15)
        : reps,
    restSeconds: rest,
    rir: !withRir ? null : (family.isCompound ? 2 : 1),
  );
}

/// The warm-up sets before the working sets of a big lift: a light one,
/// and before the first lift of the workout a second, heavier one.
/// Warm-ups never carry a target RIR.
List<PlannedSet> warmupSets(int count) => [
  if (count > 0)
    const PlannedSet(
      type: SetType.warmup,
      reps: RepTarget.range(10, 10),
      restSeconds: 45,
      intensity: 'light',
    ),
  if (count > 1)
    const PlannedSet(
      type: SetType.warmup,
      reps: RepTarget.range(5, 5),
      restSeconds: 45,
      intensity: 'moderate',
    ),
];
