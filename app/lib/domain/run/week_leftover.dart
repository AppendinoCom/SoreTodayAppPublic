import 'package:collection/collection.dart';

import '../calendar/lifter_calendar.dart';
import '../model/workout.dart';
import 'run_progress.dart';
import 'skipped_day.dart';

/// A program week the lifter began in an earlier calendar week and did not
/// finish, now that a new calendar week has started (ADR 0007): "Week 6
/// has Day 4 left" on a Monday.
class WeekLeftover {
  const WeekLeftover({
    required this.weekNumber,
    required this.days,
    required this.nextWeekDay,
  });

  final int weekNumber;

  /// The open training days of the week, in order; the first is up next.
  final List<ProgramPosition> days;

  /// The first open training day of a later week: where skipping the rest
  /// of this one leads. `null` when no later week has one, so skipping the
  /// rest ends the cycle.
  final ProgramPosition? nextWeekDay;

  /// Names the situation, so an answer to it holds for it alone:
  /// `<program>:<cycle>:<week>`.
  String keyOf(String programId, int cycle) => '$programId:$cycle:$weekNumber';
}

/// The leftover of the week that is up next, or `null` when that week began
/// in this calendar week, was never begun, or nothing is up next.
///
/// Calendar weeks are the lifter's: [utcOffsetMinutes] east of UTC, weeks
/// beginning on [firstWeekday] (ISO, 1 Monday … 7 Sunday).
WeekLeftover? weekLeftoverOf(
  RunProgress progress, {
  required DateTime now,
  required int utcOffsetMinutes,
  required int firstWeekday,
}) {
  final next = progress.next;
  if (next == null) return null;
  final week = next.weekNumber;
  final begun = progress.workouts
      .where((workout) => workout.position?.weekNumber == week)
      .map((workout) => workout.startedAt)
      .minOrNull;
  if (begun == null) return null;
  String weekOf(DateTime moment) =>
      weekStartOf(localDayOf(moment, utcOffsetMinutes), firstWeekday);
  if (weekOf(begun).compareTo(weekOf(now)) >= 0) return null;
  final days = [
    for (final day in progress.trainingDays)
      if (day.weekNumber == week && progress.isOpen(day)) day,
  ];
  if (days.isEmpty) return null;
  return WeekLeftover(
    weekNumber: week,
    days: days,
    nextWeekDay: progress.trainingDays.firstWhereOrNull(
      (day) => day.weekNumber > week && progress.isOpen(day),
    ),
  );
}

/// [day] and every open training day after it in its week: what "Skip the
/// rest of this week" leaves out.
List<ProgramPosition> restOfWeekFrom(
  RunProgress progress,
  ProgramPosition day,
) {
  final index = progress.trainingDays.indexWhere(
    (training) =>
        training.weekNumber == day.weekNumber && training.dayId == day.dayId,
  );
  if (index < 0) return const [];
  return [
    for (final training in progress.trainingDays.skip(index))
      if (training.weekNumber == day.weekNumber && progress.isOpen(training))
        training,
  ];
}

/// The run's skipped days once [days] are skipped at [at]. Days already
/// finished or skipped stay as they are; entries of other cycles are kept.
List<SkippedDay> skipDays(
  RunProgress progress,
  Iterable<ProgramPosition> days,
  DateTime at,
) => [
  ...progress.run.skipped,
  for (final day in days)
    if (progress.isOpen(day))
      SkippedDay(
        cycle: progress.run.cycle,
        weekNumber: day.weekNumber,
        dayId: day.dayId,
        skippedAt: at,
      ),
];

/// The run's skipped days with [days] trained after all: "Do it anyway",
/// or the undo of a skip.
List<SkippedDay> unskipDays(
  RunProgress progress,
  Iterable<ProgramPosition> days,
) => [
  for (final skipped in progress.run.skipped)
    if (!days.any(
      (day) => skipped.isAt(progress.run.cycle, day.weekNumber, day.dayId),
    ))
      skipped,
];

/// The day up next once [days] are skipped: what a skip will lead to,
/// said before it is done. `null` when the cycle would be done.
ProgramPosition? nextAfterSkipping(
  RunProgress progress,
  Iterable<ProgramPosition> days,
  DateTime at,
) => RunProgress(
  progress.run.withSkipped(skipDays(progress, days, at)),
  progress.workouts,
).next;

/// Whether [day] can be skipped: a training day still open.
bool canSkip(RunProgress progress, int weekNumber, String dayId) =>
    progress.trainingDays.any(
      (day) =>
          day.weekNumber == weekNumber &&
          day.dayId == dayId &&
          progress.isOpen(day),
    );
