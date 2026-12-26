import '../../domain/cardio/weekly_mix.dart';
import '../../domain/plan/day_range.dart';
import '../../domain/recovery/recovery.dart';
import '../../domain/recovery/recovery_summary.dart';
import '../../domain/run/run_progress.dart';
import '../../domain/week_plan/week_plan.dart';

/// This week at a glance on Today: strength days done of those planned,
/// cardio minutes and what still recovers.
class WeekGlance {
  const WeekGlance({
    required this.strengthDone,
    required this.strengthPlanned,
    required this.programWeek,
    required this.cardioMinutes,
    required this.cardioTarget,
    required this.tired,
    required this.hasHistory,
    this.isCycle = false,
  });

  final int strengthDone;

  /// Whether the tally is of a cycle of the program that is not seven days
  /// long, and so not of this week.
  final bool isCycle;

  /// Days the program or the week plan has for this week; `null` when
  /// nothing is planned.
  final int? strengthPlanned;

  /// The week of the program the tally is about; `null` without one.
  final int? programWeek;
  final int cardioMinutes;

  /// The week's cardio minutes to reach; `null` without a cardio plan.
  final int? cardioTarget;

  /// The muscles that still recover, most tired first (at most two).
  final List<String> tired;

  /// Whether anything was ever trained; before, recovery says nothing.
  final bool hasHistory;
}

/// [WeekGlance] from the run of the program the lifter follows ([run],
/// `null` for none), else from their [schedule] for the calendar week and
/// the days of it they [trained]; with the cardio [cardio] week and the
/// [recovery] of their muscles.
WeekGlance weekGlanceOf({
  required RunProgress? run,
  required List<PlannedDay>? schedule,
  required int trainedDays,
  required WeekProgress? cardio,
  required RecoveryState recovery,
  required bool hasHistory,
}) {
  final week = run?.currentWeek;
  final tally = week == null ? null : run!.weekTally(week);
  final planned = schedule?.where((day) => day.routineId != null).length;
  return WeekGlance(
    strengthDone: tally?.done ?? trainedDays,
    // A skipped day is not planned any more.
    strengthPlanned: switch (tally) {
      final t? => t.total - t.skipped,
      null => planned == 0 ? null : planned,
    },
    isCycle: tally != null && cycleDaysOf(run!.run.program) != null,
    programWeek: week,
    cardioMinutes: cardio?.minutesDone ?? 0,
    cardioTarget: switch (cardio?.mix.minutes) {
      final minutes? when minutes > 0 => minutes,
      _ => null,
    },
    tired: [
      for (final muscle in tiredMuscles(recovery, limit: 2)) muscle.muscle,
    ],
    hasHistory: hasHistory,
  );
}
