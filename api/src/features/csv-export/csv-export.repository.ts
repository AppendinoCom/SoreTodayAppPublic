import { sql } from 'kysely';
import { loggedExercises, rowsBy } from '../../db/rows-by.js';
import type { UserTransaction } from '../../db/user-scope.js';
import type { CsvNote, CsvProgram, CsvWorkout } from '../../engine/export/workouts-csv.js';
import { setTypeOrder } from '../../engine/set-types.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface CsvExportRepository {
  /** The workouts with a logged set, oldest first. */
  workoutIds(trx: UserTransaction): Promise<string[]>;
  /** These workouts with what was logged in them, in the order of `ids`. */
  workouts(trx: UserTransaction, ids: readonly string[]): Promise<CsvWorkout[]>;
  /** Every exercise a set was logged for. */
  exerciseIds(trx: UserTransaction): Promise<string[]>;
  /** The lifter's notes, newest first as the app reads them. */
  notes(trx: UserTransaction): Promise<CsvNote[]>;
  programs(trx: UserTransaction): Promise<Map<string, CsvProgram>>;
  body<C extends 'body_weights' | 'body_measurements'>(
    trx: UserTransaction,
    collection: C,
  ): Promise<DecodedRow<C>['data'][]>;
}

/** Live workouts with at least one live set. */
const LOGGED = sql`
  from app.workouts w
  join app.workout_exercises e on e.workout_id = w.id and e.user_id = w.user_id
  join app.logged_sets s on s.workout_exercise_id = e.id and s.user_id = e.user_id
  where w.deleted_at is null and e.deleted_at is null and s.deleted_at is null`;

async function liveRows<C extends 'exercise_notes' | 'body_weights' | 'body_measurements'>(
  trx: UserTransaction,
  collection: C,
) {
  const { rows } = await sql<Record<string, unknown>>`
    select * from ${sql.table(`app.${collection}`)} where deleted_at is null order by id`.execute(
    trx,
  );
  return rows.map((row) => decodeRow(collection, row));
}

const programOf = ({ data }: DecodedRow<'programs'>): CsvProgram => ({
  name: data.document.name,
  days: new Map(data.document.days.map(({ id, name }) => [id, name])),
  hasWeeks: (data.document.weeks ?? []).length > 0,
});

export function createCsvExportRepository(): CsvExportRepository {
  return {
    async workoutIds(trx) {
      const { rows } = await sql<{ id: string }>`
        select w.id ${LOGGED} group by w.id, w.started_at order by w.started_at, w.id`.execute(trx);
      return rows.map(({ id }) => id);
    },
    async workouts(trx, ids) {
      const [rows, exercises] = [
        await rowsBy(trx, 'workouts', 'id', ids, true),
        await loggedExercises(trx, ids),
      ];
      const byId = new Map(rows.map((row) => [row.id, row]));
      return ids.flatMap((id) => {
        const row = byId.get(id);
        if (row === undefined) return [];
        const done = (exercises.get(id) ?? []).map((exercise) => ({
          exercise_id: exercise.row.data.exercise_id,
          sets: exercise.sets
            .map(({ data }) => data)
            .sort(
              (a, b) => setTypeOrder(a.type) - setTypeOrder(b.type) || a.set_index - b.set_index,
            ),
        }));
        return [{ ...row.data, id, exercises: done }];
      });
    },
    async exerciseIds(trx) {
      const { rows } = await sql<{
        id: string;
      }>`select distinct e.exercise_id as id ${LOGGED}`.execute(trx);
      return rows.map(({ id }) => id);
    },
    async notes(trx) {
      const notes = (await liveRows(trx, 'exercise_notes')).map(({ data }) => data);
      return notes.sort((a, b) => Date.parse(b.created_at) - Date.parse(a.created_at));
    },
    async programs(trx) {
      const { rows } = await sql<Record<string, unknown>>`
        select * from app.programs where deleted_at is null`.execute(trx);
      return new Map(
        rows.map((record) => {
          const row = decodeRow('programs', record);
          return [row.id, programOf(row)];
        }),
      );
    },
    body: async (trx, collection) => (await liveRows(trx, collection)).map(({ data }) => data),
  };
}
