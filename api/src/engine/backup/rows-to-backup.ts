import { setTypeOrder } from '../set-types.js';
import type { Collection } from '../sync/collections.js';
import { compactInstant, parseInstant } from '../sync/instant.js';
import { jsonEqual } from '../sync/json-equal.js';
import { wellnessOfRows } from './wellness-backup.js';
import {
  BACKUP_FORMAT,
  BACKUP_VERSION,
  type AppBackup,
  type BackupExercise,
  type BackupPosition,
  type BackupProgram,
  type BackupRun,
  type BackupSet,
  type BackupWorkout,
  type BackupWorkoutExercise,
  type Json,
  type JsonObject,
} from './backup-format.js';

/** A row as `GET /v1/sync/pull` returns it. */
export interface SyncedRow {
  id: string;
  updated_at: string;
  deleted: boolean;
  data: Record<string, unknown> | null;
}

export type SyncedRows = Partial<Record<Collection, SyncedRow[]>>;

type Data = Record<string, unknown>;
interface Live {
  id: string;
  data: Data;
}

/** A moment the way the app writes it in its files. */
function when(value: unknown): string {
  const instant = parseInstant(String(value));
  if (instant === null) throw new Error(`Not a moment: ${String(value)}`);
  return compactInstant(instant);
}

const text = (value: unknown): string => String(value);
const num = (value: unknown): number => Number(value);
const list = (value: unknown): string[] => (Array.isArray(value) ? value.map(String) : []);

/** Only the fields that have a value, as the app's `toJson` leaves out the rest. */
function present<T extends object>(fields: { [K in keyof T]: T[K] | undefined }): T {
  return Object.fromEntries(Object.entries(fields).filter(([, value]) => value !== undefined)) as T;
}

const some = <T>(value: T | null | undefined): T | undefined => value ?? undefined;
const nonEmpty = (value: unknown): string[] | undefined => {
  const items = list(value);
  return items.length > 0 ? items : undefined;
};

function live(rows: SyncedRows, collection: Collection): Live[] {
  return (rows[collection] ?? []).flatMap((row) =>
    row.deleted || row.data === null ? [] : [{ id: row.id, data: row.data }],
  );
}

function positionOf(data: Data): BackupPosition | undefined {
  if (data['program_id'] === null || data['program_id'] === undefined) return undefined;
  return {
    program: text(data['program_id']),
    cycle: num(data['cycle']),
    week: num(data['week_number']),
    day: text(data['day_id']),
  };
}

function exerciseOf({ id, data }: Live): BackupExercise {
  return present<BackupExercise>({
    id,
    name: text(data['name']),
    muscles: nonEmpty(data['primary_muscles']),
    secondaryMuscles: nonEmpty(data['secondary_muscles']),
    equipment: nonEmpty(data['equipment']),
    video: some(data['video_url'] as string | null),
    note: some(data['note'] as string | null),
    subs: nonEmpty(data['substitution_ids']),
    input: some(data['input_mode'] as string | null),
    custom: data['source'] === 'own' ? true : undefined,
    source: data['source'] === 'library' ? 'library' : undefined,
    libraryId: some(data['library_id'] as string | null),
    steps: nonEmpty(data['instructions']),
    archived: data['is_archived'] === true ? true : undefined,
  });
}

function skippedOf(value: unknown): BackupRun['skipped'] {
  if (!Array.isArray(value) || value.length === 0) return undefined;
  return value.map((entry: Record<string, unknown>) => ({
    cycle: num(entry['cycle']),
    week: num(entry['week_number']),
    day: text(entry['day_id']),
    at: when(entry['skipped_at']),
  }));
}

