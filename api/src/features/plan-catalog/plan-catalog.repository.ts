import { sql } from 'kysely';
import type { UserTransaction } from '../../db/user-scope.js';
import type { LifterPlans } from '../../engine/catalog/owned-offers.js';
import type { KnownExercise } from '../../engine/catalog/pinned-defaults.js';

/** What adding a plan has to stand next to: the lifter's routines and folders. */
export interface PlanPlaces {
  folderNames: string[];
  /** The names of the routines in no folder. */
  looseRoutineNames: string[];
  /** The first free place at the end of each list. */
  folderStart: number;
  routineStart: number;
}

export interface PlanCatalogRepository {
  plans(trx: UserTransaction): Promise<LifterPlans>;
  /** The lifter's own copies of these exercises. */
  exercises(trx: UserTransaction, ids: readonly string[]): Promise<Map<string, KnownExercise>>;
  places(trx: UserTransaction): Promise<PlanPlaces>;
  /** Whether the lifter follows a program. */
  followsProgram(trx: UserTransaction): Promise<boolean>;
}

/** Only where the plans come from is read, not the plans: a program is a large document. */
async function plans(trx: UserTransaction): Promise<LifterPlans> {
  const programs = await trx
    .selectFrom('programs')
    .select('id')
    .select(sql<unknown>`jsonb_path_query_array(document::jsonb, '$.days[*].origin')`.as('origins'))
    .where('deleted_at', 'is', null)
    .orderBy('id')
    .execute();
  const routines = await trx
    .selectFrom('routines')
    .select(sql<string | null>`document ->> 'origin'`.as('origin'))
    .where('deleted_at', 'is', null)
    .execute();
  return {
    programs: programs.map(({ id, origins }) => ({
      id,
      origins: Array.isArray(origins) ? origins.map(String) : [],
    })),
    routineOrigins: new Set(routines.flatMap(({ origin }) => origin ?? [])),
  };
}

const after = (rows: readonly { sort_order: number }[]): number =>
  rows.reduce((next, row) => Math.max(next, row.sort_order + 1), 0);

async function places(trx: UserTransaction): Promise<PlanPlaces> {
  const folders = await trx
    .selectFrom('routine_folders')
    .select(['name', 'sort_order'])
    .where('deleted_at', 'is', null)
    .execute();
  const routines = await trx
    .selectFrom('routines')
    .select(['name', 'folder_id', 'sort_order'])
    .where('deleted_at', 'is', null)
    .execute();
  return {
    folderNames: folders.map((folder) => folder.name),
    looseRoutineNames: routines.flatMap(({ name, folder_id }) => (folder_id === null ? name : [])),
    folderStart: after(folders),
    routineStart: after(routines),
  };
}

export const createPlanCatalogRepository = (): PlanCatalogRepository => ({
  plans,
  places,
  async exercises(trx, ids) {
    if (ids.length === 0) return new Map();
    const rows = await trx
      .selectFrom('exercises')
      .select(['id', 'note', 'substitution_ids'])
      .where('deleted_at', 'is', null)
      .where('id', 'in', [...ids])
      .execute();
    return new Map(rows.map((row) => [row.id, { note: row.note, subs: row.substitution_ids }]));
  },
  async followsProgram(trx) {
    const run = await trx
      .selectFrom('program_runs as r')
      .innerJoin('programs as p', (join) =>
        join.onRef('p.user_id', '=', 'r.user_id').onRef('p.id', '=', 'r.id'),
      )
      .select('r.id')
      .where('r.deleted_at', 'is', null)
      .where('p.deleted_at', 'is', null)
      .where('r.is_active', '=', true)
      .executeTakeFirst();
    return run !== undefined;
  },
});
