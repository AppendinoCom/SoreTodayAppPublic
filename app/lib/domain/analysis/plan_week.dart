import '../model/program.dart';
import '../model/routine.dart';
import '../plan/week_schedule.dart';
import '../program_resolver.dart';
import '../week_plan/week_plan.dart';

/// One training day of a week as the analysis sees it.
class PlanDay {
  const PlanDay({
    required this.id,
    required this.routine,
    required this.position,
  });

  /// The program day's id, or the weekday (`1` to `7`) of a week plan.
  final String id;

  /// What is trained on it, as it reads in this week.
  final Routine routine;

  /// Its calendar day within the week, from 0: two days whose positions
  /// differ by one are back to back.
  final int position;

  String get name => routine.name;
}

/// The input of the analysis: the training days of one week, or one
/// session on its own.
class PlanWeek {
  const PlanWeek({
    required this.days,
    this.spanDays = 7,
    this.weekNumber,
    this.kind = WeekKind.normal,
    this.isTest = false,
    this.isSession = false,
  });

  /// The training days, in calendar order; rest days are left out.
  final List<PlanDay> days;

  /// The calendar days the week covers: seven, or a cycle of another
  /// length (a ten-day split, a schedule over two weeks).
  final int spanDays;

  /// The program week (1-based) it is; `null` outside a program.
  final int? weekNumber;
  final WeekKind kind;

  /// It is there to test the maxima: a few heavy singles, and too little
  /// of everything else to be graded as a week of training.
  final bool isTest;

  /// Less is the point of it, so too little is no mistake.
  bool get isLighter => kind.isEasy || isTest;

  /// A single routine or day: nothing that needs a week is graded.
  final bool isSession;

  /// What one of its days counts per seven days.
  double get perWeek => 7 / spanDays;

  bool get isEmpty => days.every((day) => day.routine.isRest);
}

/// Week [weekNumber] (1-based) of [program]: each day resolved for that
/// week, on the calendar day its schedule gives it. Without a schedule
/// the days fill a week evenly; a cycle of seven or more days keeps its
/// own length.
PlanWeek weekOfProgram(Program program, int weekNumber) {
  final week = weekNumber >= 1 && weekNumber <= program.weeks.length
      ? program.weeks[weekNumber - 1]
      : null;
  final schedule = scheduleOfWeek(program, weekNumber);
  final known = {for (final day in program.days) day.id};
  final placed = <(String, int)>[];
  int span;
  if (schedule.any((entry) => entry.dayId != null)) {
    span = schedule.length;
    for (final (index, entry) in schedule.indexed) {
      final dayId = entry.dayId;
      if (dayId != null && known.contains(dayId)) placed.add((dayId, index));
    }
  } else {
    final count = program.days.length;
    span = count < 7 ? 7 : count;
    for (final (index, day) in program.days.indexed) {
      placed.add((day.id, count < 7 ? index * 7 ~/ count : index));
    }
  }
  return PlanWeek(
    weekNumber: program.weeks.isEmpty ? null : weekNumber,
    kind: week?.kind ?? WeekKind.normal,
    isTest: isTestWeekLabel(week?.label),
    spanDays: span,
    days: [
      for (final (dayId, position) in placed)
        if (resolveProgramDay(program, weekNumber, dayId) case final routine
            when !routine.isRest)
          PlanDay(id: dayId, routine: routine, position: position),
    ],
  );
}

/// The lifter's standing week: each weekday with a routine is a day.
PlanWeek weekOfPlan(WeekPlan plan, Map<String, Routine> routines) => PlanWeek(
  days: [
    for (var weekday = 1; weekday <= 7; weekday++)
      if (routines[plan.routineOn(weekday)] case final routine?
          when !routine.isRest)
        PlanDay(id: '$weekday', routine: routine, position: weekday - 1),
  ],
);

/// One routine or one day on its own.
PlanWeek sessionOf(Routine routine) => PlanWeek(
  isSession: true,
  days: [PlanDay(id: routine.id, routine: routine, position: 0)],
);