function programOf(program: Live, rows: SyncedRows): BackupProgram {
  const run = live(rows, 'program_runs').find((r) => r.id === program.id)?.data;
  const changes = live(rows, 'slot_changes')
    .filter((change) => change.data['program_id'] === program.id)
    .sort(
      (a, b) =>
        text(a.data['changed_at'] ?? '').localeCompare(text(b.data['changed_at'] ?? '')) ||
        a.id.localeCompare(b.id),
    )
    .map(({ data }) =>
      present({
        slot: text(data['slot_id']),
        cycle: num(data['cycle']),
        week: num(data['week_number']),
        day: text(data['day_id']),
        patch: some(data['patch'] as JsonObject | null),
        changedAt: data['changed_at'] == null ? undefined : when(data['changed_at']),
      }),
    );
  const next =
    run && run['next_week_number'] != null
      ? {
          week: num(run['next_week_number']),
          day: text(run['next_day_id']),
          setAt: when(run['next_set_at']),
        }
      : undefined;
  const document = program.data['document'] as BackupProgram['program'];
  const original = program.data['original'] as JsonObject | null | undefined;
  return present<BackupProgram>({
    program: document,
    // The app leaves it out when it is the program itself and writes null for its own programs.
    original: original === undefined || jsonEqual(original, document) ? undefined : original,
    run: run
      ? present({
          cycle: num(run['cycle']),
          active: run['is_active'] === true,
          startedAt: when(run['started_at']),
          pausedAt: run['paused_at'] == null ? undefined : when(run['paused_at']),
          next,
          skipped: skippedOf(run['skipped_days']),
        })
      : undefined,
    changes: changes.length > 0 ? changes : undefined,
  });
}

const kindOrder = (type: unknown): number => setTypeOrder(text(type));

function setOf({ data }: Live): BackupSet {
  return present<BackupSet>({
    type: data['type'] === 'working' ? undefined : text(data['type']),
    index: num(data['set_index']),
    weight: some(data['weight'] as number | null),
    weightText: some(data['weight_text'] as string | null),
    reps: some(data['reps'] as number | null),
    seconds: some(data['seconds'] as number | null),
    rir: some(data['rir'] as number | null),
    rest: some(data['rest_seconds_actual'] as number | null),
    meters: some(data['meters'] as number | null),
    cardio: some(data['cardio'] as Record<string, number | string | number[]> | null),
    at: when(data['logged_at']),
    modifiedAt: data['modified_at'] == null ? undefined : when(data['modified_at']),
  });
}

function workoutOf(workout: Live, rows: SyncedRows): BackupWorkout {
  const sets = live(rows, 'logged_sets');
  const exercises = live(rows, 'workout_exercises')
    .filter((exercise) => exercise.data['workout_id'] === workout.id)
    .sort((a, b) => num(a.data['position']) - num(b.data['position']))
    .map(({ id, data }) =>
      present<BackupWorkoutExercise>({
        exercise: text(data['exercise_id']),
        slot: some(data['slot_id'] as string | null),
        sets: sets
          .filter((set) => set.data['workout_exercise_id'] === id)
          .sort(
            (a, b) =>
              kindOrder(a.data['type']) - kindOrder(b.data['type']) ||
              num(a.data['set_index']) - num(b.data['set_index']),
          )
          .map(setOf),
        skipped: data['skipped'] === true ? true : undefined,
        extraSets: some(data['extra_sets'] as Record<string, number> | null),
        removedSets: some(data['removed_sets'] as Record<string, number[]> | null),
        completedAt: data['completed_at'] == null ? undefined : when(data['completed_at']),
      }),
    );
  const data = workout.data;
  return present<BackupWorkout>({
    id: workout.id,
    startedAt: when(data['started_at']),
    completedAt: data['completed_at'] == null ? undefined : when(data['completed_at']),
    position: positionOf(data),
    plan: some(data['plan'] as BackupWorkout['plan'] | null),
    routine: some(data['routine_id'] as string | null),
    name: some(data['name'] as string | null),
    order: some(data['exercise_order'] as string[] | null | undefined),
    slotPatches: some(data['slot_patches'] as BackupWorkout['slotPatches'] | null | undefined),
    importedFrom: some(data['imported_from'] as BackupWorkout['importedFrom'] | null | undefined),
    readiness: some(data['readiness'] as BackupWorkout['readiness'] | null | undefined),
    note: some(data['note'] as string | null | undefined),
    pausedSeconds: (data['paused_seconds'] as number | undefined) || undefined,
    pausedAt: data['paused_at'] == null ? undefined : when(data['paused_at']),
    exercises,
  });
}

/** The items of the weekly plan by day, each day's in their order. */
function plannedSessionsOf(rows: SyncedRows): NonNullable<AppBackup['plannedSessions']> {
  return live(rows, 'planned_sessions')
    .sort(
      (a, b) =>
        text(a.data['day']).localeCompare(text(b.data['day'])) || byNumber('sort_order')(a, b),
    )
    .map(({ id, data }) => ({
      id,
      day: text(data['day']),
      kind: text(data['kind']),
      order: num(data['sort_order']),
      document: (data['document'] ?? {}) as JsonObject,
      createdAt: when(data['created_at']),
      updatedAt: when(data['edited_at']),
    }));
}

