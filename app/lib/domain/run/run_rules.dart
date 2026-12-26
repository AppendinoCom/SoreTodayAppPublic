import 'dart:math' as math;

import 'day_status.dart';
import 'run_progress.dart';

/// What the lifter can do with a day of the run from where it stands.
enum DayAction {
  /// Nothing to train.
  none,
  start,

  /// Go on with the workout that is begun.
  resume,

  /// Look at the finished workout.
  open,

  /// Take the skip back and train the day after all.
  doAnyway,
}

DayAction dayActionOf(DayStatus status) => switch (status) {
  DayStatus.rest => DayAction.none,
  DayStatus.planned || DayStatus.upNext => DayAction.start,
  DayStatus.inProgress => DayAction.resume,
  DayStatus.done => DayAction.open,
  DayStatus.skipped => DayAction.doAnyway,
};

/// The number a new cycle gets: one past the current cycle and past every
/// cycle that already has workouts, so a new cycle never starts with
/// someone else's log in it.
int nextCycleNumber(int current, Iterable<int> loggedCycles) =>
    loggedCycles.fold(current, math.max) + 1;

/// Whether "up next" may be moved to a day: it has to be a training day
/// that is neither finished nor up next already.
bool canMoveUpNextTo(RunProgress progress, int weekNumber, String dayId) {
  final isTrainingDay = progress.trainingDays.any(
    (day) => day.weekNumber == weekNumber && day.dayId == dayId,
  );
  if (!isTrainingDay || progress.isCompleted(weekNumber, dayId)) return false;
  final next = progress.next;
  return next?.weekNumber != weekNumber || next?.dayId != dayId;
}

/// What restarting the current cycle takes away.
class CycleRestart {
  CycleRestart.of(RunProgress progress)
    : cycle = progress.run.cycle,
      workoutCount = progress.workouts.length,
      finishedCount = progress.workouts
          .where((workout) => workout.completedAt != null)
          .length;

  final int cycle;

  /// Workouts of the cycle, begun or finished; all of them are deleted.
  final int workoutCount;
  final int finishedCount;

  /// With nothing logged there is nothing to lose and nothing to confirm.
  bool get losesData => workoutCount > 0;
}
