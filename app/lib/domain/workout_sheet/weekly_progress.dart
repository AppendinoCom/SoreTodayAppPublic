import '../model/planned_set.dart';
import '../model/week_kind.dart';
import '../model/workout.dart';
import '../run/week_kinds.dart';
import '../workout_sheet.dart';

/// The last working set of an exercise against the same day a week
/// earlier, as the old app's weekly progress pill showed it.
class WeeklyProgress {
  const WeeklyProgress({
    required this.previousWeek,
    required this.previousWeight,
    required this.currentWeight,
    this.weekKind = WeekKind.normal,
  });

  /// The week compared with: the last normal week before this one.
  final int previousWeek;

  /// Kilograms.
  final num previousWeight;
  final num currentWeight;

  /// The change in percent, to one decimal.
  double get percent =>
      ((currentWeight - previousWeight) / previousWeight * 1000).round() / 10;

  bool get isImprovement => currentWeight >= previousWeight;

  /// The kind of the current week. An intro or a deload week is marked as
  /// such and never read as a step back.
  final WeekKind weekKind;
}

/// The weekly progress of [sheet] in a workout at [position], from the
/// [earlier] workouts; `null` when there is nothing to compare:
///
/// - only in a program from its second week on, against the same day of
///   the last normal week before it in the same cycle: an intro or a
///   deload week in between is passed over ([weekKinds]);
/// - in an intro or a deload week itself, marked with its kind;
/// - only once the last planned working set is logged with a weight;
/// - against the last working set with a weight logged that day.
WeeklyProgress? weeklyProgressOf(
  ExerciseSheet sheet, {
  required ProgramPosition? position,
  required Iterable<Workout> earlier,
  WeekKinds weekKinds = const WeekKinds(),
}) {
  if (position == null || position.weekNumber < 2) return null;
  final working = sheet.lines
      .where((line) => line.type == SetType.working && line.planned != null)
      .where((line) => !line.isExtra)
      .toList();
  if (working.isEmpty) return null;
  final current = working.last.logged?.weight;
  if (current == null || current <= 0) return null;
  final compared = _lastNormalWeekBefore(position, weekKinds);
  if (compared == null) return null;
  Workout? weekBefore;
  for (final workout in earlier) {
    final at = workout.position;
    if (at == null ||
        at.programId != position.programId ||
        at.cycle != position.cycle ||
        at.dayId != position.dayId ||
        at.weekNumber != compared) {
      continue;
    }
    if (weekBefore == null || workout.startedAt.isAfter(weekBefore.startedAt)) {
      weekBefore = workout;
    }
  }
  LoggedSet? last;
  for (final exercise in weekBefore?.exercises ?? const <WorkoutExercise>[]) {
    if (exercise.exerciseId != sheet.exerciseId) continue;
    for (final set in exercise.sets) {
      if (set.type != SetType.working || (set.weight ?? 0) <= 0) continue;
      if (last == null || set.index > last.index) last = set;
    }
  }
  if (last == null) return null;
  return WeeklyProgress(
    previousWeek: compared,
    previousWeight: last.weight!,
    currentWeight: current,
    weekKind: weekKinds.of(position),
  );
}

int? _lastNormalWeekBefore(ProgramPosition position, WeekKinds weekKinds) {
  for (var week = position.weekNumber - 1; week >= 1; week--) {
    final at = ProgramPosition(
      programId: position.programId,
      cycle: position.cycle,
      weekNumber: week,
      dayId: position.dayId,
    );
    if (!weekKinds.of(at).isEasy) return week;
  }
  return null;
}
