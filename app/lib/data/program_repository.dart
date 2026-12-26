import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/model/program.dart';
import '../domain/plan/edit/program_edit.dart';
import '../domain/plan/edit/program_parts.dart';
import '../domain/model/slot_change.dart';
import '../domain/model/workout.dart';
import '../domain/run/program_run.dart';
import '../domain/run/skipped_day.dart';
import 'db/app_database.dart';
import 'workout_rows.dart';

/// A program the lifter has on the device.
class StoredProgram {
  const StoredProgram({
    required this.program,
    required this.isActive,
    required this.workoutCount,
    this.cycle,
  });

  /// The plan, without its exercise catalogue.
  final Program program;

  /// The one the lifter follows now.
  final bool isActive;

  /// The cycle its run is in; `null` for a program never started.
  final int? cycle;

  /// Workouts logged in it, over all cycles.
  final int workoutCount;
}

/// A finished workout with how much was logged in it.
class FinishedWorkout {
  const FinishedWorkout(this.workout, {required this.setCount});

  /// Without its exercises.
  final Workout workout;
  final int setCount;
}

/// A program opened for editing: its plan, the lifter's swaps on it and
/// where its run stands.
class EditableProgram {
  const EditableProgram({
    required this.program,
    required this.changes,
    required this.cycle,
    required this.isActive,
    this.trainedDayIds = const {},
    this.imported,
  });

  /// The plan, without its exercise catalogue.
  final Program program;
  final List<SlotChange> changes;

  /// The days with a workout in any cycle. Their log names them, so they
  /// stay in the program.
  final Set<String> trainedDayIds;

  /// The cycle its run is in; 1 for a program never started.
  final int cycle;
  final bool isActive;

  /// The plan as it was brought in; `null` for a program the lifter made.
  final Program? imported;
}

/// Thrown when the program the lifter follows is asked to be deleted.
class ProgramIsActive implements Exception {
  const ProgramIsActive();
}

/// Programs and the lifter's run through them.
class ProgramRepository {
  ProgramRepository(this._db, {String Function()? newId})
    : _newId = newId ?? const Uuid().v7;

  final AppDatabase _db;
  final String Function() _newId;

  /// Brings a program in, from a file or a backup: saves its plan and
  /// keeps it as the version the lifter can go back to. Its exercises are
  /// not part of the row; save them with the exercise repository.
  Future<void> save(Program program) => restore(program, original: program);

  /// Puts a program back as a backup holds it: its plan now and the
  /// version it was brought in as, `null` for one the lifter made.
  Future<void> restore(Program program, {required Program? original}) => _db
      .into(_db.programs)
      .insertOnConflictUpdate(
        ProgramsCompanion.insert(
          id: program.id,
          name: program.name,
          document: _document(program),
          original: Value(original == null ? null : _document(original)),
        ),
      );

  /// Saves a program the lifter made: there is no version to go back to.
  Future<void> create(Program program) => _db
      .into(_db.programs)
      .insert(
        ProgramsCompanion.insert(
          id: program.id,
          name: program.name,
          document: _document(program),
        ),
      );

  /// Saves the lifter's edit of a stored program with the swaps that are
  /// left of it. The version it was brought in as stays as it is.
  Future<void> saveEdited(Program program, List<SlotChange> changes) =>
      _db.transaction(() async {
        await (_db.update(
          _db.programs,
        )..where((row) => row.id.equals(program.id))).write(
          ProgramsCompanion(
            name: Value(program.name),
            document: Value(_document(program)),
          ),
        );
        await replaceChanges(program.id, changes);
      });

