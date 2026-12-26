CREATE TABLE "exercises" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "primary_muscles" TEXT NOT NULL, "secondary_muscles" TEXT NOT NULL, "equipment" TEXT NOT NULL, "video_url" TEXT NULL, "note" TEXT NULL, "substitution_ids" TEXT NOT NULL, "input_mode" TEXT NULL, "is_custom" INTEGER NOT NULL DEFAULT 0 CHECK ("is_custom" IN (0, 1)), "is_archived" INTEGER NOT NULL DEFAULT 0 CHECK ("is_archived" IN (0, 1)), "source" TEXT NOT NULL DEFAULT 'program', "library_id" TEXT NULL, "instructions" TEXT NOT NULL DEFAULT '[]', PRIMARY KEY ("id"))
;;
CREATE TABLE "programs" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "document" TEXT NOT NULL, "original" TEXT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "program_runs" ("program_id" TEXT NOT NULL REFERENCES programs (id), "cycle" INTEGER NOT NULL, "is_active" INTEGER NOT NULL CHECK ("is_active" IN (0, 1)), "started_at" TEXT NOT NULL, "paused_at" TEXT NULL, "next_week_number" INTEGER NULL, "next_day_id" TEXT NULL, "next_set_at" TEXT NULL, PRIMARY KEY ("program_id"))
;;
CREATE TABLE "slot_changes" ("id" TEXT NOT NULL, "program_id" TEXT NOT NULL REFERENCES programs (id), "slot_id" TEXT NOT NULL, "cycle" INTEGER NOT NULL, "week_number" INTEGER NOT NULL, "day_id" TEXT NOT NULL, "patch" TEXT NULL, "changed_at" TEXT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "routines" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "document" TEXT NOT NULL, "sort_order" INTEGER NOT NULL, "created_at" TEXT NOT NULL, "updated_at" TEXT NOT NULL, "folder_id" TEXT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "routine_folders" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "sort_order" INTEGER NOT NULL, "created_at" TEXT NOT NULL, "updated_at" TEXT NOT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "workouts" ("id" TEXT NOT NULL, "started_at" TEXT NOT NULL, "completed_at" TEXT NULL, "program_id" TEXT NULL, "cycle" INTEGER NULL, "week_number" INTEGER NULL, "day_id" TEXT NULL, "plan" TEXT NULL, "routine_id" TEXT NULL, "name" TEXT NULL, "exercise_order" TEXT NULL, "slot_patches" TEXT NULL, "imported_from" TEXT NULL, "readiness" TEXT NULL, "note" TEXT NULL, "paused_seconds" INTEGER NOT NULL DEFAULT 0, "paused_at" TEXT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "workout_exercises" ("id" TEXT NOT NULL, "workout_id" TEXT NOT NULL REFERENCES workouts (id) ON DELETE CASCADE, "position" INTEGER NOT NULL, "exercise_id" TEXT NOT NULL, "slot_id" TEXT NULL, "skipped" INTEGER NOT NULL DEFAULT 0 CHECK ("skipped" IN (0, 1)), "extra_sets" TEXT NULL, "removed_sets" TEXT NULL, "completed_at" TEXT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "logged_sets" ("id" TEXT NOT NULL, "workout_exercise_id" TEXT NOT NULL REFERENCES workout_exercises (id) ON DELETE CASCADE, "type" TEXT NOT NULL, "set_index" INTEGER NOT NULL, "weight" REAL NULL, "weight_text" TEXT NULL, "reps" INTEGER NULL, "seconds" INTEGER NULL, "rir" REAL NULL, "rest_seconds_actual" INTEGER NULL, "logged_at" TEXT NOT NULL, "modified_at" TEXT NULL, "meters" REAL NULL, "cardio" TEXT NULL, PRIMARY KEY ("id"), UNIQUE ("workout_exercise_id", "type", "set_index"))
;;
CREATE TABLE "exercise_notes" ("id" TEXT NOT NULL, "exercise_id" TEXT NOT NULL, "body" TEXT NOT NULL, "created_at" TEXT NOT NULL, "edited_at" TEXT NULL, "program_id" TEXT NULL, "cycle" INTEGER NULL, "week_number" INTEGER NULL, "day_id" TEXT NULL, "sort_order" INTEGER NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "progress_resets" ("exercise_id" TEXT NOT NULL, "reset_at" TEXT NOT NULL, PRIMARY KEY ("exercise_id"))
;;
CREATE TABLE "app_settings" ("key" TEXT NOT NULL, "value" TEXT NOT NULL, PRIMARY KEY ("key"))
;;
CREATE TABLE "gyms" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "equipment" TEXT NOT NULL, "position" INTEGER NOT NULL, "note" TEXT NULL, "weights" TEXT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "week_plan_days" ("weekday" INTEGER NOT NULL, "routine_id" TEXT NOT NULL, PRIMARY KEY ("weekday"))
;;
CREATE TABLE "day_moves" ("id" TEXT NOT NULL, "from_day" TEXT NOT NULL, "to_day" TEXT NOT NULL, "moved_at" TEXT NOT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "planned_sessions" ("id" TEXT NOT NULL, "day" TEXT NOT NULL, "kind" TEXT NOT NULL, "sort_order" INTEGER NOT NULL DEFAULT 0, "document" TEXT NOT NULL, "created_at" TEXT NOT NULL, "updated_at" TEXT NOT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "day_notes" ("id" TEXT NOT NULL, "day" TEXT NOT NULL, "planned_session_id" TEXT NULL, "body" TEXT NOT NULL, "author_id" TEXT NOT NULL, "author_name" TEXT NULL, "written_at" TEXT NOT NULL, "read_at" TEXT NULL, "updated_at" TEXT NOT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "body_weights" ("id" TEXT NOT NULL, "day" TEXT NOT NULL UNIQUE, "kilograms" REAL NOT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "body_measurements" ("id" TEXT NOT NULL, "day" TEXT NOT NULL, "kind" TEXT NOT NULL, "value" REAL NOT NULL, PRIMARY KEY ("id"), UNIQUE ("day", "kind"))
;;
CREATE TABLE "progress_photos" ("id" TEXT NOT NULL, "day" TEXT NOT NULL, "file_name" TEXT NOT NULL, "pose" TEXT NULL, "added_at" TEXT NOT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "health_records" ("kind" TEXT NOT NULL, "ref" TEXT NOT NULL, "at" TEXT NOT NULL, PRIMARY KEY ("kind", "ref"))
;;
CREATE TABLE "health_body_samples" ("sample_id" TEXT NOT NULL, "metric" TEXT NOT NULL, "at" TEXT NOT NULL, "value" REAL NOT NULL, "source" TEXT NULL, PRIMARY KEY ("sample_id"))
;;
CREATE TABLE "cardio_routes" ("workout_id" TEXT NOT NULL REFERENCES workouts (id) ON DELETE CASCADE, "exercise_id" TEXT NOT NULL, "recorded_at" TEXT NOT NULL, "points" BLOB NOT NULL, PRIMARY KEY ("workout_id", "exercise_id"))
;;
CREATE TABLE "sync_outbox" ("collection" TEXT NOT NULL, "row_id" TEXT NOT NULL, "parent_id" TEXT NULL, "changed_at" TEXT NOT NULL, PRIMARY KEY ("collection", "row_id"))
;;
CREATE TABLE "sync_accounts" ("user_id" TEXT NOT NULL, "cursor" INTEGER NOT NULL DEFAULT 0, "last_synced_at" TEXT NULL, PRIMARY KEY ("user_id"))
;;
CREATE TABLE "sync_parked" ("collection" TEXT NOT NULL, "row_id" TEXT NOT NULL, "updated_at" TEXT NOT NULL, "data" TEXT NOT NULL, PRIMARY KEY ("collection", "row_id"))
;;
CREATE TABLE "sync_pauses" ("id" INTEGER NOT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "wellness_days" ("id" TEXT NOT NULL, "document" TEXT NOT NULL, "updated_at" TEXT NOT NULL, PRIMARY KEY ("id"))
;;
CREATE TABLE "wellness_check_ins" ("id" TEXT NOT NULL, "document" TEXT NOT NULL, "updated_at" TEXT NOT NULL, PRIMARY KEY ("id"))
;;
CREATE INDEX workouts_by_run ON workouts (program_id, cycle)
;;
CREATE INDEX workouts_by_start ON workouts (started_at)
;;
CREATE INDEX workout_exercises_by_workout ON workout_exercises (workout_id)
;;
CREATE INDEX workout_exercises_by_exercise ON workout_exercises (exercise_id)
;;
CREATE INDEX exercise_notes_by_exercise ON exercise_notes (exercise_id)
;;
CREATE TRIGGER sync_exercises_insert AFTER INSERT ON exercises WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'exercises' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'exercises', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_exercises_update AFTER UPDATE ON exercises WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'exercises' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'exercises', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'exercises' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'exercises', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_exercises_delete AFTER DELETE ON exercises WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'exercises' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'exercises', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_gyms_insert AFTER INSERT ON gyms WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'gyms' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'gyms', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_gyms_update AFTER UPDATE ON gyms WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'gyms' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'gyms', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'gyms' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'gyms', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_gyms_delete AFTER DELETE ON gyms WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'gyms' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'gyms', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_app_settings_insert AFTER INSERT ON app_settings WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'settings' AND row_id = NEW.key; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'settings', NEW.key, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_app_settings_update AFTER UPDATE ON app_settings WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'settings' AND row_id = NEW.key; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'settings', NEW.key, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'settings' AND row_id = OLD.key AND OLD.key IS NOT NEW.key; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'settings', OLD.key, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.key IS NOT NEW.key; END
;;
CREATE TRIGGER sync_app_settings_delete AFTER DELETE ON app_settings WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'settings' AND row_id = OLD.key; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'settings', OLD.key, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_programs_insert AFTER INSERT ON programs WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'programs' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'programs', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_programs_update AFTER UPDATE ON programs WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'programs' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'programs', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'programs' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'programs', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_programs_delete AFTER DELETE ON programs WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'programs' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'programs', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_program_runs_insert AFTER INSERT ON program_runs WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'program_runs' AND row_id = NEW.program_id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'program_runs', NEW.program_id, NEW.program_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_program_runs_update AFTER UPDATE ON program_runs WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'program_runs' AND row_id = NEW.program_id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'program_runs', NEW.program_id, NEW.program_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'program_runs' AND row_id = OLD.program_id AND OLD.program_id IS NOT NEW.program_id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'program_runs', OLD.program_id, OLD.program_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.program_id IS NOT NEW.program_id; END
;;
CREATE TRIGGER sync_program_runs_delete AFTER DELETE ON program_runs WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'program_runs' AND row_id = OLD.program_id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'program_runs', OLD.program_id, OLD.program_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_slot_changes_insert AFTER INSERT ON slot_changes WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'slot_changes' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'slot_changes', NEW.id, NEW.program_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_slot_changes_update AFTER UPDATE ON slot_changes WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'slot_changes' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'slot_changes', NEW.id, NEW.program_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'slot_changes' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'slot_changes', OLD.id, OLD.program_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_slot_changes_delete AFTER DELETE ON slot_changes WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'slot_changes' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'slot_changes', OLD.id, OLD.program_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_routine_folders_insert AFTER INSERT ON routine_folders WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'routine_folders' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'routine_folders', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_routine_folders_update AFTER UPDATE ON routine_folders WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'routine_folders' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'routine_folders', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'routine_folders' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'routine_folders', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_routine_folders_delete AFTER DELETE ON routine_folders WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'routine_folders' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'routine_folders', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_routines_insert AFTER INSERT ON routines WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'routines' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'routines', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_routines_update AFTER UPDATE ON routines WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'routines' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'routines', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'routines' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'routines', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_routines_delete AFTER DELETE ON routines WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'routines' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'routines', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_workouts_insert AFTER INSERT ON workouts WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'workouts' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'workouts', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_workouts_update AFTER UPDATE ON workouts WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'workouts' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'workouts', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'workouts' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'workouts', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_workouts_delete AFTER DELETE ON workouts WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'workouts' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'workouts', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_workout_exercises_insert AFTER INSERT ON workout_exercises WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'workout_exercises' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'workout_exercises', NEW.id, NEW.workout_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_workout_exercises_update AFTER UPDATE ON workout_exercises WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'workout_exercises' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'workout_exercises', NEW.id, NEW.workout_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'workout_exercises' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'workout_exercises', OLD.id, OLD.workout_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_workout_exercises_delete AFTER DELETE ON workout_exercises WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'workout_exercises' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'workout_exercises', OLD.id, OLD.workout_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_logged_sets_insert AFTER INSERT ON logged_sets WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'logged_sets' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'logged_sets', NEW.id, NEW.workout_exercise_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_logged_sets_update AFTER UPDATE ON logged_sets WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'logged_sets' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'logged_sets', NEW.id, NEW.workout_exercise_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'logged_sets' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'logged_sets', OLD.id, OLD.workout_exercise_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_logged_sets_delete AFTER DELETE ON logged_sets WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'logged_sets' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'logged_sets', OLD.id, OLD.workout_exercise_id, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_exercise_notes_insert AFTER INSERT ON exercise_notes WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'exercise_notes' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'exercise_notes', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_exercise_notes_update AFTER UPDATE ON exercise_notes WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'exercise_notes' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'exercise_notes', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'exercise_notes' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'exercise_notes', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_exercise_notes_delete AFTER DELETE ON exercise_notes WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'exercise_notes' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'exercise_notes', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_progress_resets_insert AFTER INSERT ON progress_resets WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'progress_resets' AND row_id = NEW.exercise_id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'progress_resets', NEW.exercise_id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_progress_resets_update AFTER UPDATE ON progress_resets WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'progress_resets' AND row_id = NEW.exercise_id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'progress_resets', NEW.exercise_id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'progress_resets' AND row_id = OLD.exercise_id AND OLD.exercise_id IS NOT NEW.exercise_id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'progress_resets', OLD.exercise_id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.exercise_id IS NOT NEW.exercise_id; END
;;
CREATE TRIGGER sync_progress_resets_delete AFTER DELETE ON progress_resets WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'progress_resets' AND row_id = OLD.exercise_id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'progress_resets', OLD.exercise_id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_week_plan_days_insert AFTER INSERT ON week_plan_days WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'week_plan_days' AND row_id = CAST(NEW.weekday AS TEXT); INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'week_plan_days', CAST(NEW.weekday AS TEXT), NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_week_plan_days_update AFTER UPDATE ON week_plan_days WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'week_plan_days' AND row_id = CAST(NEW.weekday AS TEXT); INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'week_plan_days', CAST(NEW.weekday AS TEXT), NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'week_plan_days' AND row_id = CAST(OLD.weekday AS TEXT) AND OLD.weekday IS NOT NEW.weekday; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'week_plan_days', CAST(OLD.weekday AS TEXT), NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.weekday IS NOT NEW.weekday; END
;;
CREATE TRIGGER sync_week_plan_days_delete AFTER DELETE ON week_plan_days WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'week_plan_days' AND row_id = CAST(OLD.weekday AS TEXT); INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'week_plan_days', CAST(OLD.weekday AS TEXT), NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_day_moves_insert AFTER INSERT ON day_moves WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'day_moves' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'day_moves', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_day_moves_update AFTER UPDATE ON day_moves WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'day_moves' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'day_moves', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'day_moves' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'day_moves', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_day_moves_delete AFTER DELETE ON day_moves WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'day_moves' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'day_moves', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_planned_sessions_insert AFTER INSERT ON planned_sessions WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'planned_sessions' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'planned_sessions', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_planned_sessions_update AFTER UPDATE ON planned_sessions WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'planned_sessions' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'planned_sessions', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'planned_sessions' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'planned_sessions', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_planned_sessions_delete AFTER DELETE ON planned_sessions WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'planned_sessions' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'planned_sessions', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_day_notes_insert AFTER INSERT ON day_notes WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'day_notes' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'day_notes', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_day_notes_update AFTER UPDATE ON day_notes WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'day_notes' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'day_notes', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'day_notes' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'day_notes', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_day_notes_delete AFTER DELETE ON day_notes WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'day_notes' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'day_notes', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_body_weights_insert AFTER INSERT ON body_weights WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'body_weights' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'body_weights', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_body_weights_update AFTER UPDATE ON body_weights WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'body_weights' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'body_weights', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'body_weights' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'body_weights', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_body_weights_delete AFTER DELETE ON body_weights WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'body_weights' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'body_weights', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_body_measurements_insert AFTER INSERT ON body_measurements WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'body_measurements' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'body_measurements', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_body_measurements_update AFTER UPDATE ON body_measurements WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'body_measurements' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'body_measurements', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'body_measurements' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'body_measurements', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_body_measurements_delete AFTER DELETE ON body_measurements WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'body_measurements' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'body_measurements', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_wellness_days_insert AFTER INSERT ON wellness_days WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'wellness_days' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'wellness_days', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_wellness_days_update AFTER UPDATE ON wellness_days WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'wellness_days' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'wellness_days', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'wellness_days' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'wellness_days', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_wellness_days_delete AFTER DELETE ON wellness_days WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'wellness_days' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'wellness_days', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_wellness_check_ins_insert AFTER INSERT ON wellness_check_ins WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'wellness_check_ins' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'wellness_check_ins', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
;;
CREATE TRIGGER sync_wellness_check_ins_update AFTER UPDATE ON wellness_check_ins WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'wellness_check_ins' AND row_id = NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'wellness_check_ins', NEW.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; DELETE FROM sync_outbox WHERE collection = 'wellness_check_ins' AND row_id = OLD.id AND OLD.id IS NOT NEW.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'wellness_check_ins', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z' WHERE OLD.id IS NOT NEW.id; END
;;
CREATE TRIGGER sync_wellness_check_ins_delete AFTER DELETE ON wellness_check_ins WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) BEGIN DELETE FROM sync_outbox WHERE collection = 'wellness_check_ins' AND row_id = OLD.id; INSERT INTO sync_outbox (collection, row_id, parent_id, changed_at) SELECT 'wellness_check_ins', OLD.id, NULL, strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'; END
