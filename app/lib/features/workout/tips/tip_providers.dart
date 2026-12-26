import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/gym_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../data/tips_providers.dart';
import '../../../domain/gym/gym.dart';
import '../../../domain/model/week_kind.dart';
import '../../../domain/progression/percent_load.dart';
import '../../../domain/run/week_kinds.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/model/planned_set.dart';
import '../../../domain/tips/weight_tips.dart';
import '../../../domain/wellness/workout_readiness.dart';
import '../../../domain/workout_sheet.dart';
import '../../../domain/workout_sheet/sheet_tips.dart';
import '../workout_controller.dart';

/// What the history of a workout's tips is loaded for: its exercises and
/// those its percentages count from (ids in order, joined), and its start.
/// A record, so that a workout whose sets change but whose exercises stay
/// does not load the history again.
typedef _Scope = ({String exerciseIds, DateTime startedAt});

_Scope? _scopeOf(WorkoutView? view) {
  if (view == null || view.isFinished) return null;
  final ids = tipExerciseIds(view.sheets).toList()..sort();
  return (exerciseIds: ids.join('\n'), startedAt: view.workout.startedAt);
}

/// The exercises the tips of [sheets] need the history of.
Set<String> tipExerciseIds(Iterable<ExerciseSheet> sheets) => {
  for (final sheet in sheets) ...[sheet.exerciseId, ?percentMaxIdOf(sheet)],
};

/// The training history the tips of an open workout are counted from:
/// everything trained of its exercises before it. `null` while the workout
/// loads and for a finished one, which gets no tips.
///
/// It loads again when the exercises of the workout change (a swap), after
/// a wholesale change of the data, and when it is invalidated: whoever
/// resets the progress reference of an exercise does that.
final workoutTipHistoryProvider = FutureProvider.autoDispose
    .family<TrainingHistory?, String>((ref, workoutId) async {
      ref.watch(dataEpochProvider);
      final scope = ref.watch(
        workoutProvider(workoutId).select((state) => _scopeOf(state.value)),
      );
      if (scope == null) return null;
      return ref
          .watch(tipsRepositoryProvider)
          .load(
            scope.exerciseIds.split('\n').toSet(),
            exceptWorkoutId: workoutId,
            before: scope.startedAt,
          );
    });

/// One exercise of a workout: the workout's id and `ExerciseSheet.key`.
typedef SheetRef = ({String workoutId, String sheetKey});

/// The weight tips of one exercise of an open workout, counted again
/// whenever a set is logged. `SlotTips.none` until everything is loaded.
final sheetTipsProvider = Provider.autoDispose.family<SlotTips, SheetRef>((
  ref,
  key,
) {
  final view = ref.watch(workoutProvider(key.workoutId)).value;
  final history = ref.watch(workoutTipHistoryProvider(key.workoutId)).value;
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  final sheet = view?.sheetOf(key.sheetKey);
  if (view == null || history == null || sheet == null || view.isFinished) {
    return SlotTips.none;
  }
  return sheetTips(
    sheet,
    exercise: view.exercises[sheet.exerciseId],
    prefs: prefs,
    gym: ref.watch(activeGymProvider),
    history: history,
    now: ref.watch(clockProvider)(),
    week: _weekOf(view, sheet),
    routineRule: view.isFree
        ? view.workout.plan?.progression
        : view.day?.progression,
    ease: easeOf(view.workout.readiness),
  );
});

/// What the percentages of one exercise of an open workout come to, with
/// tips switched off, too: it is the plan, not advice. `null` without any,
/// and while the maximum is not known.
final sheetPercentLoadProvider = Provider.autoDispose
    .family<PercentLoad?, SheetRef>((ref, key) {
      final view = ref.watch(workoutProvider(key.workoutId)).value;
      final sheet = view?.sheetOf(key.sheetKey);
      if (view == null || sheet == null || percentMaxIdOf(sheet) == null) {
        return null;
      }
      final history = ref.watch(workoutTipHistoryProvider(key.workoutId)).value;
      if (history == null) return null;
      return sheetPercentLoad(
        sheet,
        exercise: view.exercises[sheet.exerciseId],
        prefs: ref.watch(prefsProvider).value ?? const AppPrefs(),
        gym: ref.watch(activeGymProvider),
        history: history,
        now: ref.watch(clockProvider)(),
      );
    });

/// The weight tips of every exercise of [view] from [history], as
/// [sheetTipsProvider] has them: for a workout laid out without a
/// controller (the watch's preview of today's day).
Map<String, SlotTips> tipsOfView(
  WorkoutView view,
  TrainingHistory history, {
  required AppPrefs prefs,
  required Gym? gym,
  required DateTime now,
}) => {
  for (final sheet in view.sheets)
    sheet.key: sheetTips(
      sheet,
      exercise: view.exercises[sheet.exerciseId],
      prefs: prefs,
      gym: gym,
      history: history,
      now: now,
      week: _weekOf(view, sheet),
      routineRule: view.isFree
          ? view.workout.plan?.progression
          : view.day?.progression,
      ease: easeOf(view.workout.readiness),
    ),
};

/// What the program says about the week [sheet] is trained in; nothing
/// for a workout outside a program.
WeekEffort _weekOf(WorkoutView view, ExerciseSheet sheet) {
  final program = view.program;
  final position = view.workout.position;
  final slotId = sheet.slot?.id;
  if (program == null || position == null || slotId == null) {
    return WeekEffort.none;
  }
  final week = weekEffortOf(
    program,
    weekNumber: position.weekNumber,
    dayId: position.dayId,
    slotId: slotId,
  );
  if (view.tracksEffort) return week;
  // Effort hidden: the sets carry no RIR, but the plan still stores its
  // targets, and a lighter week still reads as a deload by them.
  final stored = view.plannedDay?.slots
      .where((slot) => slot.id == slotId)
      .firstOrNull;
  return week.withStoredRirs([
    for (final set in stored?.sets ?? const <PlannedSet>[])
      if (set.type == SetType.working) set.rir,
  ]);
}

/// What the program week of a workout is for; normal outside a program.
/// An intro or a deload week shows the plan's effort as a limit.
final workoutWeekKindProvider = Provider.autoDispose.family<WeekKind, String>((
  ref,
  workoutId,
) {
  final view = ref.watch(workoutProvider(workoutId)).value;
  final program = view?.program;
  final position = view?.workout.position;
  if (program == null || position == null) return WeekKind.normal;
  return WeekKinds.of([program]).of(position);
});
