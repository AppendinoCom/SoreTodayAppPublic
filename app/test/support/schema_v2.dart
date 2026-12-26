import 'package:drift/native.dart';
import 'package:soretoday/data/db/app_database.dart';

/// The tables of schema 2, the first one that held a lifter's real data.
const _schemaV2 = [
  'CREATE TABLE exercises (id TEXT NOT NULL PRIMARY KEY, '
      'name TEXT NOT NULL, primary_muscles TEXT NOT NULL, '
      'secondary_muscles TEXT NOT NULL, equipment TEXT NOT NULL, '
      'video_url TEXT, note TEXT, substitution_ids TEXT NOT NULL)',
  'CREATE TABLE programs (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, '
      'document TEXT NOT NULL)',
  'CREATE TABLE program_runs (program_id TEXT NOT NULL PRIMARY KEY '
      'REFERENCES programs (id), cycle INTEGER NOT NULL, '
      'is_active INTEGER NOT NULL, started_at TEXT NOT NULL, '
      'paused_at TEXT)',
  'CREATE TABLE slot_changes (id TEXT NOT NULL PRIMARY KEY, '
      'program_id TEXT NOT NULL REFERENCES programs (id), '
      'slot_id TEXT NOT NULL, cycle INTEGER NOT NULL, '
      'week_number INTEGER NOT NULL, day_id TEXT NOT NULL, patch TEXT, '
      'changed_at TEXT)',
  'CREATE TABLE workouts (id TEXT NOT NULL PRIMARY KEY, '
      'started_at TEXT NOT NULL, completed_at TEXT, program_id TEXT, '
      'cycle INTEGER, week_number INTEGER, day_id TEXT)',
  'CREATE INDEX workouts_by_run ON workouts (program_id, cycle)',
  'CREATE INDEX workouts_by_start ON workouts (started_at)',
  'CREATE TABLE workout_exercises (id TEXT NOT NULL PRIMARY KEY, '
      'workout_id TEXT NOT NULL REFERENCES workouts (id) ON DELETE CASCADE, '
      'position INTEGER NOT NULL, exercise_id TEXT NOT NULL, slot_id TEXT)',
  'CREATE INDEX workout_exercises_by_workout '
      'ON workout_exercises (workout_id)',
  'CREATE INDEX workout_exercises_by_exercise '
      'ON workout_exercises (exercise_id)',
  'CREATE TABLE logged_sets (id TEXT NOT NULL PRIMARY KEY, '
      'workout_exercise_id TEXT NOT NULL '
      'REFERENCES workout_exercises (id) ON DELETE CASCADE, '
      'type TEXT NOT NULL, set_index INTEGER NOT NULL, weight REAL, '
      'weight_text TEXT, reps INTEGER, rir REAL, '
      'rest_seconds_actual INTEGER, logged_at TEXT NOT NULL, '
      'modified_at TEXT, UNIQUE (workout_exercise_id, type, set_index))',
  'CREATE TABLE exercise_notes (id TEXT NOT NULL PRIMARY KEY, '
      'exercise_id TEXT NOT NULL, body TEXT NOT NULL, '
      'created_at TEXT NOT NULL, edited_at TEXT, program_id TEXT, '
      'cycle INTEGER, week_number INTEGER, day_id TEXT)',
  'CREATE INDEX exercise_notes_by_exercise ON exercise_notes (exercise_id)',
  'CREATE TABLE progress_resets (exercise_id TEXT NOT NULL PRIMARY KEY, '
      'reset_at TEXT NOT NULL)',
  'CREATE TABLE app_settings ("key" TEXT NOT NULL PRIMARY KEY, '
      'value TEXT NOT NULL)',
];

/// What schemas 3 to 5 added to schema 2.
const _upToSchemaV5 = [
  'ALTER TABLE program_runs ADD COLUMN next_week_number INTEGER',
  'ALTER TABLE program_runs ADD COLUMN next_day_id TEXT',
  'ALTER TABLE program_runs ADD COLUMN next_set_at TEXT',
  'ALTER TABLE exercises ADD COLUMN input_mode TEXT',
  'ALTER TABLE exercises ADD COLUMN is_custom INTEGER NOT NULL DEFAULT 0 '
      'CHECK (is_custom IN (0, 1))',
  'ALTER TABLE exercises ADD COLUMN is_archived INTEGER NOT NULL DEFAULT 0 '
      'CHECK (is_archived IN (0, 1))',
];

