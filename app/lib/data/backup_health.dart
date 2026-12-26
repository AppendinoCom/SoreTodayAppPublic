import 'package:drift/drift.dart';

import '../domain/cardio/cardio_metrics.dart';
import '../domain/model/workout.dart';
import '../domain/wellness/workout_readiness.dart';
import 'db/app_database.dart';
import 'health/health_log.dart';
import 'workout_rows.dart';

/// The health data in the lifter's workouts: whole workouts that came from
/// the health store, the heart rate of a cardio set, and the score in a
/// Readiness mark. The automatic backup leaves it out
/// (`ExportService.snapshot`), so a restore keeps what the phone has of it.
///
/// Which workouts of [db] came from the health store: marked so, or in the
/// phone's log from before the mark.
Future<Set<String>> workoutsFromHealth(AppDatabase db) async {
  final marked = db.select(db.workouts)
    ..where((row) => row.importedFrom.isNotNull());
  return {
    for (final row in await marked.get()) row.id,
    ...await HealthLog(db).refs(HealthRecordKind.workoutImported),
  };
}

WorkoutRow workoutWithoutScore(WorkoutRow row) => row.copyWith(
  readiness: Value(
    encodeReadiness(decodeReadiness(row.readiness)?.withoutScore()),
  ),
);

LoggedSetRow setWithoutHeart(LoggedSetRow row) => row.cardio == null
    ? row
    : row.copyWith(
        cardio: Value(encodeCardio(withoutHeart(decodeCardio(row.cardio)))),
      );

/// The health data a phone's workouts hold, taken before a restore writes
/// over them.
class KeptWorkoutHealth {
  KeptWorkoutHealth._(this._db, this._marks, this._hearts);

  static Future<KeptWorkoutHealth> of(AppDatabase db) async {
    final marked = db.select(db.workouts)
      ..where((row) => row.readiness.isNotNull());
    return KeptWorkoutHealth._(
      db,
      {
        for (final row in await marked.get())
          row.id: decodeReadiness(row.readiness),
      },
      {
        for (final (place, row) in await _cardioSets(db))
          place: decodeCardio(row.cardio),
      },
    );
  }

  final AppDatabase _db;

  /// By workout id.
  final Map<String, WorkoutReadiness?> _marks;
  final Map<_SetPlace, CardioMetrics?> _hearts;

  /// Gives the [restored] workouts what their backup came without.
  Future<void> putBack(List<Workout> restored) async {
    for (final workout in restored) {
      final mark = workout.readiness;
      final whole = mark?.withScoreOf(_marks[workout.id]);
      if (identical(whole, mark)) continue;
      await (_db.update(_db.workouts)
            ..where((row) => row.id.equals(workout.id)))
          .write(WorkoutsCompanion(readiness: Value(encodeReadiness(whole))));
    }
    if (_hearts.isEmpty) return;
    final ids = {for (final workout in restored) workout.id};
    final sets = await _cardioSets(_db, all: true);
    await _db.batch((batch) {
      for (final (place, row) in sets) {
        final here = _hearts[place];
        if (here == null || !ids.contains(place.workoutId)) continue;
        final cardio = encodeCardio(
          withHeartOf(decodeCardio(row.cardio), here),
        );
        if (cardio == row.cardio) continue;
        batch.update(
          _db.loggedSets,
          LoggedSetsCompanion(cardio: Value(cardio)),
          where: (set) => set.id.equals(row.id),
        );
      }
    });
  }
}

/// Where a set sits and when it was logged: the same set in a backup and
/// on the phone, whose row ids differ.
typedef _SetPlace = ({
  String workoutId,
  String exerciseId,
  String? slotId,
  String type,
  int index,
  DateTime at,
});

/// The sets with cardio metrics, or [all] of them.
Future<List<(_SetPlace, LoggedSetRow)>> _cardioSets(
  AppDatabase db, {
  bool all = false,
}) async {
  final query = db.select(db.loggedSets).join([
    innerJoin(
      db.workoutExercises,
      db.workoutExercises.id.equalsExp(db.loggedSets.workoutExerciseId),
    ),
  ]);
  if (!all) query.where(db.loggedSets.cardio.isNotNull());
  return [
    for (final row in await query.get())
      _placed(row.readTable(db.workoutExercises), row.readTable(db.loggedSets)),
  ];
}

(_SetPlace, LoggedSetRow) _placed(
  WorkoutExerciseRow exercise,
  LoggedSetRow set,
) => (
  (
    workoutId: exercise.workoutId,
    exerciseId: exercise.exerciseId,
    slotId: exercise.slotId,
    type: set.type.name,
    index: set.setIndex,
    at: set.loggedAt.toUtc(),
  ),
  set,
);