  /// Puts a newer version of a stored program in its place, [original]
  /// being what a reset goes back to from now on. The run stays where it
  /// is; "up next" follows the log again when it pointed at a week or a
  /// day the plan no longer has.
  Future<void> saveUpdated(
    Program program, {
    required Program original,
    required List<SlotChange> changes,
  }) => _db.transaction(() async {
    await saveEdited(program, changes);
    await (_db.update(_db.programs)..where((row) => row.id.equals(program.id)))
        .write(ProgramsCompanion(original: Value(_document(original))));
    final run = await _run(program.id);
    final pointer = run == null ? null : _pointer(run);
    if (pointer == null) return;
    final isThere =
        pointer.weekNumber <= weekCountOf(program) &&
        program.days.any((day) => day.id == pointer.dayId);
    if (!isThere) await setPointer(program.id, null);
  });

  /// Marks week [week] of a stored program as [kind], from outside the
  /// editor (Today, the plan). The version it was brought in as stays.
  Future<void> setWeekKind(String programId, int week, WeekKind kind) =>
      _db.transaction(() async {
        final row = await (_db.select(
          _db.programs,
        )..where((p) => p.id.equals(programId))).getSingleOrNull();
        if (row == null) return;
        final program = _program(row);
        if (week < 1 || week > program.weeks.length) return;
        await (_db.update(
          _db.programs,
        )..where((p) => p.id.equals(programId))).write(
          ProgramsCompanion(
            document: Value(_document(withWeekKind(program, week, kind))),
          ),
        );
      });

  /// A stored program with what its editor needs; `null` when there is no
  /// such program.
  Future<EditableProgram?> forEditing(String programId) async {
    final row = await (_db.select(
      _db.programs,
    )..where((program) => program.id.equals(programId))).getSingleOrNull();
    if (row == null) return null;
    final run = await _run(programId);
    final original = row.original;
    final trained =
        await (_db.selectOnly(_db.workouts, distinct: true)
              ..addColumns([_db.workouts.dayId])
              ..where(_db.workouts.programId.equals(programId)))
            .get();
    return EditableProgram(
      program: _program(row),
      changes: await _changes(programId),
      trainedDayIds: {
        for (final workout in trained) ?workout.read(_db.workouts.dayId),
      },
      cycle: run?.cycle ?? 1,
      isActive: run?.isActive ?? false,
      imported: original == null
          ? null
          : Program.fromJson(jsonDecode(original) as Map<String, Object?>),
    );
  }

  /// Makes [programId] the program the lifter follows, in [cycle].
  Future<void> activate(
    String programId, {
    required int cycle,
    required DateTime at,
  }) => _db.transaction(() async {
    await _db
        .update(_db.programRuns)
        .write(const ProgramRunsCompanion(isActive: Value(false)));
    await _db
        .into(_db.programRuns)
        .insert(
          ProgramRunsCompanion.insert(
            programId: programId,
            cycle: cycle,
            isActive: true,
            startedAt: at.toUtc(),
          ),
          onConflict: DoUpdate(
            (_) => ProgramRunsCompanion(
              cycle: Value(cycle),
              isActive: const Value(true),
              nextWeekNumber: const Value(null),
              nextDayId: const Value(null),
              nextSetAt: const Value(null),
            ),
          ),
        );
  });

  /// Makes [programId] the program the lifter follows, in the cycle its
  /// run was left in; a program never run starts its first cycle.
  Future<void> switchTo(String programId, {required DateTime at}) =>
      _db.transaction(() async {
        await _db
            .update(_db.programRuns)
            .write(const ProgramRunsCompanion(isActive: Value(false)));
        await _db
            .into(_db.programRuns)
            .insert(
              ProgramRunsCompanion.insert(
                programId: programId,
                cycle: 1,
                isActive: true,
                startedAt: at.toUtc(),
              ),
              onConflict: DoUpdate(
                (_) => const ProgramRunsCompanion(isActive: Value(true)),
              ),
            );
      });

