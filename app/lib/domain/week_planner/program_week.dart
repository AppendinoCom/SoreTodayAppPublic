import '../model/exercise.dart';
import '../run/run_calendar.dart';
import '../run/run_progress.dart';
import '../week_plan/calendar_day.dart';
import '../week_plan/week_plan.dart';
import 'program_proposals.dart';
import 'strength_load.dart';

/// The program's scheduled days of the week of [today] after this week's
/// [moves] (the same moves a routine week takes, `DayMove`): day to the
/// id of the program day trained on it. The program's own schedule stays
/// as it is; a move is over when its week is. A day without exercises in
/// this week is not among them. Empty for a program without a schedule.
Map<CalendarDay, String> programDaysOfWeek(
  RunProgress progress,
  Iterable<DayMove> moves,
  CalendarDay today,
) {
  final calendar = RunCalendar(progress, today);
  if (!calendar.hasSchedule) return const {};
  final scheduled = calendar.daysOf(calendar.weekOf(today));
  return {
    for (final day in weekSchedule(WeekPlan(scheduled), moves, today))
      if (day.routineId != null) day.day: day.routineId!,
  };
}

/// The program days of the week of [today] as the proposals see them
/// ([ProgramSlot]): on their day after this week's [moves], each with what
/// it trains and whether a workout of it was started.
List<ProgramSlot> programSlots(
  RunProgress progress,
  Iterable<DayMove> moves,
  CalendarDay today,
  Map<String, Exercise> exercises,
) {
  final week = RunCalendar(progress, today).weekOf(today);
  return [
    for (final MapEntry(key: day, value: dayId) in programDaysOfWeek(
      progress,
      moves,
      today,
    ).entries)
      if (progress.plan(week, dayId) case final routine)
        ProgramSlot(
          day: day,
          dayId: dayId,
          title: routine.name,
          load: loadOfRoutine(routine, exercises),
          trained: progress.workoutAt(week, dayId) != null,
        ),
  ]..sort((a, b) => a.day.compareTo(b.day));
}
