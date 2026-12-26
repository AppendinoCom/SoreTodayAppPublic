import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/model/planned_set.dart';
import '../domain/model/workout.dart';
import 'db/app_database.dart';
import 'workout_rows.dart';

/// What a lifter does to a workout in progress besides logging sets:
/// skipping, adding sets, swapping an exercise, starting over.
class WorkoutSessionRepository {
  WorkoutSessionRepository(this._db, {String Function()? newId})
    : _newId = newId ?? const Uuid().v7;

  final AppDatabase _db;
  final String Function() _newId;

  /// Marks an exercise passed on, or taken up again.
  Future<void> setSkipped(
    String workoutId, {
    required String exerciseId,
    String? slotId,
    required bool isSkipped,
  }) => _update(
    workoutId,
    exerciseId,
    slotId,
    WorkoutExercisesCompanion(skipped: Value(isSkipped)),
  );

  /// Marks an exercise completed early at [completedAt] (its open sets
  /// not done), or, with `null`, open again.
  Future<void> setCompletedAt(
    String workoutId, {
    required String exerciseId,
    String? slotId,
    required DateTime? completedAt,
  }) => _update(
    workoutId,
    exerciseId,
    slotId,
    WorkoutExercisesCompanion(completedAt: Value(completedAt?.toUtc())),
  );

  /// Sets how many sets the lifter added on top of the plan.
  Future<void> setExtraSets(
    String workoutId, {
    required String exerciseId,
    String? slotId,
    required Map<SetType, int> extraSets,
  }) => _update(
    workoutId,
    exerciseId,
    slotId,
    WorkoutExercisesCompanion(extraSets: Value(encodeExtraSets(extraSets))),
  );

  /// Sets which sets are taken out of this workout.
  Future<void> setRemovedSets(
    String workoutId, {
    required String exerciseId,
    String? slotId,
    required Map<SetType, List<int>> removedSets,
  }) => _update(
    workoutId,
    exerciseId,
    slotId,
    WorkoutExercisesCompanion(
      removedSets: Value(encodeRemovedSets(removedSets)),
    ),
  );

  Future<void> _update(
    String workoutId,
    String exerciseId,
    String? slotId,
    WorkoutExercisesCompanion change,
  ) => _db.transaction(() async {
    final rowId = await ensureExerciseRow(
      _db,
      workoutId,
      exerciseId,
      slotId,
      newId: _newId,
    );
    await (_db.update(
      _db.workoutExercises,
    )..where((e) => e.id.equals(rowId))).write(change);
  });

  /// Adds an exercise outside the plan, after the workout's others, with
  /// [setCount] working sets to fill in. One that is there already stays
  /// as it is.
  Future<void> addExercise(
    String workoutId, {
    required String exerciseId,
    required int setCount,
  }) => _db.transaction(() async {
    if (await findExerciseRow(_db, workoutId, exerciseId, null) != null) return;
    await _db
        .into(_db.workoutExercises)
        .insert(
          WorkoutExercisesCompanion.insert(
            id: _newId(),
            workoutId: workoutId,
            position: await nextExercisePosition(_db, workoutId),
            exerciseId: exerciseId,
            extraSets: Value(encodeExtraSets({SetType.working: setCount})),
          ),
        );
  });

  /// Forgets everything logged of an exercise in this workout. With
  /// [keepExercise] its row stays, for a swap made in this workout.
  Future<void> resetExercise(
    String workoutId, {
    required String exerciseId,
    String? slotId,
    bool keepExercise = false,
  }) => _db.transaction(() async {
    final row = await findExerciseRow(_db, workoutId, exerciseId, slotId);
    if (row == null) return;
    if (!keepExercise) {
      await (_db.delete(
        _db.workoutExercises,
      )..where((e) => e.id.equals(row.id))).go();
      return;
    }
    await (_db.delete(
      _db.loggedSets,
    )..where((s) => s.workoutExerciseId.equals(row.id))).go();
    await (_db.update(
      _db.workoutExercises,
    )..where((e) => e.id.equals(row.id))).write(
      const WorkoutExercisesCompanion(
        skipped: Value(false),
        extraSets: Value(null),
        removedSets: Value(null),
        completedAt: Value(null),
      ),
    );
  });

  /// Takes an exercise out of the workout with everything logged of it:
  /// for a slot ([slotId]) every exercise done for it, else the one added
  /// outside the plan (see `exercisesOfRemoval`).
  Future<void> removeExercise(
    String workoutId, {
    required String exerciseId,
    String? slotId,
  }) =>
      (_db.delete(_db.workoutExercises)..where(
            (e) =>
                e.workoutId.equals(workoutId) &
                (slotId != null
                    ? e.slotId.equals(slotId)
                    : e.slotId.isNull() & e.exerciseId.equals(exerciseId)),
          ))
          .go();

