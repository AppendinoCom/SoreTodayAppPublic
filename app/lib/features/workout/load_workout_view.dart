import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/gym_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../data/tips_providers.dart';
import '../../data/workout_providers.dart';
import '../../domain/bands/band_role_of.dart';
import '../../domain/bands/band_scale.dart';
import '../../domain/cardio/cardio.dart';
import '../../domain/free_workout/free_plan.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/previous_performance.dart';
import '../../domain/model/routine.dart';
import '../../domain/model/slot.dart';
import '../../domain/model/workout.dart';
import '../../domain/program_resolver.dart';
import '../../domain/run/program_run.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/tips/tip_history.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/percent_references.dart';
import '../../domain/workout_sheet/workout_day.dart';
import 'workout_view.dart';

/// The workout screen's view of [workout]: its plan, sheets with last
/// time's sets, the exercises and notes. Also lays out a workout not
/// started yet (the watch's preview of today's day). [openKeyOf] picks the
/// open card from the sheets.
Future<WorkoutView> loadWorkoutView(
  Ref ref,
  Workout workout, {
  String? Function(List<ExerciseSheet> sheets)? openKeyOf,
  bool isEditing = false,
}) async {
  final workouts = ref.read(workoutRepositoryProvider);
  final run = await ref.read(programRepositoryProvider).activeRun();
  // A workout outside a program is trained by the plan it carries.
  final ownPlan = workout.isFree ? freePlanOf(workout) : null;
  final programDay = ownPlan == null ? _planOf(workout, run) : null;
  final planned =
      ownPlan ??
      (programDay == null
          ? null
          : withWorkoutChanges(programDay, workout.slotPatches));
  final prefs = await ref.read(prefsProvider.future);
  final tracksEffort = workoutTracksEffort(
    setting: prefs.trackEffort,
    programEffort: programDay == null ? null : run?.program.effort,
    routineEffort: ownPlan?.effort,
  );
  final day = shownPlan(planned, tracksEffort: tracksEffort);
  final exerciseIds = {
    for (final slot in day?.slots ?? const <Slot>[]) slot.exerciseId,
    for (final exercise in workout.exercises) exercise.exerciseId,
  };
  final previous = await workouts.previousPerformances(
    exerciseIds,
    before: workout.startedAt,
    exceptWorkoutId: workout.id,
  );
  // The placeholders of the set rows count from the same past as the
  // weight tips.
  final history = await ref
      .read(tipsRepositoryProvider)
      .load(
        {
          ...exerciseIds,
          for (final slot in day?.slots ?? const <Slot>[])
            if (slot.usesPercent) slot.maxExerciseId,
        },
        exceptWorkoutId: workout.id,
        before: workout.startedAt,
      );
  final exercises = await ref.read(exerciseCatalogueProvider.future);
  // The bands of the gym trained at: wait for the gyms, so a workout
  // opened first thing does not fall back to plain colours.
  await ref.read(gymsProvider.future);
  final sheets = _sheetsOf(
    ref,
    workout,
    day,
    exercises: exercises,
    prefs: prefs,
    previous: previous,
    history: history,
  );
  final openKey = openKeyOf?.call(sheets);
  return WorkoutView(
    workout: workout,
    program: day == null || ownPlan != null ? null : run?.program,
    day: day,
    plannedDay: planned,
    tracksEffort: tracksEffort,
    runDay: programDay,
    baseDay: day == null || ownPlan != null
        ? null
        : resolveProgramDay(
            run!.program,
            workout.position!.weekNumber,
            workout.position!.dayId,
          ),
    sheets: sheets,
    exercises: exercises,
    notes: await ref.read(workoutExerciseNotesProvider).of(exerciseIds),
    openKey: openKey,
    isEditing: isEditing,
  );
}

/// The sheets of [workout] by its plan [day]: with the bands of the gym,
/// and the weights planned as a percentage in the empty fields.
List<ExerciseSheet> _sheetsOf(
  Ref ref,
  Workout workout,
  Routine? day, {
  required Map<String, Exercise> exercises,
  required AppPrefs prefs,
  required Map<String, PreviousPerformance> previous,
  required TrainingHistory history,
}) {
  final gym = ref.read(activeGymProvider);
  return withPercentReferences(
    buildWorkoutSheets(
      plan: day == null
          ? null
          : withGymBands(
              day,
              roleOf: (id) => _bandRoleOf(exercises[id]),
              weights: gym?.weights,
            ),
      workout: workout,
      previous: previous,
      history: history,
      distanceIds: distanceExerciseIds(exercises.values),
    ),
    exercises: exercises,
    prefs: prefs,
    gym: gym,
    history: history,
    now: workout.startedAt,
  );
}

BandRole? _bandRoleOf(Exercise? exercise) =>
    exercise == null ? null : defaultBandRoleOf(exercise);

/// The plan of the workout's day, as it stood in the workout's cycle.
Routine? _planOf(Workout workout, ProgramRun? run) {
  final position = workout.position;
  if (position == null || run?.program.id != position.programId) return null;
  if (!run!.program.days.any((day) => day.id == position.dayId)) return null;
  return resolveRunDay(
    run.program,
    run.changes,
    cycle: position.cycle,
    weekNumber: position.weekNumber,
    dayId: position.dayId,
  );
}
