import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import '../domain/model/program.dart';
import '../domain/model/workout.dart';
import '../domain/run/week_kinds.dart';
import '../domain/tips/tip_history.dart';
import 'db/app_database.dart';
import 'workout_rows.dart';

/// Reads the past the weight tips are counted from. Read-only.
class TipsRepository {
  TipsRepository(this._db);

  final AppDatabase _db;

  /// Everything the tips of [exerciseIds] need, in one call: every earlier
  /// workout they were trained in (holding only those exercises), their
  /// progress-reference resets, and when anything was last trained.
  ///
  /// The workout being done is left out with [exceptWorkoutId]; [before]
  /// leaves out workouts started at or after that moment, for the tips of
  /// a workout that is not the latest.
  Future<TrainingHistory> load(
    Set<String> exerciseIds, {
    String? exceptWorkoutId,
    DateTime? before,
  }) async {
    final earlier = _earlier(exceptWorkoutId, before);
    return TrainingHistory(
      workouts: await _workouts(exerciseIds, earlier),
      resets: await _resets(exerciseIds),
      lastTrainedAt: await _lastTrainedAt(earlier),
      weekKinds: await _weekKinds(),
    );
  }

  /// What the one-rep max of [exerciseId] is told from (`recentMax`),
  /// without a workout still being done, as in that workout itself.
  Future<ExerciseHistory> historyOf(String exerciseId) async {
    final ids = {exerciseId};
    return TrainingHistory(
      workouts: await _workouts(ids, _db.workouts.completedAt.isNotNull()),
      resets: await _resets(ids),
    ).of(exerciseId);
  }

  /// The kinds of the weeks of every stored program, read from the
  /// programs as they are now.
  Future<WeekKinds> _weekKinds() async => WeekKinds.of([
    for (final row in await _db.select(_db.programs).get())
      Program.fromJson(jsonDecode(row.document) as Map<String, Object?>),
  ]);

  Expression<bool> _earlier(String? exceptWorkoutId, DateTime? before) {
    Expression<bool> earlier = _db.workouts.id
        .equals(exceptWorkoutId ?? '')
        .not();
    if (before != null) {
      earlier &= _db.workouts.startedAt.isSmallerThanValue(before.toUtc());
    }
    return earlier;
  }

  /// Joins a logged set to its exercise entry and its workout.
  List<Join<HasResultSet, dynamic>> get _toWorkout => [
    innerJoin(
      _db.workoutExercises,
      _db.workoutExercises.id.equalsExp(_db.loggedSets.workoutExerciseId),
    ),
    innerJoin(
      _db.workouts,
      _db.workouts.id.equalsExp(_db.workoutExercises.workoutId),
    ),
  ];

  Future<List<Workout>> _workouts(
    Set<String> exerciseIds,
    Expression<bool> earlier,
  ) async {
    final query = _db.select(_db.loggedSets).join(_toWorkout)
      ..where(_db.workoutExercises.exerciseId.isIn(exerciseIds) & earlier)
      ..orderBy([
        OrderingTerm.asc(_db.workouts.startedAt),
        OrderingTerm.asc(_db.workoutExercises.position),
      ]);
    final workouts = <String, WorkoutRow>{};
    final exercises = <String, WorkoutExerciseRow>{};
    final sets = <String, List<LoggedSet>>{};
    for (final row in await query.get()) {
      final workout = row.readTable(_db.workouts);
      final exercise = row.readTable(_db.workoutExercises);
      workouts[workout.id] = workout;
      exercises[exercise.id] = exercise;
      sets
          .putIfAbsent(exercise.id, () => [])
          .add(loggedSetOf(row.readTable(_db.loggedSets)));
    }
    final byWorkout = groupBy(exercises.values, (e) => e.workoutId);
    return [
      for (final workout in workouts.values)
        workoutOf(workout, [
          for (final exercise in byWorkout[workout.id]!)
            WorkoutExercise(
              exerciseId: exercise.exerciseId,
              slotId: exercise.slotId,
              sets: sets[exercise.id]!.sortedByCompare(
                (set) => (set.type.index, set.index),
                _compareOrders,
              ),
            ),
        ]),
    ];
  }

  Future<Map<String, DateTime>> _resets(Set<String> exerciseIds) async {
    final query = _db.select(_db.progressResets)
      ..where((reset) => reset.exerciseId.isIn(exerciseIds));
    return {for (final row in await query.get()) row.exerciseId: row.resetAt};
  }

  /// The latest set that holds anything; a set kept only as "skipped"
  /// (no weight, no reps) is not training.
  Future<DateTime?> _lastTrainedAt(Expression<bool> earlier) {
    final sets = _db.loggedSets;
    final last = sets.loggedAt.max();
    final hasValue =
        sets.weight.isBiggerThanValue(0) |
        sets.reps.isBiggerThanValue(0) |
        sets.weightText.isNotNull();
    final query = _db.selectOnly(sets).join(_toWorkout)
      ..addColumns([last])
      ..where(earlier & hasValue);
    return query.map((row) => row.read(last)).getSingle();
  }
}

int _compareOrders((int, int) a, (int, int) b) =>
    a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
