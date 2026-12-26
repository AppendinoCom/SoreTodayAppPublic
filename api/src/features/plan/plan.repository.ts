import type { Selectable } from 'kysely';
import type { ProgramRuns } from '../../db/generated/database.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface ActiveRun {
  program: DecodedRow<'programs'>;
  run: DecodedRow<'program_runs'>;
  changes: DecodedRow<'slot_changes'>[];
}

export interface PlanRepository {
  /** The run the lifter follows now, with its live program; null without one. */
  activeRun(trx: UserTransaction): Promise<ActiveRun | null>;
  /** The run of a program, active or not, with the live program; null without one. */
  runOf(trx: UserTransaction, programId: string): Promise<ActiveRun | null>;
  /** Live workouts of a program cycle. */
  runWorkouts(
    trx: UserTransaction,
    programId: string,
    cycle: number,
  ): Promise<DecodedRow<'workouts'>[]>;
  weekPlan(trx: UserTransaction): Promise<DecodedRow<'week_plan_days'>[]>;
  dayMoves(trx: UserTransaction): Promise<DecodedRow<'day_moves'>[]>;
  routines(trx: UserTransaction, ids: readonly string[]): Promise<DecodedRow<'routines'>[]>;
  /** When the workouts of a span of time were started, `to` not included. */
  startedBetween(trx: UserTransaction, from: string, to: string): Promise<string[]>;
  /** The live items of the weekly plan on a day, in their order. */
  plannedSessions(trx: UserTransaction, day: string): Promise<DecodedRow<'planned_sessions'>[]>;
}

async function activeRun(trx: UserTransaction): Promise<ActiveRun | null> {
  const run = await trx
    .selectFrom('program_runs')
    .selectAll()
    .where('deleted_at', 'is', null)
    .where('is_active', '=', true)
    .orderBy('updated_at', 'desc')
    .executeTakeFirst();
  return run === undefined ? null : withProgram(trx, run);
}

async function runOf(trx: UserTransaction, programId: string): Promise<ActiveRun | null> {
  const run = await trx
    .selectFrom('program_runs')
    .selectAll()
    .where('deleted_at', 'is', null)
    .where('id', '=', programId)
    .executeTakeFirst();
  return run === undefined ? null : withProgram(trx, run);
}

async function withProgram(
  trx: UserTransaction,
  run: Selectable<ProgramRuns>,
): Promise<ActiveRun | null> {
  const program = await trx
    .selectFrom('programs')
    .selectAll()
    .where('deleted_at', 'is', null)
    .where('id', '=', run.id)
    .executeTakeFirst();
  if (program === undefined) return null;
  const changes = await trx
    .selectFrom('slot_changes')
    .selectAll()
    .where('deleted_at', 'is', null)
    .where('program_id', '=', run.id)
    .execute();
  return {
    program: decodeRow('programs', program),
    run: decodeRow('program_runs', run),
    changes: changes.map((row) => decodeRow('slot_changes', row)),
  };
}

async function startedBetween(trx: UserTransaction, from: string, to: string): Promise<string[]> {
  const rows = await trx
    .selectFrom('workouts')
    .selectAll()
    .where('deleted_at', 'is', null)
    .where('started_at', '>=', from)
    .where('started_at', '<', to)
    .execute();
  return rows.map((row) => decodeRow('workouts', row).data.started_at);
}

export function createPlanRepository(): PlanRepository {
  return {
    activeRun,
    runOf,
    async runWorkouts(trx, programId, cycle) {
      const rows = await trx
        .selectFrom('workouts')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('program_id', '=', programId)
        .where('cycle', '=', cycle)
        .execute();
      return rows.map((row) => decodeRow('workouts', row));
    },
    async weekPlan(trx) {
      const rows = await trx
        .selectFrom('week_plan_days')
        .selectAll()
        .where('deleted_at', 'is', null)
        .execute();
      return rows.map((row) => decodeRow('week_plan_days', row));
    },
    async dayMoves(trx) {
      const rows = await trx
        .selectFrom('day_moves')
        .selectAll()
        .where('deleted_at', 'is', null)
        .execute();
      return rows.map((row) => decodeRow('day_moves', row));
    },
    async routines(trx, ids) {
      if (ids.length === 0) return [];
      const rows = await trx
        .selectFrom('routines')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('id', 'in', [...ids])
        .execute();
      return rows.map((row) => decodeRow('routines', row));
    },
    startedBetween,
    async plannedSessions(trx, day) {
      const rows = await trx
        .selectFrom('planned_sessions')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('day', '=', day)
        .orderBy('sort_order')
        .orderBy('id')
        .execute();
      return rows.map((row) => decodeRow('planned_sessions', row));
    },
  };
}
