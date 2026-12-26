import '../model/exercise.dart';
import '../model/routine.dart';
import '../model/week_kind.dart';
import '../plan/day_estimate.dart';
import '../run/run_calendar.dart';
import '../run/run_progress.dart';
import '../week_plan/calendar_day.dart';
import '../week_plan/week_plan.dart';
import 'planned_session.dart';
import 'planner_input.dart';
import 'program_week.dart';
import 'strength_load.dart';

/// The kind of the week the program's run is in; normal without weeks.
WeekKind programWeekKind(RunProgress progress) {
  final weeks = progress.run.program.weeks;
  final week = progress.currentWeek;
  if (week < 1 || week > weeks.length) return WeekKind.normal;
  return weeks[week - 1].kind;
}

/// The program days still to train in the run's current week. With a
/// weekly schedule each sits on its weekday, or where this week's [moves]
/// put it ([programDaysOfWeek]); one whose weekday this calendar week
/// leaves free is a later week's and left out. Without a schedule they
/// come in the program's order, wherever the planner puts them.
List<StrengthCandidate> programCandidates(
  RunProgress progress,
  Map<String, Exercise> exercises, {
  List<DayMove> moves = const [],
  CalendarDay? today,
}) {
  final run = progress.run;
  final week = progress.currentWeek;
  final kind = programWeekKind(progress);
  final easy = kind == WeekKind.normal ? null : kind;
  final scheduled = {
    for (final entry in run.program.schedule)
      if (entry.dayId != null) entry.dayId!: entry.weekday,
    if (today != null && moves.isNotEmpty)
      for (final MapEntry(key: day, value: dayId) in programDaysOfWeek(
        progress,
        moves,
        today,
      ).entries)
        dayId: day.weekday,
  };
  final free = _freeWeekdays(progress, today, scheduled.values);
  return [
    for (final position in progress.trainingDays)
      if (position.weekNumber == week &&
          !progress.isCompleted(week, position.dayId) &&
          !free.contains(scheduled[position.dayId]))
        _candidate(
          progress.plan(week, position.dayId),
          exercises,
          plan: StrengthPlan(
            source: StrengthSource.program,
            programId: run.program.id,
            weekNumber: week,
            dayId: position.dayId,
            easyWeek: easy,
          ),
          weekday: scheduled[position.dayId],
          reason: scheduled.containsKey(position.dayId)
              ? PlanReason.programSchedule
              : PlanReason.programNext,
        ),
  ];
}

/// The weekdays among [scheduled] the program week of [today]'s calendar
/// week leaves free, once that week is behind the run: a day of the next
/// one is not trained on them.
Set<int> _freeWeekdays(
  RunProgress progress,
  CalendarDay? today,
  Iterable<int> scheduled,
) {
  if (today == null) return const {};
  final calendar = RunCalendar(progress, today);
  final week = calendar.weekOf(today);
  if (week == progress.currentWeek) return const {};
  return scheduled.toSet().difference(calendar.daysOf(week).keys.toSet());
}

/// The routines of the lifter's own [plan] (with this week's [moves])
/// still to come from [today] on, each on its day.
List<StrengthCandidate> routineCandidates({
  required WeekPlan plan,
  required List<DayMove> moves,
  required Map<String, Routine> routines,
  required Map<String, Exercise> exercises,
  required CalendarDay today,
}) => [
  for (final day in weekSchedule(plan, moves, today))
    if (!day.day.isBefore(today))
      if (routines[day.routineId] case final routine?)
        _candidate(
          routine,
          exercises,
          plan: StrengthPlan(
            source: StrengthSource.routine,
            routineId: routine.id,
          ),
          weekday: day.day.weekday,
          reason: PlanReason.routinePlan,
        ),
];

StrengthCandidate _candidate(
  Routine routine,
  Map<String, Exercise> exercises, {
  required StrengthPlan plan,
  required int? weekday,
  required PlanReason reason,
}) {
  final load = loadOfRoutine(routine, exercises);
  return StrengthCandidate(
    plan: StrengthPlan(
      source: plan.source,
      programId: plan.programId,
      weekNumber: plan.weekNumber,
      dayId: plan.dayId,
      routineId: plan.routineId,
      easyWeek: plan.easyWeek,
      focus: load.regions.isEmpty ? null : focusOfLoad(load),
      legHeavy: load.legHeavy,
    ),
    load: load,
    minutes: (estimateDaySeconds(routine) / 60).round(),
    reason: reason,
    title: routine.name,
    weekday: weekday,
  );
}
