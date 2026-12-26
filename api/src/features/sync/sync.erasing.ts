import { sql, type RawBuilder } from 'kysely';
import type { Collection } from '../../engine/sync/collections.js';
import { READINESS_PLAN_PREFIX } from '../../engine/wellness/readiness-plan.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { ROW_DATA } from '../../model/rows.js';
import { table } from './sync.sql.js';

/**
 * Takes the content out of rows that are deleted. What stays is the mark the other devices need:
 * the id and when it was deleted. Live rows are never touched.
 */
export interface Erasing {
  /** Deleted workouts with the exercises and sets under them, and deleted progress baselines. */
  eraseWorkouts(trx: UserTransaction, userId: string): Promise<void>;
  /** Deleted wellness days, check-ins and answers to a day's Readiness. */
  eraseWellness(trx: UserTransaction, userId: string): Promise<void>;
  /**
   * Every other deleted row but the settings: the body, notes, exercises, gyms, routines, programs
   * and the plan. Marks what hung under a deleted program as deleted too, with new change numbers.
   */
  eraseTheRest(trx: UserTransaction, userId: string): Promise<void>;
}

/** What a deleted workout holds once its content is gone; the column it must have says when. */
const BLANK_WORKOUT = Object.entries(
  ROW_DATA.workouts.parse({ started_at: '1970-01-01T00:00:00.000Z' }),
).filter(([column]) => column !== 'started_at');

const deletedDay = sql`(deleted_at at time zone 'UTC')::date`;
const deletedDayText = sql`to_char(deleted_at at time zone 'UTC', 'YYYY-MM-DD')`;
const whenDeleted = sql`deleted_at`;
const madeWhenDeleted = { created_at: whenDeleted, edited_at: whenDeleted };
const noPosition = { program_id: null, cycle: null, week_number: null, day_id: null };
const noObject = sql`'{}'::jsonb`;
const noTexts = sql`'{}'::text[]`;

/**
 * The columns of a deleted row as they are once erased: empty, or the least the column takes. A
 * row that points at its parent keeps doing so.
 */
const BLANK: Partial<Record<Collection, Record<string, unknown>>> = {
  exercises: {
    ...{ name: '', primary_muscles: noTexts, secondary_muscles: noTexts, equipment: noTexts },
    ...{ video_url: null, note: null, substitution_ids: noTexts, input_mode: null },
    ...{ source: 'own', library_id: null, instructions: noTexts, is_archived: false },
  },
  gyms: { name: '', equipment: noTexts, position: 0, note: null, weights: null },
  programs: { name: '', document: noObject, original: null },
  program_runs: {
    ...{ cycle: 1, is_active: false, started_at: whenDeleted, paused_at: null },
    ...{ next_week_number: null, next_day_id: null, next_set_at: null },
    skipped_days: sql`'[]'::jsonb`,
  },
  slot_changes: {
    ...{ slot_id: '', cycle: 1, week_number: 1, day_id: '', patch: null, changed_at: null },
  },
  routine_folders: { name: 'deleted', sort_order: 0, ...madeWhenDeleted },
  routines: { name: '', document: noObject, sort_order: 0, folder_id: null, ...madeWhenDeleted },
  exercise_notes: {
    ...{ exercise_id: '', body: '', created_at: whenDeleted, edited_at: null, sort_order: null },
    ...noPosition,
  },
  week_plan_days: { routine_id: '' },
  day_moves: { from_day: deletedDay, to_day: deletedDay, moved_at: whenDeleted },
  planned_sessions: {
    ...{ day: deletedDayText, kind: 'rest', sort_order: 0, document: noObject },
    ...madeWhenDeleted,
  },
  day_notes: {
    ...{ day: deletedDay, planned_session_id: null, body: 'deleted', author_name: null },
    ...{ written_at: whenDeleted, read_at: null },
  },
  body_weights: { day: deletedDay, kilograms: 1 },
  body_measurements: { day: deletedDay, kind: 'deleted', value: 1 },
};

const columnsOf = (blank: Readonly<Record<string, unknown>>): RawBuilder<unknown> =>
  sql.join(Object.entries(blank).map(([column, value]) => sql`${sql.ref(column)} = ${value}`));

/** What hangs under a program that is deleted, by the column that names the program. */
const UNDER_PROGRAMS = [
  ['program_runs', 'id'],
  ['slot_changes', 'program_id'],
] as const;

export const erasing: Erasing = {
  async eraseWorkouts(trx, userId) {
    await sql`delete from app.workout_exercises e using app.workouts w
      where w.user_id = ${userId} and w.deleted_at is not null
        and e.user_id = w.user_id and e.workout_id = w.id`.execute(trx);
    await sql`update app.workouts
      set ${columnsOf(Object.fromEntries(BLANK_WORKOUT))},
        started_at = deleted_at, erased_at = deleted_at, erased_seq = seq
      where user_id = ${userId} and deleted_at is distinct from erased_at
        and deleted_at is not null`.execute(trx);
    await sql`update app.progress_resets set reset_at = deleted_at
      where user_id = ${userId} and deleted_at is not null`.execute(trx);
  },
  async eraseWellness(trx, userId) {
    for (const collection of ['wellness_days', 'wellness_check_ins'] as const)
      await sql`update ${table(collection)} set document = '{}'::jsonb
        where user_id = ${userId} and deleted_at is not null`.execute(trx);
    await sql`update app.settings set value = 'null'::jsonb
      where user_id = ${userId} and deleted_at is not null
        and starts_with(id, ${READINESS_PLAN_PREFIX})`.execute(trx);
  },
  async eraseTheRest(trx, userId) {
    // A device that missed the deletion still holds them, and a program sent anew brings its own.
    for (const [collection, link] of UNDER_PROGRAMS)
      await sql`update ${table(collection)} c
        set deleted_at = p.deleted_at, updated_at = p.deleted_at, seq = nextval('app.change_seq')
        from app.programs p
        where p.user_id = ${userId} and p.deleted_at is not null and c.deleted_at is null
          and c.user_id = p.user_id and c.${sql.ref(link)} = p.id`.execute(trx);
    for (const [collection, blank] of Object.entries(BLANK) as [Collection, object][])
      await sql`update ${table(collection)} set ${columnsOf({ ...blank })}
        where user_id = ${userId} and deleted_at is not null`.execute(trx);
  },
};
