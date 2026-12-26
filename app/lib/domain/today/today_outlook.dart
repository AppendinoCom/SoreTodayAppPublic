import '../model/workout.dart';
import '../week_plan/calendar_day.dart';
import '../week_planner/planned_session.dart';

/// Where today stands, first thing on the home screen.
enum TodayStatus {
  /// A workout of today is open.
  inProgress,

  /// Something of today is done and something planned is still to do.
  partlyDone,

  /// Today's training is done.
  done,

  /// Something is planned for today and nothing is done yet.
  planned,

  /// Today is a planned rest day.
  rest,

  /// Nothing is planned for today and nothing was done.
  nothingPlanned,
}

/// Lifting, cardio or rest: what a session is, in a word.
typedef SessionKind = PlannedKind;

/// A workout of today as it was done or is being done.
class TodaySession {
  const TodaySession({
    required this.workoutId,
    required this.title,
    required this.kind,
    this.minutes,
    this.inProgress = false,
    this.importedFrom,
  });

  final String workoutId;
  final String title;
  final SessionKind kind;

  /// How long it took; `null` while it runs.
  final int? minutes;
  final bool inProgress;

  /// The health store another app recorded it in (`Workout.importedFrom`);
  /// `null` for a workout of this app.
  final String? importedFrom;

  bool get isImported => importedFrom != null;
}

/// Where a program day sits in its program: "Week 3 · Day 2 · Upper".
class ProgramSpot {
  const ProgramSpot({
    required this.dayName,
    this.week,
    this.dayNumber,
    this.isCycle = false,
  });

  /// The week, `null` for a plain set of routines without weeks.
  final int? week;

  /// Whether that week is a cycle of its own, such as ten days, and no
  /// week to the lifter (see [cycleDaysOf]).
  final bool isCycle;

  /// The day's place among the week's training days, from 1.
  final int? dayNumber;
  final String dayName;
}

/// A session the lifter planned or the program lines up.
class Upcoming {
  const Upcoming({
    required this.kind,
    this.title,
    this.day,
    this.order = 0,
    this.minutes,
    this.spot,
    this.planned,
    this.position,
    this.routineId,
    this.cardioAfter,
  });

  /// The day it is planned for; `null` for a program done in sequence,
  /// without a calendar.
  final CalendarDay? day;
  final int order;
  final SessionKind kind;

  /// Its name where the source has one (a routine); a planned item or a
  /// program day is named from [planned] or [spot].
  final String? title;
  final int? minutes;
  final ProgramSpot? spot;

  /// Where it comes from, for starting it: an item of the planned week, a
  /// program day or a routine.
  final PlannedSession? planned;
  final ProgramPosition? position;
  final String? routineId;

  /// Minutes of the block after lifting that goes with this lifting
  /// (`blockMinutesOf`); `null` without one.
  final int? cardioAfter;

  bool get isRest => kind == PlannedKind.rest;
}

/// The next thing to train after today, said with when.
class NextUp {
  const NextUp({
    required this.session,
    required this.today,
    required this.canStartEarly,
    this.restDay,
  });

  final Upcoming session;
  final CalendarDay today;

  /// A rest day before [session]; `null` when it comes right after today
  /// or has no date.
  final CalendarDay? restDay;

  /// Whether starting it now is offered, as a secondary action: only once
  /// nothing of today is left.
  final bool canStartEarly;

  /// Days from today; `null` without a date.
  int? get daysAway => switch (session.day) {
    final day? => today.daysUntil(day),
    null => null,
  };

  /// A program day without a calendar: "Next in your program".
  bool get isInSequence => session.day == null;
}

/// Today's status and what comes next.
class TodayOutlook {
  const TodayOutlook({
    required this.status,
    this.done = const [],
    this.inProgress = const [],
    this.remaining = const [],
    this.missedYesterday = const [],
    this.next,
  });

  final TodayStatus status;

