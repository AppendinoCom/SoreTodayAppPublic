import '../model/workout.dart';
import 'periods.dart';
import 'training_sets.dart';

/// A value of one calendar week.
class WeekValue {
  const WeekValue(this.weekStart, this.value);

  final DateTime weekStart;
  final double value;
}

/// The last [weeks] weeks up to the one [now] is in, oldest first, each
/// with the sum of [measure] over the workouts started in it.
List<WeekValue> weeklyTotals(
  Iterable<Workout> workouts, {
  required DateTime now,
  required double Function(Workout workout) measure,
  int weeks = 12,
  int firstWeekday = DateTime.monday,
}) {
  final thisWeek = weekStartOf(now, firstWeekday: firstWeekday);
  final totals = <DateTime, double>{
    for (var back = weeks - 1; back >= 0; back--) addWeeks(thisWeek, -back): 0,
  };
  for (final workout in workouts) {
    final week = weekStartOf(workout.startedAt, firstWeekday: firstWeekday);
    if (totals.containsKey(week)) {
      totals[week] = totals[week]! + measure(workout);
    }
  }
  return [
    for (final entry in totals.entries) WeekValue(entry.key, entry.value),
  ];
}

/// Volume (weight × reps of the work sets) per week.
List<WeekValue> weeklyVolume(
  Iterable<Workout> workouts, {
  required DateTime now,
  int weeks = 12,
  int firstWeekday = DateTime.monday,
}) => weeklyTotals(
  workouts,
  now: now,
  weeks: weeks,
  firstWeekday: firstWeekday,
  measure: (workout) => WorkoutTotals.of(workout).volume,
);

/// Days trained per week; two workouts on one day count once.
List<WeekValue> weeklyTrainingDays(
  Iterable<Workout> workouts, {
  required DateTime now,
  int weeks = 12,
  int firstWeekday = DateTime.monday,
}) {
  final days = trainingDays(workouts);
  final thisWeek = weekStartOf(now, firstWeekday: firstWeekday);
  return [
    for (var back = weeks - 1; back >= 0; back--)
      () {
        final start = addWeeks(thisWeek, -back);
        final end = addWeeks(start, 1);
        final count = days
            .where((day) => !day.isBefore(start) && day.isBefore(end))
            .length;
        return WeekValue(start, count.toDouble());
      }(),
  ];
}

/// The calendar days with at least one workout.
Set<DateTime> trainingDays(Iterable<Workout> workouts) => {
  for (final workout in workouts) dayOf(workout.startedAt),
};
