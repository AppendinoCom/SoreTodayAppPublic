import 'activity.dart';
import 'periods.dart';

/// One calendar year of the activity map and what it says.
class ActivityYear {
  const ActivityYear({
    required this.year,
    required this.weekStarts,
    required this.workouts,
    required this.trainingDays,
    required this.longestRun,
    required this.averagePerWeek,
  });

  final int year;

  /// The columns of the map: every week with a day of the year, oldest
  /// first. The first and the last may begin or end in the next year.
  final List<DateTime> weekStarts;

  /// Workouts started in the year.
  final int workouts;

  /// Days of the year with a workout.
  final int trainingDays;

  /// The most weeks in a row with a workout on a day of this year.
  final int longestRun;

  /// Workouts per week over the part of the year the lifter has been
  /// training: from the first workout (or New Year) to today (or New
  /// Year's Eve). 0 for a year before the first workout or after today.
  final double averagePerWeek;
}

/// The year [year] of [log], weeks starting on [firstWeekday]
/// (`DateTime.monday`...`DateTime.sunday`), as it stands at [now].
ActivityYear activityYearOf(
  ActivityLog log, {
  required int year,
  required DateTime now,
  int firstWeekday = DateTime.monday,
}) {
  final first = weekStartOf(DateTime(year), firstWeekday: firstWeekday);
  final last = weekStartOf(DateTime(year, 12, 31), firstWeekday: firstWeekday);
  final weekStarts = [
    for (var week = first; !week.isAfter(last); week = addWeeks(week, 1)) week,
  ];
  final ofYear = [
    for (final day in log.days.values)
      if (day.day.year == year) day,
  ];
  final workouts = ofYear.fold(0, (n, day) => n + day.workoutIds.length);
  final trained = {
    for (final day in ofYear) weekStartOf(day.day, firstWeekday: firstWeekday),
  };
  return ActivityYear(
    year: year,
    weekStarts: weekStarts,
    workouts: workouts,
    trainingDays: ofYear.length,
    longestRun: _longestRun(weekStarts, trained),
    averagePerWeek: _average(workouts, year, log.firstDay, dayOf(now)),
  );
}

/// Weeks in a row with a workout up to the one [now] is in. The running
/// week counts once it has a workout and does not break the run before.
int currentWeekRun(
  ActivityLog log, {
  required DateTime now,
  int firstWeekday = DateTime.monday,
}) {
  final trained = {
    for (final day in log.days.keys)
      weekStartOf(day, firstWeekday: firstWeekday),
  };
  final thisWeek = weekStartOf(now, firstWeekday: firstWeekday);
  var week = trained.contains(thisWeek) ? thisWeek : addWeeks(thisWeek, -1);
  var run = 0;
  while (trained.contains(week)) {
    run++;
    week = addWeeks(week, -1);
  }
  return run;
}

/// The years the map can show, newest first: from the first workout's to
/// the one [now] is in; just that one before any workout.
List<int> activityYears(ActivityLog log, DateTime now) {
  final from = log.firstDay?.year ?? now.year;
  return [for (var year = now.year; year >= from; year--) year];
}

int _longestRun(List<DateTime> weekStarts, Set<DateTime> trained) {
  var longest = 0, run = 0;
  for (final week in weekStarts) {
    run = trained.contains(week) ? run + 1 : 0;
    if (run > longest) longest = run;
  }
  return longest;
}

double _average(int workouts, int year, DateTime? firstDay, DateTime today) {
  if (firstDay == null) return 0;
  final newYear = DateTime(year);
  final from = firstDay.isAfter(newYear) ? firstDay : newYear;
  final yearsEve = DateTime(year, 12, 31);
  final to = today.isBefore(yearsEve) ? today : yearsEve;
  if (to.isBefore(from)) return 0;
  final days = daysBetween(from, to) + 1;
  return workouts / (days < 7 ? 1 : days / 7);
}
