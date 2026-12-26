import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/model/exercise.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/model/slot.dart';
import '../sync/change_triggers.dart';
import 'body_tables.dart';
import 'coach_tables.dart';
import 'converters.dart';
import 'gym_catalogue_migration.dart';
import 'health_sync_migration.dart';
import 'own_exercises_migration.dart';
import 'photo_tables.dart';
import 'route_tables.dart';
import 'sync_tables.dart';
import 'tables.dart';
import 'week_tables.dart';
import 'wellness_sync_migration.dart';
import 'wellness_tables.dart';

part 'app_database.g.dart';

/// The app's own SQLite database: the source of truth for a lifter's data,
/// usable without an account or a connection.
@DriftDatabase(
  tables: [
    Exercises,
    Programs,
    ProgramRuns,
    SlotChanges,
    Routines,
    RoutineFolders,
    Workouts,
    WorkoutExercises,
    LoggedSets,
    ExerciseNotes,
    ProgressResets,
    AppSettings,
    Gyms,
    WeekPlanDays,
    DayMoves,
    PlannedSessions,
    DayNotes,
    BodyWeights,
    BodyMeasurements,
    ProgressPhotos,
    ExercisePhotos,
    HealthRecords,
    HealthBodySamples,
    CardioRoutes,
    SyncOutbox,
    SyncAccounts,
    SyncParked,
    SyncPauses,
    WellnessDays,
    WellnessCheckIns,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The database file in the app's documents folder.
  AppDatabase.onDevice() : super(driftDatabase(name: 'soretoday'));

  @override
  int get schemaVersion => 38;

  /// The tables, and the triggers that log changes for the account sync.
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    ...super.allSchemaEntities,
    ...changeTriggers,
  ];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(appSettings);
      if (from < 4) {
        await migrator.addColumn(programRuns, programRuns.nextWeekNumber);
        await migrator.addColumn(programRuns, programRuns.nextDayId);
        await migrator.addColumn(programRuns, programRuns.nextSetAt);
      }
      if (from < 5) {
        await migrator.addColumn(exercises, exercises.inputMode);
        await migrator.addColumn(exercises, exercises.isCustom);
        await migrator.addColumn(exercises, exercises.isArchived);
      }
      if (from < 6) {
        await migrator.addColumn(workoutExercises, workoutExercises.skipped);
        await migrator.addColumn(workoutExercises, workoutExercises.extraSets);
        await migrator.addColumn(loggedSets, loggedSets.seconds);
      }
      if (from < 7) {
        await migrator.addColumn(exercises, exercises.source);
        await migrator.addColumn(exercises, exercises.libraryId);
        await migrator.addColumn(exercises, exercises.instructions);
        await customStatement(
          "UPDATE exercises SET source = 'own' WHERE is_custom",
        );
      }
      if (from < 8) {
        // Every program so far was imported and never edited.
        await migrator.addColumn(programs, programs.original);
        await customStatement('UPDATE programs SET original = document');
      }
      if (from < 9) {
        await migrator.createTable(routines);
        await migrator.addColumn(workouts, workouts.plan);
        await migrator.addColumn(workouts, workouts.routineId);
        await migrator.addColumn(workouts, workouts.name);
      }
      if (from < 10) await migrator.createTable(gyms);
      if (from < 11) {
        await migrator.createTable(weekPlanDays);
        await migrator.createTable(dayMoves);
        await migrator.createTable(bodyWeights);
      }
      if (from < 12) await migrator.addColumn(loggedSets, loggedSets.meters);
      if (from < 13) {
        // Sync bookkeeping in tables of its own; no table is rebuilt.
        // Changes made before this were never sent: the first sign-in
        // sends everything.
        await migrator.createTable(syncOutbox);
        await migrator.createTable(syncAccounts);
        await migrator.createTable(syncParked);
        await migrator.createTable(syncPauses);
        for (final trigger in changeTriggers) {
          // Tables of later schemas get theirs with their table.
          if (_laterTables.any(trigger.entityName.startsWith)) continue;
          await migrator.create(trigger);
        }
      }
      if (from < 14) {
        // A gyms table made by the step to 10 already has the column.
        if (from >= 10) await migrator.addColumn(gyms, gyms.weights);
        await migrateGymsToCatalogue(this, logged: from >= 13);
      }
      // Step 15 (the training profile) changed no table: it lives in the
      // settings.
      if (from < 16) await migrator.addColumn(loggedSets, loggedSets.cardio);
      if (from < 17) {
        // Body measurements (synced), progress photos and the health store
        // log (device only).
        await migrator.createTable(bodyMeasurements);
        await migrator.createTable(progressPhotos);
        await migrator.createTable(healthRecords);
        for (final trigger in changeTriggers) {
          if (trigger.entityName.startsWith('sync_body_measurements_')) {
            await migrator.create(trigger);
          }
        }
      }
      if (from < 18) {
        // The lifter's own exercise order for one workout.
        await migrator.addColumn(workouts, workouts.exerciseOrder);
      }
      if (from < 19) {
        // Routine folders (synced) and the folder a routine is filed in.
        await migrator.createTable(routineFolders);
        // A routines table made by the step to 9 already has the column.
        if (from >= 9) await migrator.addColumn(routines, routines.folderId);
        for (final trigger in changeTriggers) {
          if (trigger.entityName.startsWith('sync_routine_folders_')) {
            await migrator.create(trigger);
          }
        }
      }
      if (from < 20) {
        // GPS routes of outdoor cardio (device only, no sync triggers).
        await migrator.createTable(cardioRoutes);
      }
      if (from < 21) {
        // When an exercise was completed with planned sets left undone.
        await migrator.addColumn(
          workoutExercises,
          workoutExercises.completedAt,
        );
      }
      if (from < 22) {
        // Sets the lifter took out of one workout.
        await migrator.addColumn(
          workoutExercises,
          workoutExercises.removedSets,
        );
      }
      if (from < 23) {
        // The holistic week plan's items (synced).
        await migrator.createTable(plannedSessions);
        for (final trigger in changeTriggers) {
          if (trigger.entityName.startsWith('sync_planned_sessions_')) {
            await migrator.create(trigger);
          }
        }
      }
      if (from < 24) {
        // The health store an imported workout came from.
        await migrator.addColumn(workouts, workouts.importedFrom);
      }
      if (from < 25) {
        // The lifter's order of an exercise's notes. Old notes stay
        // unplaced and keep their order, newest first, with nothing to
        // send.
        await migrator.addColumn(exerciseNotes, exerciseNotes.sortOrder);
      }
      if (from < 26) {
        // Body samples read from the health store; device only.
        await migrator.createTable(healthBodySamples);
      }
      if (from < 27) {
        // Changes to a program day's exercises for one workout only.
        await migrator.addColumn(workouts, workouts.slotPatches);
      }
      if (from < 28) {
        // What the health store said about each day's sleep and signals.
        await migrator.createTable(wellnessDays);
      }
      if (from < 29) {
        // The morning check-ins, apart from the health store's days.
        await migrator.createTable(wellnessCheckIns);
      }
      if (from < 30) await syncWellness(this, migrator);
      if (from < 31) {
        // The Readiness mark of a workout; old workouts are ordinary.
        await migrator.addColumn(workouts, workouts.readiness);
      }
      if (from < 32) {
        // A coach's notes for the lifter's days (synced; the coach writes).
        await migrator.createTable(dayNotes);
        for (final trigger in changeTriggers) {
          if (trigger.entityName.startsWith('sync_day_notes_')) {
            await migrator.create(trigger);
          }
        }
      }
      if (from < 33) {
        // The lifter's note on a whole workout (synced).
        await migrator.addColumn(workouts, workouts.note);
      }
      if (from < 34) {
        // A workout can be paused; its time leaves the pauses out (synced).
        await migrator.addColumn(workouts, workouts.pausedSeconds);
        await migrator.addColumn(workouts, workouts.pausedAt);
      }
      if (from < 35) {
        // Days of a program run the lifter skipped (synced); none so far.
        await migrator.addColumn(programRuns, programRuns.skippedDays);
      }
      if (from < 36) await askForHealthSync(this, migrator, from: from);
      if (from < 37) {
        // The lifter's photos of their own exercises (this device only).
        await migrator.createTable(exercisePhotos);
      }
      if (from < 38) await ownWorkoutExercises(this, logged: from >= 13);
    },
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

/// Trigger name prefixes of synced tables added after schema 13, whose
/// triggers come with their own step.
const _laterTables = [
  'sync_body_measurements_',
  'sync_routine_folders_',
  'sync_planned_sessions_',
  'sync_day_notes_',
  ...wellnessTriggerPrefixes,
];
