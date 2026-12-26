import '../model/workout.dart';
import '../plan/day_range.dart';
import '../run/run_calendar.dart';
import '../run/run_progress.dart';
import '../week_plan/calendar_day.dart';
import '../week_plan/week_plan.dart';
import '../week_planner/planned_session.dart';
import '../week_planner/program_week.dart';
import 'today_outlook.dart';

/// What a source of plans says about today, yesterday and the days after.
class PlanView {
  const PlanView({
    this.today = const [],
    this.upcoming = const [],
    this.missedYesterday = const [],
  });

  final List<Upcoming> today;
  final List<Upcoming> upcoming;
  final List<Upcoming> missedYesterday;

  bool get isEmpty => today.isEmpty && upcoming.isEmpty;
}

/// [base] (the program or the routine week) with the lifter's own
/// activities of the week ([own]) added: a rowing session they put on
/// today is planned for today even when no week plan was accepted.
PlanView withOwnItems(PlanView base, PlanView own) {
  if (own.isEmpty && own.missedYesterday.isEmpty) return base;
  return PlanView(
    today: [...base.today, ...own.today],
    upcoming: [...base.upcoming, ...own.upcoming],
    missedYesterday: [...base.missedYesterday, ...own.missedYesterday],
  );
}

/// The planned week: its items of today and after still to do (not ticked
/// off or skipped), and those of yesterday that [isMissed] says were not
/// done.
PlanView plannedWeekView(
  List<PlannedSession> week,
  CalendarDay today, {
  required bool Function(PlannedSession) isMissed,
  ProgramSpot? Function(PlannedSession)? spotOf,
}) {
  // A block after lifting goes with the lifting of its day.
  final byDay = <CalendarDay, List<PlannedSession>>{};
  for (final s in week) {
    (byDay[s.day] ??= []).add(s);
  }
  Upcoming item(PlannedSession s) => Upcoming(
    day: s.day,
    order: s.order,
    kind: s.kind,
    minutes: s.minutes,
    planned: s,
    spot: spotOf?.call(s),
    cardioAfter: s.kind == PlannedKind.strength
        ? blockMinutesOf(byDay[s.day]!)
        : null,
  );
  final shown = [
    for (final day in byDay.values)
      for (final s in withoutBlocks(day))
        if (!s.isSettled) s,
  ];
  final yesterday = today.addDays(-1);
  return PlanView(
    today: [
      for (final s in shown)
        if (s.day == today) item(s),
    ],
    upcoming: [
      for (final s in shown)
        if (s.day.isAfter(today)) item(s),
    ],
    missedYesterday: [
      for (final s in week)
        if (s.day == yesterday && !s.isRest && isMissed(s)) item(s),
    ],
  );
}

/// The program's next days. With a schedule they fall on its weekdays
/// ([RunCalendar]); without one they come in sequence, undated. [trainedToday] and
/// [trainedYesterday] say whether a workout was started on those days.
/// This week's [moves] put a program day on another day of the week
/// ([movedProgramView]).
PlanView programView(
  RunProgress progress,
  CalendarDay today, {
  required bool trainedToday,
  required bool trainedYesterday,
  List<DayMove> moves = const [],
}) {
  if (progress.next == null) return const PlanView();
  if (moves.isNotEmpty) {
    final moved = programDaysOfWeek(progress, moves, today);
    if (moved.isNotEmpty) {
      return movedProgramView(
        progress,
        today,
        moved,
        trainedToday: trainedToday,
        trainedYesterday: trainedYesterday,
      );
    }
  }
  final calendar = RunCalendar(progress, today, trainedToday: trainedToday);
  final todays = calendar.todays;
  // A weekday the schedule leaves free is the program's rest day.
  final restToday =
      !trainedToday && calendar.hasSchedule && !calendar.trainsToday;
  return PlanView(
    today: todays != null
        ? [_programDay(progress, todays)]
        : [if (restToday) _restOn(today)],
    upcoming: calendar.hasSchedule
        ? [
            for (final (day, position) in calendar.after().take(2))
              if (position != null) _programDay(progress, position, day: day),
          ]
        : [
            for (final each in calendar.later.take(1))
              _programDay(progress, each),
          ],
    missedYesterday: [
      if (!trainedYesterday) ?_missedOn(calendar, today.addDays(-1)),
    ],
  );
}

