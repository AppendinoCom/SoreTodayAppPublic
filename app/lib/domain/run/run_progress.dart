import 'package:collection/collection.dart';

import '../model/routine.dart';
import '../model/workout.dart';
import 'day_status.dart';
import 'program_run.dart';

/// How far a lifter is in the current cycle of a run, judged from the
/// workouts of that cycle.
class RunProgress {
  RunProgress(this.run, Iterable<Workout> workouts)
    : workouts = [
        for (final workout in workouts)
          if (workout.position?.programId == run.program.id &&
              workout.position?.cycle == run.cycle)
            workout,
      ].sortedBy((workout) => workout.startedAt);

  final ProgramRun run;

  /// Workouts of this cycle, oldest first.
  final List<Workout> workouts;

  final _plans = <(int, String), Routine>{};

  late final Map<(int, String), List<Workout>> _byDay = groupBy(
    workouts,
    (workout) => (workout.position!.weekNumber, workout.position!.dayId),
  );

  /// The plan of a day of this cycle. Resolved once, so a screen can ask
  /// for it as often as it likes.
  Routine plan(int weekNumber, String dayId) =>
      _plans[(weekNumber, dayId)] ??= run.day(weekNumber, dayId);

  /// Every training day of the cycle in order; rest days are left out.
  late final List<ProgramPosition> trainingDays = [
    for (var week = 1; week <= run.weekCount; week++)
      for (final day in run.program.days)
        if (!plan(week, day.id).isRest) run.position(week, day.id),
  ];

  /// Whether a week has the day at all. One whose exercises are all in
  /// other weeks is not part of it (a week of five days in a program of
  /// six); a day of rest of the cycle is, and so is a day that was trained.
  bool isInWeek(int weekNumber, String dayId) =>
      !plan(weekNumber, dayId).isRest ||
      workoutAt(weekNumber, dayId) != null ||
      run.program.days.any((day) => day.id == dayId && day.isRest);

  /// The workout of a day; the latest one when it was trained twice.
  Workout? workoutAt(int weekNumber, String dayId) =>
      _byDay[(weekNumber, dayId)]?.lastOrNull;

  bool isCompleted(int weekNumber, String dayId) =>
      _byDay[(weekNumber, dayId)]?.any(
        (workout) => workout.completedAt != null,
      ) ??
      false;

  /// Whether the lifter skipped a day of this cycle. A day trained anyway
  /// is not skipped any more, whatever the run still holds.
  bool isSkipped(int weekNumber, String dayId) =>
      !isCompleted(weekNumber, dayId) &&
      run.skipped.any((day) => day.isAt(run.cycle, weekNumber, dayId));

  /// A training day still to train: neither finished nor skipped.
  bool isOpen(ProgramPosition day) =>
      !isCompleted(day.weekNumber, day.dayId) &&
      !isSkipped(day.weekNumber, day.dayId);

  /// The day to train now: the one the lifter moved "up next" to, else the
  /// one left unfinished last, otherwise the first open training day after
  /// the last one trained. `null` once the cycle is done.
  ///
  /// It follows what was trained last rather than the first gap, so a day
  /// left behind does not hold the run back; skipped days are stepped over.
  late final ProgramPosition? next = _pointed ?? _following;

  /// The pointer's day, while the pointer still holds.
  ProgramPosition? get _pointed {
    final pointer = run.pointer;
    if (pointer == null) return null;
    final isSuperseded = workouts.any(
      (workout) => !workout.startedAt.isBefore(pointer.setAt),
    );
    if (isSuperseded ||
        isCompleted(pointer.weekNumber, pointer.dayId) ||
        isSkipped(pointer.weekNumber, pointer.dayId)) {
      return null;
    }
    return trainingDays.firstWhereOrNull(
      (day) =>
          day.weekNumber == pointer.weekNumber && day.dayId == pointer.dayId,
    );
  }

  ProgramPosition? get _following {
    if (trainingDays.isEmpty) return null;
    final last = workouts.lastOrNull?.position;
    if (last == null) return trainingDays.firstWhereOrNull(isOpen);
    if (!isCompleted(last.weekNumber, last.dayId) &&
        !isSkipped(last.weekNumber, last.dayId)) {
      return last;
    }
    final index = trainingDays.indexWhere(
      (day) => day.weekNumber == last.weekNumber && day.dayId == last.dayId,
    );
    if (index < 0) return _firstAfter(last);
    return trainingDays.skip(index + 1).firstWhereOrNull(isOpen);
  }

  /// For a last workout on a day the plan no longer trains.
  ProgramPosition? _firstAfter(ProgramPosition last) {
    final dayOrder = {
      for (final (index, day) in run.program.days.indexed) day.id: index,
    };
    return trainingDays.firstWhereOrNull(
      (day) =>
          isOpen(day) &&
          (day.weekNumber > last.weekNumber ||
              (day.weekNumber == last.weekNumber &&
                  dayOrder[day.dayId]! > (dayOrder[last.dayId] ?? -1))),
    );
  }

  /// Every training day lies behind the run.
  bool get isCycleDone => trainingDays.isNotEmpty && next == null;

  DayStatus statusOf(int weekNumber, String dayId) {
    if (isCompleted(weekNumber, dayId)) return DayStatus.done;
    if (isSkipped(weekNumber, dayId)) return DayStatus.skipped;
    if (workoutAt(weekNumber, dayId) != null) return DayStatus.inProgress;
    if (plan(weekNumber, dayId).isRest) return DayStatus.rest;
    final upNext = next;
    return upNext?.weekNumber == weekNumber && upNext?.dayId == dayId
        ? DayStatus.upNext
        : DayStatus.planned;
  }

  /// The week the run is in: the one of the day that is up next, or the
  /// last one once the cycle is done.
  int get currentWeek => next?.weekNumber ?? run.weekCount;

  /// Training days of the cycle that are finished.
  late final int completedCount = trainingDays
      .where((day) => isCompleted(day.weekNumber, day.dayId))
      .length;

  /// Finished, skipped and planned training days of one week.
  ({int done, int skipped, int total}) weekTally(int weekNumber) {
    final days = trainingDays.where((day) => day.weekNumber == weekNumber);
    return (
      done: days.where((day) => isCompleted(weekNumber, day.dayId)).length,
      skipped: days.where((day) => isSkipped(weekNumber, day.dayId)).length,
      total: days.length,
    );
  }

  bool isWeekDone(int weekNumber) {
    final tally = weekTally(weekNumber);
    return tally.total > 0 && tally.done == tally.total;
  }

  /// The workout of this cycle that was finished last.
  late final Workout? lastFinished = workouts
      .where((workout) => workout.completedAt != null)
      .sortedBy((workout) => workout.completedAt!)
      .lastOrNull;
}