/// What schemas 6 to 8 added to schema 5.
const _upToSchemaV8 = [
  'ALTER TABLE workout_exercises ADD COLUMN skipped INTEGER NOT NULL '
      'DEFAULT 0 CHECK (skipped IN (0, 1))',
  'ALTER TABLE workout_exercises ADD COLUMN extra_sets TEXT',
  'ALTER TABLE logged_sets ADD COLUMN seconds INTEGER',
  "ALTER TABLE exercises ADD COLUMN source TEXT NOT NULL DEFAULT 'program'",
  'ALTER TABLE exercises ADD COLUMN library_id TEXT',
  "ALTER TABLE exercises ADD COLUMN instructions TEXT NOT NULL DEFAULT '[]'",
  'ALTER TABLE programs ADD COLUMN original TEXT',
];

/// What schemas 9 and 10 added to schema 8: routines, plans of workouts,
/// gyms.
const _upToSchemaV10 = [
  'CREATE TABLE routines (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, '
      'document TEXT NOT NULL, sort_order INTEGER NOT NULL, '
      'created_at TEXT NOT NULL, updated_at TEXT NOT NULL)',
  'ALTER TABLE workouts ADD COLUMN plan TEXT',
  'ALTER TABLE workouts ADD COLUMN routine_id TEXT',
  'ALTER TABLE workouts ADD COLUMN name TEXT',
  'CREATE TABLE gyms (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, '
      'equipment TEXT NOT NULL, position INTEGER NOT NULL, note TEXT)',
];

/// An in-memory database as schema 2 left it, filled by [rows]; opening it
/// runs every migration since.
AppDatabase databaseOfSchema2({List<String> rows = const []}) => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      for (final statement in [..._schemaV2, ...rows]) {
        raw.execute(statement);
      }
      raw.execute('PRAGMA user_version = 2');
    },
  ),
);

/// An in-memory database as schema 5 left it, the first one with the
/// lifter's own exercises, filled by [rows]; opening it runs every
/// migration since.
AppDatabase databaseOfSchema5({List<String> rows = const []}) => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      for (final statement in [..._schemaV2, ..._upToSchemaV5, ...rows]) {
        raw.execute(statement);
      }
      raw.execute('PRAGMA user_version = 5');
    },
  ),
);

/// An in-memory database as schema 8 left it, the last one before routines
/// and workouts with a plan of their own, filled by [rows]; opening it
/// runs every migration since.
AppDatabase databaseOfSchema8({List<String> rows = const []}) => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      for (final statement in [
        ..._schemaV2,
        ..._upToSchemaV5,
        ..._upToSchemaV8,
        ...rows,
      ]) {
        raw.execute(statement);
      }
      raw.execute('PRAGMA user_version = 8');
    },
  ),
);

/// An in-memory database as schema 10 left it, the last one before the
/// week plan and weigh-ins, filled by [rows]; opening it runs every
/// migration since.
AppDatabase databaseOfSchema10({List<String> rows = const []}) => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      for (final statement in [
        ..._schemaV2,
        ..._upToSchemaV5,
        ..._upToSchemaV8,
        ..._upToSchemaV10,
        ...rows,
      ]) {
        raw.execute(statement);
      }
      raw.execute('PRAGMA user_version = 10');
    },
  ),
);

/// What schema 11 added to schema 10: the standing week, moved days and
/// weigh-ins.
const _upToSchemaV11 = [
  'CREATE TABLE week_plan_days (weekday INTEGER NOT NULL PRIMARY KEY, '
      'routine_id TEXT NOT NULL)',
  'CREATE TABLE day_moves (id TEXT NOT NULL PRIMARY KEY, '
      'from_day TEXT NOT NULL, to_day TEXT NOT NULL, moved_at TEXT NOT NULL)',
  'CREATE TABLE body_weights (id TEXT NOT NULL PRIMARY KEY, '
      'day TEXT NOT NULL UNIQUE, kilograms REAL NOT NULL)',
];

/// An in-memory database as schema 11 left it, the last one before the
/// account sync, filled by [rows]; opening it runs every migration since.
AppDatabase databaseOfSchema11({List<String> rows = const []}) => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      for (final statement in [
        ..._schemaV2,
        ..._upToSchemaV5,
        ..._upToSchemaV8,
        ..._upToSchemaV10,
        ..._upToSchemaV11,
        ...rows,
      ]) {
        raw.execute(statement);
      }
      raw.execute('PRAGMA user_version = 11');
    },
  ),
);