/// The program's day of [day], when it is still to train.
Upcoming? _missedOn(RunCalendar calendar, CalendarDay day) {
  final progress = calendar.progress;
  final week = calendar.weekOf(day);
  final dayId = calendar.daysOf(week)[day.weekday];
  if (dayId == null) return null;
  final position = progress.run.position(week, dayId);
  return progress.isOpen(position)
      ? _programDay(progress, position, day: day)
      : null;
}

/// The program's days of this week as [moved] has them after this
/// week's moves: today's day when it is not done yet, the coming ones of
/// the week, and yesterday's when it was missed.
PlanView movedProgramView(
  RunProgress progress,
  CalendarDay today,
  Map<CalendarDay, String> moved, {
  required bool trainedToday,
  required bool trainedYesterday,
}) {
  final week = RunCalendar(progress, today).weekOf(today);
  Upcoming? on(CalendarDay day) {
    final dayId = moved[day];
    if (dayId == null || !progress.isOpen(progress.run.position(week, dayId))) {
      return null;
    }
    return _programDay(
      progress,
      progress.run.position(week, dayId),
      day: day == today ? null : day,
    );
  }

  final yesterday = today.addDays(-1);
  final todays = on(today);
  return PlanView(
    today: [if (!trainedToday) todays ?? _restOn(today)],
    upcoming: [
      for (final day in today.week)
        if (day.isAfter(today)) ?on(day),
    ],
    missedYesterday: [
      if (!trainedYesterday && yesterday.isSameWeek(today)) ?on(yesterday),
    ],
  );
}

/// A rest day of the program or the routine week on [day].
Upcoming _restOn(CalendarDay day) => Upcoming(day: day, kind: PlannedKind.rest);

Upcoming _programDay(
  RunProgress progress,
  ProgramPosition position, {
  CalendarDay? day,
}) => Upcoming(
  day: day,
  kind: PlannedKind.strength,
  position: position,
  spot: programSpotOf(progress, position),
);

/// "Week 3 · Day 2 · Upper" for [position].
/// The day of the run that the planned session [s] trains; `null` when
/// it trains none, or a day of another program than the run's.
ProgramSpot? plannedSpotOf(PlannedSession s, RunProgress? progress) {
  final strength = s.strength;
  final week = strength?.weekNumber, day = strength?.dayId;
  if (progress == null || week == null || day == null) return null;
  final planned = strength?.programId;
  if (planned != null && planned != progress.run.program.id) return null;
  return programSpotOf(progress, progress.run.position(week, day));
}

ProgramSpot programSpotOf(RunProgress progress, ProgramPosition position) {
  final ofWeek = [
    for (final d in progress.trainingDays)
      if (d.weekNumber == position.weekNumber) d.dayId,
  ];
  final index = ofWeek.indexOf(position.dayId);
  return ProgramSpot(
    week: progress.run.program.weeks.isEmpty ? null : position.weekNumber,
    isCycle: cycleDaysOf(progress.run.program) != null,
    dayNumber: index < 0 ? null : index + 1,
    dayName: progress.plan(position.weekNumber, position.dayId).name,
  );
}

/// The routine week: [thisWeek] (Monday to Sunday, after this week's
/// moves) and [standing], the plan for the weeks after, by weekday.
PlanView routineWeekView({
  required CalendarDay today,
  required List<String?> thisWeek,
  required Map<int, String> standing,
  required Map<String, String> names,
  required bool trainedYesterday,
}) {
  Upcoming? on(CalendarDay day) {
    final sameWeek = day.weekStart == today.weekStart;
    final id = sameWeek ? thisWeek[day.weekday - 1] : standing[day.weekday];
    if (id == null || !names.containsKey(id)) return null;
    return Upcoming(
      day: day,
      kind: PlannedKind.strength,
      title: names[id],
      routineId: id,
    );
  }

  final yesterday = today.addDays(-1);
  final missed = yesterday.weekStart == today.weekStart && !trainedYesterday
      ? on(yesterday)
      : null;
  // A weekday the routine week leaves free is a rest day.
  return PlanView(
    today: [on(today) ?? _restOn(today)],
    upcoming: [
      for (var offset = 1; offset <= 14; offset++) ?on(today.addDays(offset)),
    ],
    missedYesterday: [?missed],
  );
}