/** The standing week, the moves of the week and the body records, as the app writes them. */
function weekOf(
  rows: SyncedRows,
): Pick<AppBackup, 'weekPlan' | 'dayMoves' | 'weighIns' | 'bodyMeasurements' | 'plannedSessions'> {
  return {
    weekPlan: Object.fromEntries(
      live(rows, 'week_plan_days')
        .sort((a, b) => a.id.localeCompare(b.id))
        .map(({ id, data }) => [id, text(data['routine_id'])]),
    ),
    dayMoves: live(rows, 'day_moves')
      .sort(byText('moved_at'))
      .map(({ data }) => ({
        from: text(data['from_day']),
        to: text(data['to_day']),
        movedAt: when(data['moved_at']),
      })),
    weighIns: live(rows, 'body_weights')
      .sort(byText('day'))
      .map(({ id, data }) => ({ id, day: text(data['day']), kg: num(data['kilograms']) })),
    bodyMeasurements: live(rows, 'body_measurements')
      .sort(
        (a, b) => byText('day')(a, b) || text(a.data['kind']).localeCompare(text(b.data['kind'])),
      )
      .map(({ id, data }) => ({
        id,
        day: text(data['day']),
        kind: text(data['kind']),
        value: num(data['value']),
      })),
    plannedSessions: plannedSessionsOf(rows),
  };
}

const byNumber = (field: string) => (a: Live, b: Live) =>
  num(a.data[field]) - num(b.data[field]) || a.id.localeCompare(b.id);
const byText = (field: string) => (a: Live, b: Live) =>
  text(a.data[field]).localeCompare(text(b.data[field])) || a.id.localeCompare(b.id);

/**
 * Builds the app's backup document from the rows a pull returned; deleted rows are left out.
 * Orders follow the app's export: routines and gyms in the lifter's order, workouts and notes by
 * time, sets as a workout sheet shows them; exercises by id.
 */
export function rowsToBackup(rows: SyncedRows, exportedAt: string): AppBackup {
  return {
    format: BACKUP_FORMAT,
    version: BACKUP_VERSION,
    exportedAt: when(exportedAt),
    settings: Object.fromEntries(
      live(rows, 'settings').map(({ id, data }) => [id, data['value'] as Json]),
    ),
    exercises: live(rows, 'exercises')
      .sort((a, b) => a.id.localeCompare(b.id))
      .map(exerciseOf),
    programs: live(rows, 'programs')
      .sort((a, b) => a.id.localeCompare(b.id))
      .map((program) => programOf(program, rows)),
    routines: live(rows, 'routines')
      .sort(byNumber('sort_order'))
      .map(({ data }) =>
        present({
          routine: data['document'] as AppBackup['routines'][number]['routine'],
          createdAt: when(data['created_at']),
          updatedAt: when(data['edited_at']),
          folderId: some(data['folder_id'] as string | null | undefined),
        }),
      ),
    routineFolders: live(rows, 'routine_folders')
      .sort(byNumber('sort_order'))
      .map(({ id, data }) => ({ id, name: text(data['name']) })),
    workouts: live(rows, 'workouts')
      .sort(byText('started_at'))
      .map((workout) => workoutOf(workout, rows)),
    notes: live(rows, 'exercise_notes')
      .sort(byText('created_at'))
      .map(({ data }) =>
        present({
          exercise: text(data['exercise_id']),
          text: text(data['body']),
          createdAt: when(data['created_at']),
          editedAt: data['edited_at'] == null ? undefined : when(data['edited_at']),
          position: positionOf(data),
          order: some(data['sort_order'] as number | null | undefined),
        }),
      ),
    progressResets: Object.fromEntries(
      live(rows, 'progress_resets').map(({ id, data }) => [id, when(data['reset_at'])]),
    ),
    gyms: live(rows, 'gyms')
      .sort(byNumber('position'))
      .map(({ id, data }) =>
        present({
          id,
          name: text(data['name']),
          equipment: list(data['equipment']),
          note: some(data['note'] as string | null),
          weights: some(data['weights'] as JsonObject | null | undefined),
        }),
      ),
    ...weekOf(rows),
    ...wellnessOfRows(rows),
  };
}
