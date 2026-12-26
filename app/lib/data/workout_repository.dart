import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/cardio/cardio_metrics.dart';
import '../domain/model/planned_set.dart';
import '../domain/model/previous_performance.dart';
import '../domain/model/routine.dart';
import '../domain/model/workout.dart';
import '../domain/wellness/workout_readiness.dart';
import 'db/app_database.dart';
import 'workout_rows.dart';

/// Workouts and the sets logged in them.
class WorkoutRepository {
  WorkoutRepository(this._db, {String Function()? newId})
    : _newId = newId ?? const Uuid().v7;

  final AppDatabase _db;
  final String Function() _newId;

  /// Saves whole workouts, replacing any saved before under the same id.
  Future<void> saveAll(Iterable<Workout> workouts) {
    final all = workouts.toList();
    return _db.transaction(() async {
      await (_db.delete(
        _db.workouts,
      )..where((workout) => workout.id.isIn([for (final w in all) w.id]))).go();
      await _db.batch((batch) {
        for (final workout in all) {
          batch.insert(_db.workouts, workoutRow(workout));
          _insertExercises(batch, workout);
        }
      });
    });
  }

  void _insertExercises(Batch batch, Workout workout) {
    for (final (position, exercise) in workout.exercises.indexed) {
      final rowId = _newId();
      batch.insert(
        _db.workoutExercises,
        WorkoutExercisesCompanion.insert(
          id: rowId,
          workoutId: workout.id,
          position: position,
          exerciseId: exercise.exerciseId,
          slotId: Value(exercise.slotId),
          skipped: Value(exercise.isSkipped),
          extraSets: Value(encodeExtraSets(exercise.extraSets)),
          removedSets: Value(encodeRemovedSets(exercise.removedSets)),
          completedAt: Value(exercise.completedAt?.toUtc()),
        ),
      );
      batch.insertAll(_db.loggedSets, [
        for (final set in exercise.sets)
          loggedSetRow(set, id: _newId(), workoutExerciseId: rowId),
      ]);
    }
  }

  /// The workouts of one cycle of a program run, oldest first, without
  /// their exercises.
  Future<List<Workout>> ofRun(String programId, int cycle) async {
    final query = _db.select(_db.workouts)
      ..where((w) => w.programId.equals(programId) & w.cycle.equals(cycle))
      ..orderBy([(w) => OrderingTerm.asc(w.startedAt)]);
    return [for (final row in await query.get()) workoutOf(row)];
  }

  /// A workout with everything logged in it.
  Future<Workout?> find(String id) async {
    final row = await (_db.select(
      _db.workouts,
    )..where((w) => w.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final exercises =
        await (_db.select(_db.workoutExercises)
              ..where((e) => e.workoutId.equals(id))
              ..orderBy([(e) => OrderingTerm.asc(e.position)]))
            .get();
    return workoutOf(row, [
      for (final exercise in exercises)
        workoutExerciseOf(exercise, await _sets(exercise.id)),
    ]);
  }

  Future<List<LoggedSet>> _sets(String workoutExerciseId) async {
    final rows = await (_db.select(
      _db.loggedSets,
    )..where((s) => s.workoutExerciseId.equals(workoutExerciseId))).get();
    return [for (final row in rows) loggedSetOf(row)]
        .sortedByCompare((set) => (set.type.index, set.index), _compareOrders);
  }

  /// Starts a workout: a day of a program run, or a free one, which
  /// carries its own [plan] and may say which stored routine it follows.
  ///
  /// [id] is given for a workout the watch started on its own (W15).
  Future<Workout> start({
    ProgramPosition? position,
    Routine? plan,
    String? routineId,
    String? name,
    required DateTime at,
    String? id,
    WorkoutReadiness? readiness,
  }) async {
    assert(position == null || plan == null, 'a program day has no own plan');
    final workout = Workout(
      id: id ?? _newId(),
      startedAt: at.toUtc(),
      position: position,
      plan: plan,
      routineId: routineId,
      name: name,
      readiness: readiness,
    );
    await _db.into(_db.workouts).insert(workoutRow(workout));
    return workout;
  }

  /// Replaces the plan a free workout carries.
  Future<void> setPlan(String workoutId, Routine plan) =>
      (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId))).write(
        WorkoutsCompanion(plan: Value(encodePlan(plan))),
      );

