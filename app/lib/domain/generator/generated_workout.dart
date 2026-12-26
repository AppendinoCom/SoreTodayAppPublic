import '../library/movement.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../plan/day_estimate.dart';
import 'prescription.dart';
import 'workout_focus.dart';

/// One exercise of a generated workout and why it is there.
class GeneratedPick {
  const GeneratedPick({required this.exercise, required this.muscle});

  final Exercise exercise;

  /// The muscle the exercise was chosen for.
  final String muscle;

  bool get isCompound => movementOf(exercise).isCompound;
}

/// A generated workout: a routine and what each of its slots is for.
class GeneratedWorkout {
  const GeneratedWorkout({
    required this.focus,
    required this.routine,
    required this.picks,
  });

  /// What it is about; never [WorkoutFocus.auto].
  final WorkoutFocus focus;
  final Routine routine;

  /// One per slot of [routine], in its order.
  final List<GeneratedPick> picks;

  int get seconds => estimateDaySeconds(routine);

  /// The time it takes, in whole minutes.
  int get minutes => (seconds / 60).ceil();

  int get workSets => countWorkSets(routine);

  /// This workout without the slot at [index].
  GeneratedWorkout withoutSlot(int index) => GeneratedWorkout(
    focus: focus,
    routine: Routine(
      id: routine.id,
      name: routine.name,
      slots: [...routine.slots]..removeAt(index),
    ),
    picks: [...picks]..removeAt(index),
  );

  /// This workout with [exercise] in the slot at [index]; the slot keeps
  /// its id and how many sets it has, the sets are those [exercise] asks
  /// for.
  GeneratedWorkout withExercise(
    int index,
    Exercise exercise, {
    bool withRir = false,
  }) {
    final old = routine.slots[index];
    final warmups = old.sets.where((s) => s.type == SetType.warmup).length;
    final working = old.sets.length - warmups;
    return GeneratedWorkout(
      focus: focus,
      routine: Routine(
        id: routine.id,
        name: routine.name,
        slots: [...routine.slots]
          ..[index] = buildSlot(
            old.id,
            exercise,
            warmups: movementOf(exercise).isCompound ? warmups : 0,
            working: working,
            withRir: withRir,
          ),
      ),
      picks: [...picks]
        ..[index] = GeneratedPick(
          exercise: exercise,
          muscle: picks[index].muscle,
        ),
    );
  }
}

/// A slot of [exercise]: [warmups] warm-up sets, then [working] working
/// sets as [workingSet] prescribes them (by default [workingSetFor]).
Slot buildSlot(
  String id,
  Exercise exercise, {
  required int warmups,
  required int working,
  required bool withRir,
  PlannedSet Function(Exercise exercise)? workingSet,
}) => Slot(
  id: id,
  exerciseId: exercise.id,
  sets: [
    ...warmupSets(warmups),
    for (var i = 0; i < working; i++)
      workingSet?.call(exercise) ?? workingSetFor(exercise, withRir: withRir),
  ],
);