  /// Every stored program: the active one first, the rest by name.
  Future<List<StoredProgram>> library() async {
    final runs = {
      for (final run in await _db.select(_db.programRuns).get())
        run.programId: run,
    };
    final count = _db.workouts.id.count();
    final counted =
        await (_db.selectOnly(_db.workouts)
              ..addColumns([_db.workouts.programId, count])
              ..where(_db.workouts.programId.isNotNull())
              ..groupBy([_db.workouts.programId]))
            .get();
    final workoutCounts = {
      for (final row in counted)
        row.read(_db.workouts.programId)!: row.read(count)!,
    };
    final programs = [
      for (final row in await _db.select(_db.programs).get())
        StoredProgram(
          program: _program(row),
          isActive: runs[row.id]?.isActive ?? false,
          cycle: runs[row.id]?.cycle,
          workoutCount: workoutCounts[row.id] ?? 0,
        ),
    ];
    return programs..sort(
      (a, b) => a.isActive != b.isActive
          ? (a.isActive ? -1 : 1)
          : a.program.name.toLowerCase().compareTo(
              b.program.name.toLowerCase(),
            ),
    );
  }

  /// Takes a program off the device with its run and the lifter's changes
  /// to its plan. The workouts trained in it stay in the log. The program
  /// the lifter follows cannot be deleted: [ProgramIsActive].
  Future<void> delete(String programId) => _db.transaction(() async {
    final run = await _run(programId);
    if (run?.isActive ?? false) throw const ProgramIsActive();
    await (_db.delete(
      _db.slotChanges,
    )..where((change) => change.programId.equals(programId))).go();
    await (_db.delete(
      _db.programRuns,
    )..where((run) => run.programId.equals(programId))).go();
    await (_db.delete(
      _db.programs,
    )..where((program) => program.id.equals(programId))).go();
  });

  /// Pauses the run of [programId] at [at], or resumes it with `null`.
  Future<void> setPaused(String programId, DateTime? at) =>
      _writeRun(programId, ProgramRunsCompanion(pausedAt: Value(at?.toUtc())));

  /// Begins the run of [programId] at [at], not paused: "Start now" on a
  /// run that was started for a later day.
  Future<void> startNow(String programId, DateTime at) => _writeRun(
    programId,
    ProgramRunsCompanion(
      startedAt: Value(at.toUtc()),
      pausedAt: const Value(null),
    ),
  );

  /// Moves the run to [cycle]; "up next" starts over with it.
  Future<void> setCycle(String programId, int cycle) => _writeRun(
    programId,
    ProgramRunsCompanion(
      cycle: Value(cycle),
      nextWeekNumber: const Value(null),
      nextDayId: const Value(null),
      nextSetAt: const Value(null),
    ),
  );

  /// Moves "up next" to the pointer's day; `null` follows the log again.
  Future<void> setPointer(String programId, RunPointer? pointer) => _writeRun(
    programId,
    ProgramRunsCompanion(
      nextWeekNumber: Value(pointer?.weekNumber),
      nextDayId: Value(pointer?.dayId),
      nextSetAt: Value(pointer?.setAt.toUtc()),
    ),
  );

  /// Replaces the days the lifter skipped on the run of [programId].
  Future<void> setSkipped(String programId, List<SkippedDay> skipped) =>
      _writeRun(
        programId,
        ProgramRunsCompanion(
          skippedDays: Value(
            jsonEncode([for (final day in skipped) day.toJson()]),
          ),
        ),
      );

  /// The cycles of [programId] that have workouts.
  Future<List<int>> loggedCycles(String programId) async {
    final query = _db.selectOnly(_db.workouts, distinct: true)
      ..addColumns([_db.workouts.cycle])
      ..where(_db.workouts.programId.equals(programId));
    return [for (final row in await query.get()) ?row.read(_db.workouts.cycle)];
  }

  /// Deletes the workouts of one cycle with everything logged in them and
  /// says how many there were.
  Future<int> deleteCycleWorkouts(String programId, int cycle) => (_db.delete(
    _db.workouts,
  )..where((w) => w.programId.equals(programId) & w.cycle.equals(cycle))).go();

