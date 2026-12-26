import 'package:drift/native.dart';
import 'package:soretoday/data/db/app_database.dart';

/// The tables of schema 11 as the app created them, for testing the
/// upgrade to schema 12 (distances on logged sets).
const _schemaV11 = [
  'CREATE TABLE "exercises" ("id" TEXT NOT NULL, "name" TEXT NOT '
      'NULL, "primary_muscles" TEXT NOT NULL, "secondary_muscles" TEXT '
      'NOT NULL, "equipment" TEXT NOT NULL, "video_url" TEXT NULL, '
      '"note" TEXT NULL, "substitution_ids" TEXT NOT NULL, "input_mode" '
      'TEXT NULL, "is_custom" INTEGER NOT NULL DEFAULT 0 CHECK '
      '("is_custom" IN (0, 1)), "is_archived" INTEGER NOT NULL DEFAULT 0 '
      'CHECK ("is_archived" IN (0, 1)), "source" TEXT NOT NULL DEFAULT '
      '\'program\', "library_id" TEXT NULL, "instructions" TEXT NOT NULL '
      'DEFAULT \'[]\', PRIMARY KEY ("id"))',
  'CREATE TABLE "programs" ("id" TEXT NOT NULL, "name" TEXT NOT '
      'NULL, "document" TEXT NOT NULL, "original" TEXT NULL, PRIMARY KEY '
      '("id"))',
  'CREATE TABLE "program_runs" ("program_id" TEXT NOT NULL '
      'REFERENCES programs (id), "cycle" INTEGER NOT NULL, "is_active" '
      'INTEGER NOT NULL CHECK ("is_active" IN (0, 1)), "started_at" TEXT '
      'NOT NULL, "paused_at" TEXT NULL, "next_week_number" INTEGER NULL, '
      '"next_day_id" TEXT NULL, "next_set_at" TEXT NULL, PRIMARY KEY '
      '("program_id"))',
  'CREATE TABLE "slot_changes" ("id" TEXT NOT NULL, "program_id" '
      'TEXT NOT NULL REFERENCES programs (id), "slot_id" TEXT NOT NULL, '
      '"cycle" INTEGER NOT NULL, "week_number" INTEGER NOT NULL, '
      '"day_id" TEXT NOT NULL, "patch" TEXT NULL, "changed_at" TEXT '
      'NULL, PRIMARY KEY ("id"))',
  'CREATE TABLE "routines" ("id" TEXT NOT NULL, "name" TEXT NOT '
      'NULL, "document" TEXT NOT NULL, "sort_order" INTEGER NOT NULL, '
      '"created_at" TEXT NOT NULL, "updated_at" TEXT NOT NULL, PRIMARY '
      'KEY ("id"))',
  'CREATE TABLE "workouts" ("id" TEXT NOT NULL, "started_at" TEXT '
      'NOT NULL, "completed_at" TEXT NULL, "program_id" TEXT NULL, '
      '"cycle" INTEGER NULL, "week_number" INTEGER NULL, "day_id" TEXT '
      'NULL, "plan" TEXT NULL, "routine_id" TEXT NULL, "name" TEXT NULL, '
      'PRIMARY KEY ("id"))',
  'CREATE TABLE "workout_exercises" ("id" TEXT NOT NULL, '
      '"workout_id" TEXT NOT NULL REFERENCES workouts (id) ON DELETE '
      'CASCADE, "position" INTEGER NOT NULL, "exercise_id" TEXT NOT '
      'NULL, "slot_id" TEXT NULL, "skipped" INTEGER NOT NULL DEFAULT 0 '
      'CHECK ("skipped" IN (0, 1)), "extra_sets" TEXT NULL, PRIMARY KEY '
      '("id"))',
  'CREATE TABLE "logged_sets" ("id" TEXT NOT NULL, '
      '"workout_exercise_id" TEXT NOT NULL REFERENCES workout_exercises '
      '(id) ON DELETE CASCADE, "type" TEXT NOT NULL, "set_index" INTEGER '
      'NOT NULL, "weight" REAL NULL, "weight_text" TEXT NULL, "reps" '
      'INTEGER NULL, "seconds" INTEGER NULL, "rir" REAL NULL, '
      '"rest_seconds_actual" INTEGER NULL, "logged_at" TEXT NOT NULL, '
      '"modified_at" TEXT NULL, PRIMARY KEY ("id"), UNIQUE '
      '("workout_exercise_id", "type", "set_index"))',
  'CREATE TABLE "exercise_notes" ("id" TEXT NOT NULL, "exercise_id" '
      'TEXT NOT NULL, "body" TEXT NOT NULL, "created_at" TEXT NOT NULL, '
      '"edited_at" TEXT NULL, "program_id" TEXT NULL, "cycle" INTEGER '
      'NULL, "week_number" INTEGER NULL, "day_id" TEXT NULL, PRIMARY KEY '
      '("id"))',
  'CREATE TABLE "progress_resets" ("exercise_id" TEXT NOT NULL, '
      '"reset_at" TEXT NOT NULL, PRIMARY KEY ("exercise_id"))',
  'CREATE TABLE "app_settings" ("key" TEXT NOT NULL, "value" TEXT '
      'NOT NULL, PRIMARY KEY ("key"))',
  'CREATE TABLE "gyms" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, '
      '"equipment" TEXT NOT NULL, "position" INTEGER NOT NULL, "note" '
      'TEXT NULL, PRIMARY KEY ("id"))',
  'CREATE TABLE "week_plan_days" ("weekday" INTEGER NOT NULL, '
      '"routine_id" TEXT NOT NULL, PRIMARY KEY ("weekday"))',
  'CREATE TABLE "day_moves" ("id" TEXT NOT NULL, "from_day" TEXT NOT '
      'NULL, "to_day" TEXT NOT NULL, "moved_at" TEXT NOT NULL, PRIMARY '
      'KEY ("id"))',
  'CREATE TABLE "body_weights" ("id" TEXT NOT NULL, "day" TEXT NOT '
      'NULL UNIQUE, "kilograms" REAL NOT NULL, PRIMARY KEY ("id"))',
  'CREATE INDEX workouts_by_run ON workouts (program_id, cycle)',
  'CREATE INDEX workouts_by_start ON workouts (started_at)',
  'CREATE INDEX workout_exercises_by_workout ON workout_exercises '
      '(workout_id)',
  'CREATE INDEX workout_exercises_by_exercise ON workout_exercises '
      '(exercise_id)',
  'CREATE INDEX exercise_notes_by_exercise ON exercise_notes '
      '(exercise_id)',
];

/// An in-memory database at schema 11 holding [rows].
AppDatabase databaseOfSchema11({List<String> rows = const []}) => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      for (final statement in [..._schemaV11, ...rows]) {
        raw.execute(statement);
      }
      raw.execute('PRAGMA user_version = 11');
    },
  ),
);
