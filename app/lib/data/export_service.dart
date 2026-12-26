import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cardio/gps/gps_prefs.dart';
import '../domain/export/app_backup.dart';
import '../domain/export/auto_backup.dart';
import '../domain/export/backup_codec.dart';
import '../domain/export/route_backup.dart';
import '../domain/library/library_seed.dart';
import '../domain/model/exercise.dart';
import '../domain/model/program.dart';
import '../domain/model/slot_change.dart';
import '../domain/model/workout.dart';
import '../domain/run/program_run.dart';
import '../domain/run/skipped_day.dart';
import '../domain/sync/health_sync.dart';
import '../domain/sync/sync_collection.dart';
import '../domain/week_plan/calendar_day.dart';
import '../domain/week_plan/week_plan.dart';
import 'backup_health.dart';
import 'body_measurement_repository.dart';
import 'body_weight_repository.dart';
import 'cardio_route_repository.dart';
import 'db/app_database.dart';
import 'exercise_library_service.dart';
import 'exercise_repository.dart';
import 'gym_providers.dart';
import 'gym_repository.dart';
import 'planned_session_repository.dart';
import 'program_repository.dart';
import 'providers.dart';
import 'routine_providers.dart';
import 'routine_folder_repository.dart';
import 'routine_repository.dart';
import 'settings_repository.dart';
import 'week_plan_repository.dart';
import 'wellness/check_in_repository.dart';
import 'wellness/wellness_repository.dart';
import 'workout_repository.dart';
import 'workout_rows.dart';

