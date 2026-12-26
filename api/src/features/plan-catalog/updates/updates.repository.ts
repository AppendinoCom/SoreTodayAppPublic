import { sql, type RawBuilder } from 'kysely';
import { rowsBy } from '../../../db/rows-by.js';
import type { UserTransaction } from '../../../db/user-scope.js';
import type { FormerIds, UpdateExercise } from '../../../engine/plan-update/former-exercises.js';
import type { SlotChangeRef } from '../../../engine/plan/program-day.js';
import type { Collection } from '../../../engine/sync/collections.js';
import { decodeRow, type DecodedRow } from '../../../model/decode.js';

/** The lifter's new versions they turned down, by program; a setting the app writes, too. */
export const KEPT_VERSIONS_SETTING = 'programUpdates.kept';

export type Swap = SlotChangeRef & { id: string };

type Row<C extends Collection> = Pick<DecodedRow<C>, 'id' | 'data'>;

export const swapOf = ({ id, data }: Row<'slot_changes'>): Swap => ({
  id,
  slotId: data.slot_id,
  cycle: data.cycle,
  weekNumber: data.week_number,
  dayId: data.day_id,
  patch: data.patch,
  changedAt: data.changed_at,
});

export const updateExerciseOf = ({ id, data }: Row<'exercises'>): UpdateExercise => ({
  id,
  name: data.name,
  video: data.video_url,
  note: data.note,
  subs: data.substitution_ids,
  equipment: data.equipment,
  source: data.source,
});

/** Everything an update of a program is worked out from. */
export interface UpdateFacts {
  program: DecodedRow<'programs'>;
  run: DecodedRow<'program_runs'> | null;
  swaps: DecodedRow<'slot_changes'>[];
  exercises: DecodedRow<'exercises'>[];
  others: { program: DecodedRow<'programs'>; swaps: DecodedRow<'slot_changes'>[] }[];
}

export interface UpdatesRepository {
  /** The version of each of the lifter's programs, and the new ones they turned down. */
  versions(
    trx: UserTransaction,
  ): Promise<{ stored: Map<string, string | null>; kept: Map<string, unknown> }>;
  /** Null when the lifter has no such program. */
  facts(trx: UserTransaction, programId: string): Promise<UpdateFacts | null>;
  exercises(trx: UserTransaction): Promise<DecodedRow<'exercises'>[]>;
  /** Every live row that may name one of the former ids, and the exercises. */
  naming(
    trx: UserTransaction,
    ids: FormerIds,
    slots: { programId: string; ids: FormerIds },
  ): Promise<DecodedRow[]>;
}

async function liveRows<C extends Collection>(
  trx: UserTransaction,
  collection: C,
  where: RawBuilder<unknown> = sql`true`,
): Promise<DecodedRow<C>[]> {
  const { rows } = await sql<Record<string, unknown>>`
    select * from ${sql.table(`app.${collection}`)}
    where deleted_at is null and ${where} order by id`.execute(trx);
  return rows.map((row) => decodeRow(collection, row));
}

async function versions(trx: UserTransaction) {
  const programs = await trx
    .selectFrom('programs')
    .select('id')
    .select(sql<string | null>`document ->> 'version'`.as('version'))
    .where('deleted_at', 'is', null)
    .execute();
  const [setting] = await rowsBy(trx, 'settings', 'id', [KEPT_VERSIONS_SETTING], true);
  const kept = setting?.data.value;
  return {
    stored: new Map(programs.map(({ id, version }) => [id, version])),
    kept: new Map<string, unknown>(
      typeof kept === 'object' && kept !== null ? Object.entries(kept) : [],
    ),
  };
}

async function facts(trx: UserTransaction, programId: string): Promise<UpdateFacts | null> {
  const programs = await liveRows(trx, 'programs');
  const program = programs.find(({ id }) => id === programId);
  if (program === undefined) return null;
  const [run = null] = await rowsBy(trx, 'program_runs', 'id', [programId], true);
  const swaps = (await liveRows(trx, 'slot_changes')).toSorted((a, b) =>
    (a.data.changed_at ?? '').localeCompare(b.data.changed_at ?? ''),
  );
  const swapsOf = (id: string) => swaps.filter(({ data }) => data.program_id === id);
  return {
    ...{ program, run, swaps: swapsOf(programId) },
    exercises: await liveRows(trx, 'exercises'),
    others: programs
      .filter((each) => each !== program)
      .map((each) => ({ program: each, swaps: swapsOf(each.id) })),
  };
}

/** Whether a document has one of the ids in it, as a whole JSON string. */
const has = (column: string, ids: Iterable<string>) =>
  sql`to_jsonb(${sql.ref(column)})::text like any(${[...ids].map((id) => `%"${id}"%`)}::text[])`;

const oneOf = (column: string, ids: Iterable<string>) =>
  sql`${sql.ref(column)} = any(${[...ids]}::text[])`;

const naming: UpdatesRepository['naming'] = async (trx, ids, slots) => {
  const former = [...ids.keys()];
  const all = [...former, ...slots.ids.keys()];
  const both = [...former, ...ids.values()];
  return [
    ...(await liveRows(trx, 'exercises')),
    ...(await liveRows(
      trx,
      'programs',
      sql`(${has('document', former)} or ${has('original', former)})`,
    )),
    ...(await liveRows(trx, 'slot_changes')),
    ...(await liveRows(trx, 'routines', has('document', former))),
    ...(await liveRows(
      trx,
      'workouts',
      sql`(program_id = ${slots.programId} or ${has('plan', former)}
        or ${has('slot_patches', all)} or ${has('exercise_order', all)})`,
    )),
    ...(await liveRows(
      trx,
      'workout_exercises',
      sql`(${oneOf('exercise_id', former)} or ${oneOf('slot_id', slots.ids.keys())})`,
    )),
    ...(await liveRows(trx, 'exercise_notes', oneOf('exercise_id', both))),
    ...(await liveRows(trx, 'progress_resets', oneOf('id', both))),
  ];
};

export const createUpdatesRepository = (): UpdatesRepository => ({
  versions,
  facts,
  naming,
  exercises: (trx) => liveRows(trx, 'exercises'),
});
