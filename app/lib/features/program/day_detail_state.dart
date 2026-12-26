import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/model/previous_performance.dart';
import '../../domain/model/routine.dart';
import '../../domain/model/slot.dart';
import '../../domain/model/workout.dart';
import '../../domain/run/day_status.dart';
import 'run_state.dart';

/// One day of the run laid out for reading: its plan, where it stands,
/// what is logged in it and what was done last time.
class DayDetail {
  const DayDetail({
    required this.state,
    required this.weekNumber,
    required this.plan,
    required this.status,
    required this.previous,
    this.workout,
  });

  final RunState state;
  final int weekNumber;
  final Routine plan;
  final DayStatus status;

  /// The day's own workout with everything logged in it, if it was begun.
  final Workout? workout;

  /// Per exercise, the sets of the last workout before this day's.
  final Map<String, PreviousPerformance> previous;

  /// Sets logged for a slot in the day's workout, warm-ups left out.
  int loggedSetsOf(Slot slot) => _workSets(
    workout?.exercises
            .where((exercise) => exercise.slotId == slot.id)
            .expand((exercise) => exercise.sets) ??
        const [],
  );

  /// Sets logged in the day's workout, warm-ups left out.
  int get loggedSets => _workSets(
    workout?.exercises.expand((exercise) => exercise.sets) ?? const [],
  );

  static int _workSets(Iterable<LoggedSet> sets) =>
      sets.where((set) => set.type != SetType.warmup).length;
}

/// The day `(week, dayId)` of the active run; `null` when there is no run
/// or the program has no such day.
final dayDetailProvider = FutureProvider.autoDispose
    .family<DayDetail?, (int, String)>((ref, day) async {
      final (week, dayId) = day;
      final state = await ref.watch(runStateProvider.future);
      if (state == null ||
          week < 1 ||
          week > state.run.weekCount ||
          !state.run.program.days.any((d) => d.id == dayId)) {
        return null;
      }
      final workouts = ref.watch(workoutRepositoryProvider);
      final plan = state.progress.plan(week, dayId);
      final begun = state.progress.workoutAt(week, dayId);
      final workout = begun == null ? null : await workouts.find(begun.id);
      return DayDetail(
        state: state,
        weekNumber: week,
        plan: plan,
        status: state.progress.statusOf(week, dayId),
        workout: workout,
        previous: await workouts.previousPerformances(
          {for (final slot in plan.slots) slot.exerciseId},
          before: workout?.startedAt ?? ref.watch(clockProvider)(),
          exceptWorkoutId: workout?.id,
        ),
      );
    });