  /// Keeps the lifter's own order of a workout's exercises (see
  /// `Workout.exerciseOrder`); the program it follows stays as it is.
  Future<void> setExerciseOrder(String workoutId, List<String>? order) =>
      (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId))).write(
        WorkoutsCompanion(exerciseOrder: Value(encodeExerciseOrder(order))),
      );

  /// Keeps the lifter's note on the whole workout; blank takes it off.
  Future<void> setNote(String workoutId, String note) =>
      (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId))).write(
        WorkoutsCompanion(
          note: Value(note.trim().isEmpty ? null : note.trim()),
        ),
      );

  /// Keeps the changes made to a program day's exercises for this workout
  /// only (see `Workout.slotPatches`).
  Future<void> setSlotPatches(
    String workoutId,
    Map<String, Map<String, Object?>> patches,
  ) => (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId))).write(
    WorkoutsCompanion(slotPatches: Value(encodeSlotPatches(patches))),
  );

  /// Keeps [patch] as the changes made to [slotId] for this workout only,
  /// in place of those it had; nothing for an empty one or `null`.
  Future<void> setSlotPatch(
    String workoutId,
    String slotId,
    Map<String, Object?>? patch,
  ) => _db.transaction(() async {
    final workout = await find(workoutId);
    if (workout == null) return;
    await setSlotPatches(workoutId, {
      for (final MapEntry(:key, :value) in workout.slotPatches.entries)
        if (key != slotId) key: value,
      if (patch != null && patch.isNotEmpty) slotId: patch,
    });
  });

  /// Runs [writes] as one change: who follows the workout hears of it once
  /// all of it is there, never of a part.
  Future<T> atOnce<T>(Future<T> Function() writes) => _db.transaction(writes);

  /// Keeps the workout's Readiness mark (see `Workout.readiness`);
  /// `null` makes it an ordinary workout again.
  Future<void> setReadiness(String workoutId, WorkoutReadiness? mark) =>
      (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId))).write(
        WorkoutsCompanion(readiness: Value(encodeReadiness(mark))),
      );

  /// The stored Readiness mark of a workout as it changes, as its JSON
  /// text: the workout screen reloads when something other than itself
  /// (the Readiness applier, *Undo*, sync) puts it on or takes it off.
  Stream<String?> watchReadiness(String workoutId) {
    Future<String?> read() async {
      final query = _db.selectOnly(_db.workouts)
        ..addColumns([_db.workouts.readiness])
        ..where(_db.workouts.id.equals(workoutId));
      final row = await query.getSingleOrNull();
      return row?.read(_db.workouts.readiness);
    }

    Stream<String?> all() async* {
      yield await read();
      await for (final _ in _db.tableUpdates(
        TableUpdateQuery.onTable(_db.workouts),
      )) {
        yield await read();
      }
    }

    return all().distinct();
  }

  /// Marks a workout as brought in from the health store [origin]
  /// (`Workout.importedFrom`), so the mark syncs with it.
  Future<void> setImportedFrom(String workoutId, String origin) =>
      (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId))).write(
        WorkoutsCompanion(importedFrom: Value(origin)),
      );

  /// Says which stored routine a free workout belongs to, and under which
  /// name it is listed.
  Future<void> setRoutine(
    String workoutId, {
    required String? routineId,
    required String? name,
  }) => (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId))).write(
    WorkoutsCompanion(routineId: Value(routineId), name: Value(name)),
  );

  /// Rewrites the cardio metrics of every set of [workoutId] with what
  /// [update] makes of them (an imported session's heart rate, read
  /// later); nothing else of the workout changes.
  Future<void> updateCardioMetrics(
    String workoutId,
    CardioMetrics Function(CardioMetrics? metrics) update,
  ) => _db.transaction(() async {
    final exercises = _db.select(_db.workoutExercises)
      ..where((e) => e.workoutId.equals(workoutId));
    final ids = [for (final e in await exercises.get()) e.id];
    final sets = await (_db.select(
      _db.loggedSets,
    )..where((s) => s.workoutExerciseId.isIn(ids))).get();
    for (final set in sets) {
      final before = decodeCardio(set.cardio);
      await (_db.update(
        _db.loggedSets,
      )..where((s) => s.id.equals(set.id))).write(
        LoggedSetsCompanion(cardio: Value(encodeCardio(update(before)))),
      );
    }
  });

  /// Deletes a workout with everything logged in it.
  Future<void> delete(String workoutId) =>
      (_db.delete(_db.workouts)..where((w) => w.id.equals(workoutId))).go();

  /// The id of the workout started last at or after [since] that is not
  /// finished yet, of a program day or free; `null` when there is none.
  Future<String?> latestOpenWorkoutId({required DateTime since}) async {
    final query = _db.select(_db.workouts)
      ..where(
        (w) =>
            w.completedAt.isNull() &
            w.startedAt.isBiggerOrEqualValue(since.toUtc()),
      )
      ..orderBy([(w) => OrderingTerm.desc(w.startedAt)])
      ..limit(1);
    return (await query.getSingleOrNull())?.id;
  }

  /// The ids of the workouts of this app (not the ones imported from the
  /// health store) started at or after [since], open or finished.
  Future<Set<String>> ownWorkoutIdsSince(DateTime since) async {
    final query = _db.select(_db.workouts)
      ..where(
        (w) =>
            w.importedFrom.isNull() &
            w.startedAt.isBiggerOrEqualValue(since.toUtc()),
      );
    return {for (final workout in await query.get()) workout.id};
  }

  /// Whether Readiness changed a workout started at or after [since]
  /// (`Workout.readiness`).
  Future<bool> hasEasedWorkoutSince(DateTime since) async {
    final query = _db.select(_db.workouts)
      ..where(
        (w) =>
            w.readiness.isNotNull() &
            w.startedAt.isBiggerOrEqualValue(since.toUtc()),
      )
      ..limit(1);
    return await query.getSingleOrNull() != null;
  }

  /// The id of the workout finished last of those started at or after
  /// [since]; `null` when none is.
  Future<String?> latestFinishedWorkoutId({required DateTime since}) async {
    final query = _db.select(_db.workouts)
      ..where(
        (w) =>
            w.completedAt.isNotNull() &
            w.startedAt.isBiggerOrEqualValue(since.toUtc()),
      )
      ..orderBy([(w) => OrderingTerm.desc(w.completedAt)])
      ..limit(1);
    return (await query.getSingleOrNull())?.id;
  }

  /// The free workout started last at or after [since] that is not
  /// finished yet, with everything logged in it.
  Future<Workout?> openFreeWorkout({required DateTime since}) async {
    final query = _db.select(_db.workouts)
      ..where(
        (w) =>
            w.programId.isNull() &
            w.completedAt.isNull() &
            w.startedAt.isBiggerOrEqualValue(since.toUtc()),
      )
      ..orderBy([(w) => OrderingTerm.desc(w.startedAt)])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row == null ? null : find(row.id);
  }

  /// Fires whenever a workout or something logged in one changes.
  Stream<void> changes() => _db.tableUpdates(
    TableUpdateQuery.onAllTables([
      _db.workouts,
      _db.workoutExercises,
      _db.loggedSets,
    ]),
  );

  /// Logs a set, or overwrites the one logged under the same type and index.
  /// An exercise the lifter had skipped counts as taken up again.
  Future<void> logSet(
    String workoutId, {
    required String exerciseId,
    String? slotId,
    required LoggedSet set,
  }) => _db.transaction(() async {
    final rowId = await ensureExerciseRow(
      _db,
      workoutId,
      exerciseId,
      slotId,
      newId: _newId,
    );
    await (_db.update(_db.workoutExercises)..where((e) => e.id.equals(rowId)))
        .write(const WorkoutExercisesCompanion(skipped: Value(false)));
    final row = loggedSetRow(set, id: _newId(), workoutExerciseId: rowId);
    await _db
        .into(_db.loggedSets)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(id: const Value.absent()),
            target: [
              _db.loggedSets.workoutExerciseId,
              _db.loggedSets.type,
              _db.loggedSets.setIndex,
            ],
          ),
        );
  });

  /// Takes a logged set back. An exercise completed early whose last set
  /// this was is not completed any more: nothing of it is ticked, so it is
  /// an unfinished exercise again. An exercise left with nothing to
  /// remember (no sets, not skipped, no added sets, not completed) goes
  /// with it, unless [keepExercise] says its row stands for a swap made in
  /// this workout.
  Future<void> removeSet(
    String workoutId, {
    required String exerciseId,
    String? slotId,
    required SetType type,
    required int index,
    bool keepExercise = false,
  }) => _db.transaction(() async {
    final row = await findExerciseRow(_db, workoutId, exerciseId, slotId);
    if (row == null) return;
    await (_db.delete(_db.loggedSets)..where(
          (s) =>
              s.workoutExerciseId.equals(row.id) &
              s.type.equalsValue(type) &
              s.setIndex.equals(index),
        ))
        .go();
    if ((await _sets(row.id)).isNotEmpty) return;
    final isBare =
        !row.skipped &&
        row.extraSets == null &&
        row.removedSets == null &&
        !keepExercise;
    final exercise = _db.workoutExercises;
    if (isBare) {
      await (_db.delete(exercise)..where((e) => e.id.equals(row.id))).go();
    } else if (row.completedAt != null) {
      await (_db.update(exercise)..where((e) => e.id.equals(row.id))).write(
        const WorkoutExercisesCompanion(completedAt: Value(null)),
      );
    }
  });

  /// Moves a workout to start at [startedAt] and end [duration] later,
  /// without pauses.
  /// Its logged sets move by as much as its start, so that they stay
  /// within it and keep their order.
  Future<void> setTimes(
    String workoutId, {
    required DateTime startedAt,
    required Duration duration,
  }) => _db.transaction(() async {
    final workout = await (_db.select(
      _db.workouts,
    )..where((w) => w.id.equals(workoutId))).getSingleOrNull();
    if (workout == null) return;
    final shift = startedAt.toUtc().difference(workout.startedAt.toUtc());
    await (_db.update(
      _db.workouts,
    )..where((w) => w.id.equals(workoutId))).write(
      // The lifter gives the time trained, so no pause is left in it.
      WorkoutsCompanion(
        startedAt: Value(startedAt.toUtc()),
        completedAt: Value(startedAt.toUtc().add(duration)),
        pausedSeconds: const Value(0),
        pausedAt: const Value(null),
      ),
    );
    if (shift == Duration.zero) return;
    final exercises = _db.selectOnly(_db.workoutExercises)
      ..addColumns([_db.workoutExercises.id])
      ..where(_db.workoutExercises.workoutId.equals(workoutId));
    final sets = await (_db.select(
      _db.loggedSets,
    )..where((set) => set.workoutExerciseId.isInQuery(exercises))).get();
    for (final set in sets) {
      await (_db.update(
        _db.loggedSets,
      )..where((s) => s.id.equals(set.id))).write(
        LoggedSetsCompanion(
          loggedAt: Value(set.loggedAt.add(shift)),
          modifiedAt: Value(set.modifiedAt?.add(shift)),
        ),
      );
    }
  });

  /// Marks the workout done at [at], or open again with `null`. A pause
  /// going on ends at [at]: a finished workout is never paused.
  Future<void> setCompleted(String workoutId, DateTime? at) =>
      _db.transaction(() async {
        if (at != null) await resume(workoutId, at);
        await (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId)))
            .write(WorkoutsCompanion(completedAt: Value(at?.toUtc())));
      });

  /// Pauses the workout from [at]: its clock and the rest timer stop until
  /// [resume]. A workout already paused or finished stays as it is.
  Future<void> pause(String workoutId, DateTime at) =>
      (_db.update(_db.workouts)..where(
            (w) =>
                w.id.equals(workoutId) &
                w.pausedAt.isNull() &
                w.completedAt.isNull(),
          ))
          .write(WorkoutsCompanion(pausedAt: Value(at.toUtc())));

  /// Ends the pause going on at [at], adding it to the workout's paused
  /// time; a workout not paused stays as it is.
  Future<void> resume(String workoutId, DateTime at) =>
      _db.transaction(() async {
        final row = await (_db.select(
          _db.workouts,
        )..where((w) => w.id.equals(workoutId))).getSingleOrNull();
        final since = row?.pausedAt;
        if (row == null || since == null) return;
        final paused = at.isAfter(since) ? at.difference(since).inSeconds : 0;
        await (_db.update(
          _db.workouts,
        )..where((w) => w.id.equals(workoutId))).write(
          WorkoutsCompanion(
            pausedSeconds: Value(row.pausedSeconds + paused),
            pausedAt: const Value(null),
          ),
        );
      });

  /// For each of [exerciseIds], the sets of the last workout before
  /// [before] it was trained in. Exercises never trained are left out, and
  /// so is a workout the exercise was only skipped or planned in.
  Future<Map<String, PreviousPerformance>> previousPerformances(
    Set<String> exerciseIds, {
    required DateTime before,
    String? exceptWorkoutId,
  }) async {
    final found = <String, PreviousPerformance>{};
    final trained = _db.selectOnly(_db.loggedSets)
      ..addColumns([_db.loggedSets.workoutExerciseId]);
    for (final exerciseId in exerciseIds) {
      final query =
          _db.select(_db.workoutExercises).join([
              innerJoin(
                _db.workouts,
                _db.workouts.id.equalsExp(_db.workoutExercises.workoutId),
              ),
            ])
            ..where(
              _db.workoutExercises.exerciseId.equals(exerciseId) &
                  _db.workoutExercises.id.isInQuery(trained) &
                  _db.workouts.startedAt.isSmallerThanValue(before.toUtc()) &
                  _db.workouts.id.equals(exceptWorkoutId ?? '').not(),
            )
            ..orderBy([OrderingTerm.desc(_db.workouts.startedAt)])
            ..limit(1);
      final row = await query.getSingleOrNull();
      if (row == null) continue;
      final workout = row.readTable(_db.workouts);
      found[exerciseId] = PreviousPerformance(
        at: workout.startedAt,
        position: positionOf(workout),
        sets: await _sets(row.readTable(_db.workoutExercises).id),
      );
    }
    return found;
  }
}

int _compareOrders((int, int) a, (int, int) b) =>
    a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
