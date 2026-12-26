import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import '../domain/model/program.dart';
import '../domain/model/workout.dart';
import 'db/app_database.dart';
import 'workout_rows.dart';

/// Reads the training log as a whole, for history and statistics.
class HistoryRepository {
  HistoryRepository(this._db);

  final AppDatabase _db;

  /// Every workout with at least one logged set, newest first, with all
  /// its exercises and sets. Three queries, whatever the size of the log.
  Future<List<Workout>> workouts() async {
    final workoutRows = await (_db.select(
      _db.workouts,
    )..orderBy([(w) => OrderingTerm.desc(w.startedAt)])).get();
    final exerciseRows = await (_db.select(
      _db.workoutExercises,
    )..orderBy([(e) => OrderingTerm.asc(e.position)])).get();
    final setsByExercise = groupBy(
      await _db.select(_db.loggedSets).get(),
      (LoggedSetRow set) => set.workoutExerciseId,
    );
    final exercisesByWorkout = groupBy(
      exerciseRows,
      (WorkoutExerciseRow exercise) => exercise.workoutId,
    );
    return [
      for (final row in workoutRows)
        if (exercisesByWorkout[row.id] case final exercises?)
          workoutOf(row, [
            for (final exercise in exercises)
              WorkoutExercise(
                exerciseId: exercise.exerciseId,
                slotId: exercise.slotId,
                sets: _sets(setsByExercise[exercise.id]),
              ),
          ]),
    ].where((w) => w.exercises.any((e) => e.sets.isNotEmpty)).toList();
  }

  /// Fires whenever a workout or a set is written or deleted.
  Stream<void> changes() => _db.tableUpdates(
    TableUpdateQuery.onAllTables([
      _db.workouts,
      _db.workoutExercises,
      _db.loggedSets,
    ]),
  );

  /// Every program the lifter has, by id; workouts refer to their days.
  Future<Map<String, Program>> programs() async {
    final rows = await _db.select(_db.programs).get();
    return {
      for (final row in rows)
        row.id: Program.fromJson(
          jsonDecode(row.document) as Map<String, Object?>,
        ),
    };
  }

  /// Deletes a workout with everything logged in it.
  Future<void> deleteWorkout(String id) =>
      (_db.delete(_db.workouts)..where((w) => w.id.equals(id))).go();
}

List<LoggedSet> _sets(List<LoggedSetRow>? rows) =>
    [for (final row in rows ?? const <LoggedSetRow>[]) loggedSetOf(row)]
        .sortedByCompare((set) => (set.type.index, set.index), _compareOrders);

int _compareOrders((int, int) a, (int, int) b) =>
    a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
