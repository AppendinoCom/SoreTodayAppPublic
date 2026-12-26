import 'db/app_database.dart';

/// The moment a lifter chose "use as new reference" for an exercise: from
/// the training it was taken in on, older results no longer count for the
/// weight tips (see `ExerciseHistory.counted`).
class ProgressReferenceRepository {
  ProgressReferenceRepository(this._db);

  final AppDatabase _db;

  /// When the reference of [exerciseId] was last reset; `null` when never.
  Future<DateTime?> of(String exerciseId) async {
    final query = _db.select(_db.progressResets)
      ..where((reset) => reset.exerciseId.equals(exerciseId));
    return (await query.getSingleOrNull())?.resetAt;
  }

  /// Resets the reference of [exerciseId] to [resetAt]; `null` takes the
  /// reset away, so that everything ever trained counts again.
  Future<void> put(String exerciseId, DateTime? resetAt) async {
    if (resetAt == null) {
      await (_db.delete(
        _db.progressResets,
      )..where((reset) => reset.exerciseId.equals(exerciseId))).go();
      return;
    }
    await _db
        .into(_db.progressResets)
        .insertOnConflictUpdate(
          ProgressResetsCompanion.insert(
            exerciseId: exerciseId,
            resetAt: resetAt.toUtc(),
          ),
        );
  }
}
