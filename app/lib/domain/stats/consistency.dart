import '../model/workout.dart';
import 'periods.dart';
import 'weekly_stats.dart';

/// How regularly a lifter trains.
class Consistency {
  const Consistency({
    required this.thisWeek,
    required this.thisMonth,
    required this.total,
    required this.trainingDays,
    required this.weekStreak,
    required this.averagePerWeek,
  });

  /// Workouts started in the week and month [now] is in, and ever.
  final int thisWeek;
  final int thisMonth;
  final int total;

  /// Calendar days with a workout, ever.
  final int trainingDays;

  /// Weeks in a row with a workout, up to now. The running week counts
  /// once it has a workout and does not break the streak before that.
  final int weekStreak;

  /// Training days per week since the first workout.
  final double averagePerWeek;
}

Consistency consistencyOf(
  Iterable<Workout> workouts, {
  required DateTime now,
  int firstWeekday = DateTime.monday,
}) {
  final all = workouts.toList();
  final thisWeek = weekStartOf(now, firstWeekday: firstWeekday);
  final thisMonth = monthStartOf(now);
  final days = trainingDays(all);
  final weeks = {
    for (final day in days) weekStartOf(day, firstWeekday: firstWeekday),
  };
  return Consistency(
    thisWeek: all
        .where(
          (w) =>
              weekStartOf(w.startedAt, firstWeekday: firstWeekday) == thisWeek,
        )
        .length,
    thisMonth: all.where((w) => monthStartOf(w.startedAt) == thisMonth).length,
    total: all.length,
    trainingDays: days.length,
    weekStreak: _streak(weeks, thisWeek),
    averagePerWeek: _average(days, weeks, thisWeek),
  );
}

int _streak(Set<DateTime> weeks, DateTime thisWeek) {
  var week = weeks.contains(thisWeek) ? thisWeek : addWeeks(thisWeek, -1);
  var streak = 0;
  while (weeks.contains(week)) {
    streak++;
    week = addWeeks(week, -1);
  }
  return streak;
}

double _average(Set<DateTime> days, Set<DateTime> weeks, DateTime thisWeek) {
  if (weeks.isEmpty) return 0;
  final first = weeks.reduce((a, b) => a.isBefore(b) ? a : b);
  // Whole weeks from the first trained one to the running one, inclusive;
  // rounded, because a week with a clock change is an hour off seven days.
  final span = (thisWeek.difference(first).inHours / (7 * 24)).round() + 1;
  return days.length / (span < 1 ? 1 : span);
}
