import { sql } from 'kysely';
import type { UserTransaction } from '../../db/user-scope.js';
import type { TrainedPlan } from '../../engine/plan/week-edits.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface ProgramParts {
  program: DecodedRow<'programs'>;
  run: DecodedRow<'program_runs'> | null;
  changes: DecodedRow<'slot_changes'>[];
  trained: TrainedPlan;
}

export interface ProgramsRepository {
  /** Live programs by name, with their runs. */
  list(trx: UserTransaction): Promise<Omit<ProgramParts, 'changes' | 'trained'>[]>;
  get(trx: UserTransaction, id: string): Promise<ProgramParts | null>;
}

async function runsOf(
  trx: UserTransaction,
  ids: string[],
): Promise<Map<string, DecodedRow<'program_runs'>>> {
  if (ids.length === 0) return new Map();
  const rows = await trx
    .selectFrom('program_runs')
    .selectAll()
    .where('deleted_at', 'is', null)
    .where('id', 'in', ids)
    .execute();
  return new Map(rows.map((row) => [row.id, decodeRow('program_runs', row)]));
}

/** The days of a program with a workout, and the last week of `cycle` with one. */
async function trainedOf(trx: UserTransaction, id: string, cycle: number): Promise<TrainedPlan> {
  const rows = await trx
    .selectFrom('workouts')
    .select('day_id')
    .select(sql<number | null>`max(week_number) filter (where cycle = ${cycle})`.as('week'))
    .where('deleted_at', 'is', null)
    .where('program_id', '=', id)
    .where('day_id', 'is not', null)
    .groupBy('day_id')
    .orderBy('day_id')
    .execute();
  return {
    week: Math.max(0, ...rows.map((row) => row.week ?? 0)),
    dayIds: rows.flatMap((row) => row.day_id ?? []),
  };
}

export function createProgramsRepository(): ProgramsRepository {
  const live = (trx: UserTransaction) =>
    trx.selectFrom('programs').selectAll().where('deleted_at', 'is', null);
  return {
    async list(trx) {
      const programs = (await live(trx).orderBy('name').orderBy('id').execute()).map((row) =>
        decodeRow('programs', row),
      );
      const runs = await runsOf(
        trx,
        programs.map((program) => program.id),
      );
      return programs.map((program) => ({ program, run: runs.get(program.id) ?? null }));
    },
    async get(trx, id) {
      const row = await live(trx).where('id', '=', id).executeTakeFirst();
      if (row === undefined) return null;
      const changes = await trx
        .selectFrom('slot_changes')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('program_id', '=', id)
        .orderBy('changed_at', (order) => order.asc().nullsFirst())
        .orderBy('id')
        .execute();
      const run = (await runsOf(trx, [id])).get(id) ?? null;
      return {
        program: decodeRow('programs', row),
        run,
        changes: changes.map((change) => decodeRow('slot_changes', change)),
        trained: await trainedOf(trx, id, run?.data.cycle ?? 1),
      };
    },
  };
}
