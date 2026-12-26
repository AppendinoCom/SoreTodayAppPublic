import '../model/workout.dart';
import '../week_plan/calendar_day.dart';
import 'run_progress.dart';

/// A run on the calendar: which weekdays its schedule trains, today and in
/// the days to come.
///
/// The weeks of a program may have a different number of days: a day whose
/// exercises are all in other weeks leaves its weekday free. So a weekday
/// is asked together with the program week its calendar week belongs to.
class RunCalendar {
  RunCalendar(this.progress, this.today, {this.trainedToday = false});

  final RunProgress progress;
  final CalendarDay today;

  /// Whether a workout was started today: the day up next is then for
  /// another day, unless it is that workout.
  final bool trainedToday;

  final _daysOf = <int, Map<int, String>>{};

  /// Whether the program puts its days on weekdays at all. Without a
  /// schedule they come in sequence, on any day.
  late final bool hasSchedule = progress.run.program.schedule.any(
    (entry) => entry.dayId != null,
  );

  /// The program's day on each weekday of program week [week]; weekdays
  /// without one, or whose day has no exercises in that week, are left
  /// out. A week with none of its days on the schedule keeps the weekdays
  /// of all the others.
  Map<int, String> daysOf(int week) => _daysOf[week] ??= _readDaysOf(week);

  Map<int, String> _readDaysOf(int week) {
    final trained = {
      for (final day in progress.trainingDays)
        if (day.weekNumber == week) day.dayId,
    };
    final all = <int, String>{}, ofWeek = <int, String>{};
    for (final entry in progress.run.program.schedule) {
      final dayId = entry.dayId;
      if (dayId == null) continue;
      all[entry.weekday] = dayId;
      if (trained.contains(dayId)) ofWeek[entry.weekday] = dayId;
    }
    return ofWeek.isEmpty ? all : ofWeek;
  }

  /// The program week the calendar week of [day] belongs to: the last one
  /// begun in it, finished or not; else the one the run is in.
  int weekOf(CalendarDay day) {
    final begun = <int, CalendarDay>{};
    for (final workout in progress.workouts) {
      begun.putIfAbsent(
        workout.position!.weekNumber,
        () => CalendarDay.of(workout.startedAt),
      );
    }
    var week = progress.currentWeek;
    for (final MapEntry(key: number, value: first) in begun.entries) {
      if (first.isSameWeek(day)) week = number;
    }
    return week;
  }

  /// Whether the schedule trains [today].
  late final bool trainsToday = daysOf(weekOf(today))
      .containsKey(today.weekday);

  /// The day up next, when it is today's: the schedule trains today (or
  /// there is none) and nothing was trained yet, or its workout is open.
  late final ProgramPosition? todays = _readTodays();

  ProgramPosition? _readTodays() {
    final next = progress.next;
    if (next == null) return null;
    final started = progress.workoutAt(next.weekNumber, next.dayId);
    if (started != null && started.completedAt == null) return next;
    return !trainedToday && (!hasSchedule || trainsToday) ? next : null;
  }

  /// The days still to train after today's, in the program's order.
  late final List<ProgramPosition> later = _readLater();

  List<ProgramPosition> _readLater() {
    final next = progress.next;
    if (next == null) return const [];
    final days = progress.trainingDays;
    final from = days.indexWhere(
      (day) => day.weekNumber == next.weekNumber && day.dayId == next.dayId,
    );
    return [
      if (todays == null) next,
      // Days finished or skipped since are no longer to come.
      if (from >= 0) ...days.skip(from + 1).where(progress.isOpen),
    ];
  }

  /// The days the schedule trains within [days] days after today, each
  /// with the program's day that falls on it: the next one in order.
  /// `null` once the program has none left. Empty without a schedule.
  Iterable<(CalendarDay, ProgramPosition?)> after({int days = 14}) sync* {
    if (!hasSchedule) return;
    final pending = later.iterator;
    var next = pending.moveNext() ? pending.current : null;
    var week = todays?.weekNumber ?? weekOf(today);
    for (var offset = 1; offset <= days; offset++) {
      final day = today.addDays(offset);
      // A new calendar week goes on with what is left to train.
      if (day.weekday == DateTime.monday) week = next?.weekNumber ?? week;
      if (!daysOf(week).containsKey(day.weekday)) continue;
      yield (day, next);
      if (next == null) continue;
      week = next.weekNumber;
      next = pending.moveNext() ? pending.current : null;
    }
  }

  /// Today, if it is still to train, and the days the schedule trains in
  /// the six after it: what a reminder is for. Empty without a schedule.
  Set<CalendarDay> plannedDays() => {
    if (hasSchedule && trainsToday && !trainedToday) today,
    for (final (day, _) in after(days: 6)) day,
  };
}