final exportServiceProvider = Provider(
  (ref) => ExportService(
    ref.watch(databaseProvider),
    ref.watch(exerciseRepositoryProvider),
    ref.watch(programRepositoryProvider),
    ref.watch(workoutRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(routineRepositoryProvider),
    ref.watch(gymRepositoryProvider),
  ),
);

/// Takes everything the database holds out as one [AppBackup] and puts a
/// backup back in.
class ExportService {
  ExportService(
    this._db,
    this._exercises,
    this._programs,
    this._workouts,
    this._settings,
    this._routines,
    this._gyms, {
    WeekPlanRepository? weekPlans,
    BodyWeightRepository? bodyWeights,
    BodyMeasurementRepository? measurements,
  }) : _weekPlans = weekPlans ?? WeekPlanRepository(_db),
       _bodyWeights = bodyWeights ?? BodyWeightRepository(_db),
       _measurements = measurements ?? BodyMeasurementRepository(_db),
       _routes = CardioRouteRepository(_db);

  final AppDatabase _db;
  final ExerciseRepository _exercises;
  final ProgramRepository _programs;
  final WorkoutRepository _workouts;
  final SettingsRepository _settings;
  final RoutineRepository _routines;
  final GymRepository _gyms;
  final WeekPlanRepository _weekPlans;
  final BodyWeightRepository _bodyWeights;
  final BodyMeasurementRepository _measurements;
  final CardioRouteRepository _routes;

  /// Everything the lifter has, as of [at]. Of the bundled library only
  /// the exercises the lifter changed are in it; the rest comes with the
  /// app.
  ///
  /// GPS routes are in it only when the lifter asked for them (Settings →
  /// GPS routes); otherwise only their summaries on the sets.
  ///
  /// Without [health] the wellness days, the check-ins, the scores made
  /// from them, every heart rate and the workouts and weigh-ins read from
  /// the health store are left out: the automatic backup may go to iCloud
  /// Drive, where App Review Guideline 5.1.3 allows no health data.
  Future<AppBackup> snapshot({required DateTime at, bool health = true}) =>
      _db.transaction(
        () async => _snapshot(at, {...await _settings.all()}, health: health),
      );

  Future<AppBackup> _snapshot(
    DateTime at,
    Map<String, Object?> settings, {
    required bool health,
  }) async => AppBackup(
    exportedAt: at.toUtc(),
    // Access to the automatic backup's folder is this phone's alone.
    settings: settings
      ..remove(libraryVersionKey)
      ..removeWhere(
        (key, _) =>
            isDeviceSetting(key) ||
            (!health && isHealthRow(SyncCollection.settings, key)),
      ),
    exercises: [
      for (final exercise in (await _exercises.all()).values)
        if (exercise.source != ExerciseSource.library ||
            isChangedLibraryExercise(exercise))
          exercise,
    ],
    programs: await _programBackups(),
    routines: [
      for (final stored in await _routines.all())
        RoutineBackup(
          routine: stored.routine,
          createdAt: stored.createdAt,
          updatedAt: stored.updatedAt,
          folderId: stored.folderId,
        ),
    ],
    routineFolders: await RoutineFolderRepository(_db).folders(),
    workouts: await _allWorkouts(health: health),
    notes: await _allNotes(),
    progressResets: {
      for (final row in await _db.select(_db.progressResets).get())
        row.exerciseId: row.resetAt,
    },
    gyms: await _gyms.all(),
    weekPlan: await _weekPlans.plan(),
    dayMoves: currentMoves(await _weekPlans.moves(), CalendarDay.of(at)),
    weighIns: [
      for (final weighIn in await _bodyWeights.all())
        if (health || !weighIn.isFromHealth) weighIn,
    ],
    plannedSessions: [
      for (final row in await PlannedSessionRepository(_db).allRows())
        PlannedSessionBackup(
          id: row.id,
          day: row.day,
          kind: row.kind,
          order: row.sortOrder,
          document: _object(row.document),
          createdAt: row.createdAt,
          updatedAt: row.updatedAt,
        ),
    ],
    measurements: await _measurements.all(),
    wellnessDays: health ? await WellnessRepository(_db).all() : const [],
    wellnessCheckIns: health ? await CheckInRepository(_db).all() : const [],
    routes: GpsPrefs.fromJson(settings[GpsPrefs.key]).routesInBackup
        ? [
            for (final stored in await _routes.all())
              RouteBackup(
                workoutId: stored.workoutId,
                exerciseId: stored.exerciseId,
                recordedAt: stored.recordedAt,
                route: stored.route,
              ),
          ]
        : const [],
  );

  /// Writes the backup of this moment into [directory] and returns the file.
  Future<File> writeBackupFile(
    Directory directory, {
    required DateTime at,
  }) async {
    final backup = await snapshot(at: at);
    final file = File('${directory.path}/${backupFileName(at)}');
    return file.writeAsString(encodeBackup(backup), flush: true);
  }

  /// Puts [backup] into the database next to what is already there: what
  /// the backup also has is overwritten by it, the rest stays. Restoring
  /// the same backup again changes nothing.
  Future<void> restore(AppBackup backup) => _db.transaction(() async {
    await _exercises.restoreAll(backup.exercises);
    if (backup.programs.any((program) => program.run?.isActive ?? false)) {
      await _db
          .update(_db.programRuns)
          .write(const ProgramRunsCompanion(isActive: Value(false)));
    }
    for (final entry in backup.programs) {
      await _programs.restore(entry.program, original: entry.original);
      await _programs.replaceChanges(entry.program.id, entry.changes);
      final run = entry.run;
      if (run != null) await _saveRun(entry.program.id, run);
    }
    await RoutineFolderRepository(_db)
        .restoreAll(backup.routineFolders, at: backup.exportedAt);
    await _routines.restoreAll([
      for (final entry in backup.routines)
        StoredRoutine(
          routine: entry.routine,
          createdAt: entry.createdAt,
          updatedAt: entry.updatedAt,
          folderId: entry.folderId,
        ),
    ]);
    final kept = await KeptWorkoutHealth.of(_db);
    await _workouts.saveAll(backup.workouts);
    await kept.putBack(backup.workouts);
    await _exercises.saveNotes(backup.notes);
    await _exercises.saveProgressResets(backup.progressResets);
    await _gyms.restoreAll(backup.gyms);
    await _weekPlans.restore(backup.weekPlan, backup.dayMoves);
    await _bodyWeights.restoreAll(backup.weighIns);
    await PlannedSessionRepository(_db).restoreAll([
      for (final item in backup.plannedSessions)
        PlannedSessionRow(
          id: item.id,
          day: item.day,
          kind: item.kind,
          sortOrder: item.order,
          document: jsonEncode(item.document),
          createdAt: item.createdAt,
          updatedAt: item.updatedAt,
        ),
    ]);
    await _measurements.saveAll(backup.measurements);
    await WellnessRepository(_db)
        .restoreAll(backup.wellnessDays, backup.exportedAt);
    await CheckInRepository(_db).restoreAll(backup.wellnessCheckIns);
    await _routes.restore([
      for (final entry in backup.routes)
        StoredRoute(
          workoutId: entry.workoutId,
          exerciseId: entry.exerciseId,
          recordedAt: entry.recordedAt,
          route: entry.route,
        ),
    ]);
    for (final setting in backup.settings.entries) {
      // Which library this database holds is not the backup's to say.
      if (setting.key == libraryVersionKey) continue;
      if (isDeviceSetting(setting.key)) continue;
      await _settings.put(setting.key, setting.value);
    }
  });

  Future<void> _saveRun(String programId, RunState run) => _db
      .into(_db.programRuns)
      .insertOnConflictUpdate(
        ProgramRunsCompanion.insert(
          programId: programId,
          cycle: run.cycle,
          isActive: run.isActive,
          startedAt: run.startedAt.toUtc(),
          pausedAt: Value(run.pausedAt?.toUtc()),
          nextWeekNumber: Value(run.pointer?.weekNumber),
          nextDayId: Value(run.pointer?.dayId),
          nextSetAt: Value(run.pointer?.setAt.toUtc()),
          skippedDays: Value(
            jsonEncode([for (final day in run.skipped) day.toJson()]),
          ),
        ),
      );

  Future<List<ProgramBackup>> _programBackups() async {
    final runs = {
      for (final row in await _db.select(_db.programRuns).get())
        row.programId: row,
    };
    final changes = (await _db.select(_db.slotChanges).get()).groupListsBy(
      (row) => row.programId,
    );
    return [
      for (final row in await _db.select(_db.programs).get())
        ProgramBackup(
          program: _programOf(row.document)!,
          original: _programOf(row.original),
          hasOriginal: row.original != null,
          run: _runState(runs[row.id]),
          changes: [
            for (final change in changes[row.id] ?? const <SlotChangeRow>[])
              _change(change),
          ],
        ),
    ];
  }

  /// Every workout with its exercises and sets, oldest first, read in
  /// three queries however long the log is; without [scores], the
  /// Readiness marks come without the score behind them.
  Future<List<Workout>> _allWorkouts({required bool health}) async {
    final leftOut = health ? const <String>{} : await workoutsFromHealth(_db);
    final sets = (await _db.select(_db.loggedSets).get()).groupListsBy(
      (row) => row.workoutExerciseId,
    );
    final exercises =
        (await (_db.select(
                  _db.workoutExercises,
                )..orderBy([(exercise) => OrderingTerm.asc(exercise.position)]))
                .get())
            .groupListsBy((row) => row.workoutId);
    final workouts = _db.select(_db.workouts)
      ..orderBy([
        (workout) => OrderingTerm.asc(workout.startedAt),
        (workout) => OrderingTerm.asc(workout.id),
      ]);
    return [
      for (final row in await workouts.get())
        if (!leftOut.contains(row.id))
          workoutOf(health ? row : workoutWithoutScore(row), [
            for (final exercise
                in exercises[row.id] ?? const <WorkoutExerciseRow>[])
              workoutExerciseOf(
                exercise,
                _sorted([
                  for (final set in sets[exercise.id] ?? const <LoggedSetRow>[])
                    health ? set : setWithoutHeart(set),
                ]),
              ),
          ]),
    ];
  }

  Future<List<ExerciseNote>> _allNotes() async {
    final notes = _db.select(_db.exerciseNotes)
      ..orderBy([
        (note) => OrderingTerm.asc(note.createdAt),
        (note) => OrderingTerm.asc(note.id),
      ]);
    return [for (final row in await notes.get()) _note(row)];
  }
}

/// Sets in the order of a workout sheet: by kind, then by position.
List<LoggedSet> _sorted(List<LoggedSetRow> rows) =>
    [for (final row in rows) loggedSetOf(row)].sortedByCompare(
      (set) => (set.type.index, set.index),
      (a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2),
    );

Program? _programOf(String? document) => document == null
    ? null
    : Program.fromJson(jsonDecode(document) as Map<String, Object?>);

RunState? _runState(ProgramRunRow? row) => row == null
    ? null
    : RunState(
        cycle: row.cycle,
        isActive: row.isActive,
        startedAt: row.startedAt,
        pausedAt: row.pausedAt,
        pointer: _pointer(row),
        skipped: skippedDaysOf(jsonDecode(row.skippedDays)),
      );

RunPointer? _pointer(ProgramRunRow row) {
  final week = row.nextWeekNumber, dayId = row.nextDayId, at = row.nextSetAt;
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

ExerciseNote _note(ExerciseNoteRow row) => ExerciseNote(
  exerciseId: row.exerciseId,
  text: row.body,
  createdAt: row.createdAt,
  editedAt: row.editedAt,
  position: row.programId == null
      ? null
      : ProgramPosition(
          programId: row.programId!,
          cycle: row.cycle!,
          weekNumber: row.weekNumber!,
          dayId: row.dayId!,
        ),
  sortOrder: row.sortOrder,
);

Map<String, Object?> _object(String json) => switch (jsonDecode(json)) {
  final Map<String, Object?> object => object,
  _ => const {},
};