  /// Workouts of today, finished.
  final List<TodaySession> done;

  /// Workouts of today, still open.
  final List<TodaySession> inProgress;

  /// What is planned for today and not done yet.
  final List<Upcoming> remaining;

  /// What was planned for yesterday and not done.
  final List<Upcoming> missedYesterday;
  final NextUp? next;

  /// Nothing of today is left to do.
  bool get todayClear =>
      status == TodayStatus.done ||
      status == TodayStatus.rest ||
      status == TodayStatus.nothingPlanned;
}

/// What today is and what comes next.
///
/// [sessions] are today's workouts; [plannedToday] what is planned for
/// today (a rest item makes it a rest day); [upcoming] what is planned
/// after today, dated or, for a program without a calendar, in sequence;
/// [missedYesterday] what yesterday left undone.
///
/// A planned session counts as done by a workout of the same kind; the
/// next session is the earliest dated one after today that is no rest,
/// else the first in sequence. A gap of a day or more before it is a rest
/// day and is said so.
TodayOutlook todayOutlook({
  required CalendarDay today,
  List<TodaySession> sessions = const [],
  List<Upcoming> plannedToday = const [],
  List<Upcoming> upcoming = const [],
  List<Upcoming> missedYesterday = const [],
}) {
  final open = [
    for (final s in sessions)
      if (s.inProgress) s,
  ];
  final done = [
    for (final s in sessions)
      if (!s.inProgress) s,
  ];
  final remaining = _remaining(plannedToday, sessions);
  final restToday =
      plannedToday.isNotEmpty && plannedToday.every((s) => s.isRest);
  final status = open.isNotEmpty
      ? TodayStatus.inProgress
      : done.isNotEmpty && remaining.isNotEmpty
      ? TodayStatus.partlyDone
      : done.isNotEmpty
      ? TodayStatus.done
      : remaining.isNotEmpty
      ? TodayStatus.planned
      : restToday
      ? TodayStatus.rest
      : TodayStatus.nothingPlanned;
  final clear =
      status == TodayStatus.done ||
      status == TodayStatus.rest ||
      status == TodayStatus.nothingPlanned;
  return TodayOutlook(
    status: status,
    done: done,
    inProgress: open,
    remaining: remaining,
    missedYesterday: done.isEmpty && open.isEmpty ? missedYesterday : const [],
    next: _next(today, upcoming, canStartEarly: clear),
  );
}

/// Today's planned training sessions not matched by a workout of the
/// same kind, in their order.
List<Upcoming> _remaining(List<Upcoming> planned, List<TodaySession> done) {
  final left = <PlannedKind, int>{};
  for (final s in done) {
    left[s.kind] = (left[s.kind] ?? 0) + 1;
  }
  final result = <Upcoming>[];
  for (final s in planned) {
    if (s.isRest) continue;
    final count = left[s.kind] ?? 0;
    if (count > 0) {
      left[s.kind] = count - 1;
    } else {
      result.add(s);
    }
  }
  return result;
}

NextUp? _next(
  CalendarDay today,
  List<Upcoming> upcoming, {
  required bool canStartEarly,
}) {
  final dated = [
    for (final s in upcoming)
      if (!s.isRest && s.day != null && s.day!.isAfter(today)) s,
  ]..sort(_byDay);
  final session =
      dated.firstOrNull ??
      upcoming.where((s) => !s.isRest && s.day == null).firstOrNull;
  if (session == null) return null;
  final day = session.day;
  final tomorrow = today.addDays(1);
  return NextUp(
    session: session,
    today: today,
    restDay: day != null && day.isAfter(tomorrow) ? tomorrow : null,
    canStartEarly: canStartEarly,
  );
}

int _byDay(Upcoming a, Upcoming b) {
  final byDay = a.day!.compareTo(b.day!);
  return byDay != 0 ? byDay : a.order.compareTo(b.order);
}