  /// Puts [exercises] back into the workout after the ones it has, in
  /// their order, with their sets: what [removeExercise] took out.
  Future<void> restoreExercises(
    String workoutId,
    List<WorkoutExercise> exercises,
  ) => _db.transaction(() async {
    var position = await nextExercisePosition(_db, workoutId);
    for (final exercise in exercises) {
      final rowId = _newId();
      await _db
          .into(_db.workoutExercises)
          .insert(
            WorkoutExercisesCompanion.insert(
              id: rowId,
              workoutId: workoutId,
              position: position++,
              exerciseId: exercise.exerciseId,
              slotId: Value(exercise.slotId),
              skipped: Value(exercise.isSkipped),
              extraSets: Value(encodeExtraSets(exercise.extraSets)),
              removedSets: Value(encodeRemovedSets(exercise.removedSets)),
              completedAt: Value(exercise.completedAt?.toUtc()),
            ),
          );
      for (final set in exercise.sets) {
        await _db
            .into(_db.loggedSets)
            .insert(loggedSetRow(set, id: _newId(), workoutExerciseId: rowId));
      }
    }
  });

  /// Makes [exerciseId] the exercise done for [slotId] in this workout.
  ///
  /// The slot's exercise is the one of its rows that comes last. Rows of
  /// the slot with nothing logged are dropped; one with sets stays as what
  /// was done before the swap. With [isPlanned] the exercise is what the
  /// plan asks for, so it needs a row only to come after such a leftover.
  Future<void> setSlotExercise(
    String workoutId, {
    required String slotId,
    required String exerciseId,
    required bool isPlanned,
  }) => _db.transaction(() async {
    final rows =
        await (_db.select(_db.workoutExercises)..where(
              (e) => e.workoutId.equals(workoutId) & e.slotId.equals(slotId),
            ))
            .get();
    final kept = <WorkoutExerciseRow>[];
    for (final row in rows) {
      final hasSets = await _hasSets(row.id);
      if (hasSets || row.exerciseId == exerciseId) {
        kept.add(row);
      } else {
        await (_db.delete(
          _db.workoutExercises,
        )..where((e) => e.id.equals(row.id))).go();
      }
    }
    final own = kept.where((row) => row.exerciseId == exerciseId).firstOrNull;
    if (own == null && isPlanned && kept.isEmpty) return;
    final position = await nextExercisePosition(_db, workoutId);
    if (own != null) {
      await (_db.update(_db.workoutExercises)
            ..where((e) => e.id.equals(own.id)))
          .write(WorkoutExercisesCompanion(position: Value(position)));
      return;
    }
    await _db
        .into(_db.workoutExercises)
        .insert(
          WorkoutExercisesCompanion.insert(
            id: _newId(),
            workoutId: workoutId,
            position: position,
            exerciseId: exerciseId,
            slotId: Value(slotId),
          ),
        );
  });

  Future<bool> _hasSets(String workoutExerciseId) async {
    final query = _db.select(_db.loggedSets)
      ..where((s) => s.workoutExerciseId.equals(workoutExerciseId))
      ..limit(1);
    return await query.getSingleOrNull() != null;
  }

  /// Starts the workout over: nothing logged, nothing skipped or swapped,
  /// not finished.
  Future<void> reset(String workoutId) => _db.transaction(() async {
    await (_db.delete(
      _db.workoutExercises,
    )..where((e) => e.workoutId.equals(workoutId))).go();
    await (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId)))
        .write(const WorkoutsCompanion(completedAt: Value(null)));
  });

  /// Writes down the rest taken after a set, if the set is still there.
  Future<void> setRestTaken(
    String workoutId, {
    required String exerciseId,
    String? slotId,
    required SetType type,
    required int index,
    required int seconds,
  }) async {
    final row = await findExerciseRow(_db, workoutId, exerciseId, slotId);
    if (row == null) return;
    await (_db.update(_db.loggedSets)..where(
          (s) =>
              s.workoutExerciseId.equals(row.id) &
              s.type.equalsValue(type) &
              s.setIndex.equals(index),
        ))
        .write(LoggedSetsCompanion(restSecondsActual: Value(seconds)));
  }

  /// The heaviest weight logged of each of [exerciseIds] in workouts
  /// started before [before], warm-ups aside.
  Future<Map<String, num>> bestWeights(
    Set<String> exerciseIds, {
    required DateTime before,
    String? exceptWorkoutId,
  }) async {
    final best = _db.loggedSets.weight.max();
    final query =
        _db.selectOnly(_db.loggedSets).join([
            innerJoin(
              _db.workoutExercises,
              _db.workoutExercises.id.equalsExp(
                _db.loggedSets.workoutExerciseId,
              ),
            ),
            innerJoin(
              _db.workouts,
              _db.workouts.id.equalsExp(_db.workoutExercises.workoutId),
            ),
          ])
          ..addColumns([_db.workoutExercises.exerciseId, best])
          ..where(
            _db.workoutExercises.exerciseId.isIn(exerciseIds) &
                _db.loggedSets.type.equalsValue(SetType.warmup).not() &
                _db.workouts.startedAt.isSmallerThanValue(before.toUtc()) &
                _db.workouts.id.equals(exceptWorkoutId ?? '').not(),
          )
          ..groupBy([_db.workoutExercises.exerciseId]);
    return {
      for (final row in await query.get())
        if (row.read(best) != null)
          row.read(_db.workoutExercises.exerciseId)!: row.read(best)!,
    };
  }
}
