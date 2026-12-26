import '../model/workout.dart';
import 'periods.dart';
import 'training_sets.dart';

/// Whether a workout is training the activity map shows: one that was
/// finished, or one with at least one set logged. A workout begun and left
/// without a set is not.
bool countsAsActivity(Workout workout) =>
    workout.completedAt != null ||
    workout.exercises.any((exercise) => exercise.sets.isNotEmpty);

/// What one calendar day of training amounts to.
class DayActivity {
  const DayActivity({
    required this.day,
    required this.workoutIds,
    required this.sets,
  });

  /// Midnight of the day, local time.
  final DateTime day;

  /// The workouts started on it, in the order of the log.
  final List<String> workoutIds;

  /// Work sets over all of them; warm-ups are not counted.
  final int sets;
}

/// Shades of the activity map: none, then four steps of more sets.
const activityLevels = 5;

/// Every training day of the log, with the thresholds that shade it.
///
/// A day is shaded by its work sets against the lifter's own training
/// days: under the first quartile of them is the lightest step, at or over
/// the third quartile the darkest. The quartiles come from the whole log,
/// so a shade means the same in every year.
class ActivityLog {
  ActivityLog._(this.days, this._thresholds);

  factory ActivityLog.of(Iterable<Workout> workouts) {
    final ids = <DateTime, List<String>>{};
    final sets = <DateTime, int>{};
    for (final workout in workouts) {
      if (!countsAsActivity(workout)) continue;
      final day = dayOf(workout.startedAt);
      (ids[day] ??= []).add(workout.id);
      sets[day] =
          (sets[day] ?? 0) +
          workout.exercises.fold(0, (n, e) => n + workSetCount(e.sets));
    }
    final days = {
      for (final MapEntry(key: day, value: workoutIds) in ids.entries)
        day: DayActivity(day: day, workoutIds: workoutIds, sets: sets[day]!),
    };
    return ActivityLog._(days, _quartiles(sets.values.toList()..sort()));
  }

  /// The training days by their midnight.
  final Map<DateTime, DayActivity> days;
  final List<int> _thresholds;

  DayActivity? of(DateTime day) => days[dayOf(day)];

  /// The first training day, or `null` before any.
  DateTime? get firstDay =>
      days.isEmpty ? null : days.keys.reduce((a, b) => a.isBefore(b) ? a : b);

  /// The shade of [day], from 0 (no training) to `activityLevels - 1`.
  /// When every training day had as many sets, they all get the middle
  /// shade of training.
  int levelOf(DateTime day) {
    final activity = of(day);
    if (activity == null) return 0;
    final [first, _, third] = _thresholds;
    if (first == third) return 3;
    return 1 + _thresholds.where((t) => activity.sets >= t).length;
  }
}

/// The first, second and third quartile of [sorted], nearest rank.
List<int> _quartiles(List<int> sorted) {
  if (sorted.isEmpty) return const [0, 0, 0];
  int at(double share) =>
      sorted[(share * sorted.length).floor().clamp(0, sorted.length - 1)];
  return [at(0.25), at(0.5), at(0.75)];
}