  /// The workout finished last, of any program or none.
  Future<FinishedWorkout?> latestFinishedWorkout() async {
    final row =
        await (_db.select(_db.workouts)
              ..where((w) => w.completedAt.isNotNull())
              ..orderBy([(w) => OrderingTerm.desc(w.completedAt)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    final count = _db.loggedSets.id.count();
    final sets =
        await (_db.selectOnly(_db.loggedSets).join([
                innerJoin(
                  _db.workoutExercises,
                  _db.workoutExercises.id.equalsExp(
                    _db.loggedSets.workoutExerciseId,
                  ),
                ),
              ])
              ..addColumns([count])
              ..where(_db.workoutExercises.workoutId.equals(row.id)))
            .map((result) => result.read(count)!)
            .getSingle();
    return FinishedWorkout(workoutOf(row), setCount: sets);
  }

  /// Replaces the lifter's own changes to the plan of [programId].
  Future<void> replaceChanges(String programId, List<SlotChange> changes) =>
      _db.transaction(() async {
        await (_db.delete(
          _db.slotChanges,
        )..where((change) => change.programId.equals(programId))).go();
        await _db.batch(
          (batch) => batch.insertAll(_db.slotChanges, [
            for (final change in changes)
              SlotChangesCompanion.insert(
                id: _newId(),
                programId: programId,
                slotId: change.slotId,
                cycle: change.cycle,
                weekNumber: change.weekNumber,
                dayId: change.dayId,
                patch: Value(
                  change.patch == null ? null : jsonEncode(change.patch),
                ),
                changedAt: Value(change.changedAt?.toUtc()),
              ),
          ]),
        );
      });

  /// The run the lifter is on, or `null` when they follow no program.
  /// A run started for a day after [now] holds that day as `startsOn`.
  Future<ProgramRun?> activeRun({DateTime? now}) async {
    final run = await (_db.select(
      _db.programRuns,
    )..where((run) => run.isActive)).getSingleOrNull();
    if (run == null) return null;
    final program = await (_db.select(
      _db.programs,
    )..where((program) => program.id.equals(run.programId))).getSingle();
    return ProgramRun(
      program: _program(program),
      cycle: run.cycle,
      pausedAt: run.pausedAt,
      startsOn: startsOnOf(run.startedAt, now ?? DateTime.now()),
      pointer: _pointer(run),
      skipped: skippedDaysOf(jsonDecode(run.skippedDays)),
      changes: await _changes(run.programId),
    );
  }

  Future<List<SlotChange>> _changes(String programId) async {
    final rows = await (_db.select(
      _db.slotChanges,
    )..where((change) => change.programId.equals(programId))).get();
    return [for (final row in rows) _change(row)];
  }

  Future<ProgramRunRow?> _run(String programId) => (_db.select(
    _db.programRuns,
  )..where((run) => run.programId.equals(programId))).getSingleOrNull();

  Future<void> _writeRun(String programId, ProgramRunsCompanion fields) =>
      (_db.update(
        _db.programRuns,
      )..where((run) => run.programId.equals(programId))).write(fields);
}

String _document(Program program) =>
    jsonEncode(program.withExercises(const []).toJson());

Program _program(ProgramRow row) =>
    Program.fromJson(jsonDecode(row.document) as Map<String, Object?>);

RunPointer? _pointer(ProgramRunRow run) {
  final week = run.nextWeekNumber, dayId = run.nextDayId, at = run.nextSetAt;
  return week == null || dayId == null || at == null
      ? null
      : RunPointer(weekNumber: week, dayId: dayId, setAt: at);
}

SlotChange _change(SlotChangeRow row) => SlotChange(
  slotId: row.slotId,
  cycle: row.cycle,
  weekNumber: row.weekNumber,
  dayId: row.dayId,
  patch: row.patch == null
      ? null
      : jsonDecode(row.patch!) as Map<String, Object?>,
  changedAt: row.changedAt,
);
