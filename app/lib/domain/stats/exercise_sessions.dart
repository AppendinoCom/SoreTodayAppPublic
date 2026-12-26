import 'package:collection/collection.dart';

import '../model/week_kind.dart';
import '../model/workout.dart';
import '../run/week_kinds.dart';
import 'one_rep_max.dart';
import 'training_sets.dart';

/// The sets of one exercise in one workout.
class ExerciseSession {
  ExerciseSession({
    required this.workoutId,
    required this.at,
    required this.sets,
    this.position,
    this.weekKind = WeekKind.normal,
    this.name,
  });

  final String workoutId;

  /// Start of the workout.
  final DateTime at;
  final ProgramPosition? position;
  final List<LoggedSet> sets;

  /// The name the workout carries (mostly its routine's), for one outside
  /// a program; a program's day is named by [position].
  final String? name;

  /// The kind of program week it was done in: an intro or a deload week
  /// is marked on charts and never read as a step back.
  final WeekKind weekKind;

  late final List<LoggedSet> workSets = sets.where(isWorkSet).toList();

  /// Heaviest work set; of equally heavy ones the one with most reps.
  late final LoggedSet? topSet = workSets
      .where((set) => (set.weight ?? 0) > 0)
      .fold<LoggedSet?>(null, (best, set) {
        if (best == null) return set;
        final byWeight = set.weight!.compareTo(best.weight!);
        if (byWeight != 0) return byWeight > 0 ? set : best;
        return (set.reps ?? 0) > (best.reps ?? 0) ? set : best;
      });

  /// Best estimated one-rep max among the work sets.
  late final double? oneRepMax = workSets
      .map((set) => estimateOneRepMax(set.weight, set.reps))
      .nonNulls
      .maxOrNull;

  late final double volume = volumeOf(sets);

  late final int? mostReps = workSets.map((set) => set.reps).nonNulls.maxOrNull;
}

/// Every session of [exerciseId] in [workouts], oldest first. An exercise
/// done twice in a workout (two slots) makes one session. [weekKinds]
/// tells the sessions of intro and deload weeks.
List<ExerciseSession> sessionsOf(
  String exerciseId,
  Iterable<Workout> workouts, {
  WeekKinds weekKinds = const WeekKinds(),
}) {
  final sessions = <ExerciseSession>[];
  for (final workout in workouts) {
    final sets = [
      for (final exercise in workout.exercises)
        if (exercise.exerciseId == exerciseId) ...exercise.sets,
    ];
    if (sets.isEmpty) continue;
    sessions.add(
      ExerciseSession(
        workoutId: workout.id,
        at: workout.startedAt,
        position: workout.position,
        sets: sets,
        weekKind: weekKinds.of(workout.position),
        name: workout.name,
      ),
    );
  }
  return sessions.sortedBy((session) => session.at);
}

/// When each exercise was last trained.
Map<String, DateTime> lastTrained(Iterable<Workout> workouts) {
  final last = <String, DateTime>{};
  for (final workout in workouts) {
    for (final exercise in workout.exercises) {
      if (exercise.sets.isEmpty) continue;
      final known = last[exercise.exerciseId];
      if (known == null || workout.startedAt.isAfter(known)) {
        last[exercise.exerciseId] = workout.startedAt;
      }
    }
  }
  return last;
}

/// The history of [exerciseId] as seen from the workout [currentWorkoutId]:
/// every earlier session, newest first. The workout in progress is not
/// history, whatever it has logged so far.
List<ExerciseSession> pastSessionsOf(
  String exerciseId,
  Iterable<Workout> workouts, {
  required String currentWorkoutId,
  WeekKinds weekKinds = const WeekKinds(),
}) => sessionsOf(
  exerciseId,
  workouts.where((workout) => workout.id != currentWorkoutId),
  weekKinds: weekKinds,
).reversed.toList();
