import '../choices/choice_edit.dart';
import '../choices/choice_progress.dart';
import '../gym/gym.dart';
import '../gym/gym_fit.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/slot.dart';
import '../model/workout.dart';
import '../program_resolver.dart';
import 'band_role_of.dart';
import 'band_scale.dart';

/// Fewer reps than this on every working set of the last session of an
/// exercise: the lifter cannot do it properly unassisted yet.
const _unassistedReps = 3;

/// The band-assisted exercise of [exerciseId] among [exercises]: one whose
/// band assists and whose name is the same once "band" and "assisted" are
/// left out ("Band Assisted Pull-Up" for "Pull-Up"). `null` for none.
Exercise? assistedVariantOf(Exercise exercise, Iterable<Exercise> exercises) {
  if (defaultBandRoleOf(exercise) != null) return null;
  final base = _baseName(exercise.storedName);
  for (final candidate in exercises) {
    if (candidate.isArchived || candidate.id == exercise.id) continue;
    if (defaultBandRoleOf(candidate) != BandRole.assistance) continue;
    if (_baseName(candidate.storedName) == base) return candidate;
  }
  return null;
}

String _baseName(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r'\b(band|banded|assisted|assist)\b'), '')
    .replaceAll(RegExp('[^a-z0-9]'), '');

/// Whether the lifter is not doing [exercise] unassisted yet, by their
/// log: the assisted [variant] was trained more lately than the exercise
/// itself, or the exercise's last session had fewer than three reps on
/// every working set.
bool needsAssistance(
  Exercise exercise,
  Exercise variant,
  List<Workout> workouts,
) {
  final plain = _lastSession(exercise.id, workouts);
  final assisted = _lastSession(variant.id, workouts);
  if (assisted != null && (plain == null || assisted.at.isAfter(plain.at))) {
    return true;
  }
  if (plain == null || plain.reps.isEmpty) return false;
  return plain.reps.every((reps) => reps < _unassistedReps);
}

typedef _Session = ({DateTime at, List<int> reps, List<LoggedSet> sets});

_Session? _lastSession(String exerciseId, List<Workout> workouts) {
  _Session? last;
  for (final workout in workouts) {
    for (final done in workout.exercises) {
      if (done.exerciseId != exerciseId) continue;
      final sets = [
        for (final set in done.sets)
          if (set.type != SetType.warmup) set,
      ];
      if (sets.isEmpty) continue;
      if (last != null && !workout.startedAt.isAfter(last.at)) continue;
      last = (
        at: workout.startedAt,
        reps: [for (final set in sets) ?set.reps],
        sets: sets,
      );
    }
  }
  return last;
}

/// The band a session of a band exercise starts from: one step harder on
/// the ladder than last time's hardest set when it reached the top of
/// [planned]'s range with reps to spare, else last time's band. The first
/// time: the most help for assistance (the heaviest band), the lightest
/// band as the load. `null` for an empty ladder.
String? startingBand(
  ChoiceScale ladder, {
  required List<Workout> workouts,
  required String exerciseId,
  PlannedSet? planned,
}) {
  if (ladder.isEmpty) return null;
  final last = _lastSession(exerciseId, workouts);
  final onLadder = [
    for (final set in last?.sets ?? const <LoggedSet>[])
      if (ladder.difficultyOf(set.weightText) != null) set,
  ];
  if (onLadder.isEmpty) {
    final easiest = ladder.easiestFirst;
    return ladder.bandRole == BandRole.assistance
        ? easiest.first.label
        : easiest.firstWhere((v) => v.label != noBandLabel).label;
  }
  final hardest = onLadder.reduce(
    (a, b) =>
        ladder.difficultyOf(b.weightText)! > ladder.difficultyOf(a.weightText)!
        ? b
        : a,
  );
  final tip = choiceTipOf(ladder, planned: planned, previous: hardest);
  return tip?.value.label ?? ladder.valueOf(hardest.weightText)!.label;
}

/// A smart session's slots and their exercises with bands put in:
///
/// * an exercise the lifter cannot do unassisted yet ([needsAssistance])
///   becomes its band-assisted variant where the [gym] allows it;
/// * every slot whose band is picked per set logs on the gym's band
///   ladder, aiming at the [startingBand].
///
/// Gives back the slots and, in their order, the exercises done.
({List<Slot> slots, List<Exercise> exercises}) withSmartBands({
  required List<Slot> slots,
  required List<Exercise> picked,
  required Map<String, Exercise> catalogue,
  required List<Workout> workouts,
  Gym? gym,
}) {
  final outSlots = <Slot>[];
  final outExercises = <Exercise>[];
  for (final (index, slot) in slots.indexed) {
    var exercise = picked[index];
    final variant = assistedVariantOf(exercise, catalogue.values);
    if (variant != null &&
        canDoIn(variant, gym) &&
        needsAssistance(exercise, variant, workouts)) {
      exercise = variant;
    }
    var done = exercise.id == slot.exerciseId
        ? slot
        : applySlotPatch(slot, {'exercise': exercise.id});
    final role = defaultBandRoleOf(exercise);
    if (role != null && role.isPicked) {
      final ladder = resolveChoices(gymBandScale(role), gym?.weights);
      final working = [
        for (final set in done.sets)
          if (set.type == SetType.working) set,
      ];
      done = withChoices(
        done,
        gymBandScale(
          role,
          target: startingBand(
            ladder,
            workouts: workouts,
            exerciseId: exercise.id,
            planned: working.isEmpty ? null : working.first,
          ),
        ),
      );
    }
    outSlots.add(done);
    outExercises.add(exercise);
  }
  return (slots: outSlots, exercises: outExercises);
}
