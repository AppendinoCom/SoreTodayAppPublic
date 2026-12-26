import {
  deletedRow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';
import type { RowDataOf } from '../../model/rows.js';
import { ApiError } from '../../plugins/api-error.js';

type RunRow = DecodedRow<'program_runs'>;

/** A run of a program as the API shows it, with the program's name. */
export interface ProgramRunView extends RowDataOf<'program_runs'> {
  program_id: string;
  program_name: string;
  updated_at: string;
}

export interface StartRunInput {
  program_id: string;
  /** The day the run starts, `YYYY-MM-DD`; today when left out. */
  start_day?: string | undefined;
  /** Starts the program's next cycle from its first day instead of going on where it was left. */
  restart?: boolean | undefined;
}

export interface ProgramRunsService {
  list(userId: string): Promise<ProgramRunView[]>;
  /** Makes the program the one the lifter follows; every other run stops being active. */
  start(userId: string, input: StartRunInput): Promise<ProgramRunView>;
  /** Going on with a run that was to start later starts it now. */
  setPaused(userId: string, programId: string, paused: boolean): Promise<ProgramRunView>;
  /** Begins the cycle after this one; the log of this one stays. */
  startNextCycle(userId: string, programId: string): Promise<ProgramRunView>;
  /** Deletes what was logged in the current cycle, named to be sure of it, and starts it over. */
  restartCycle(
    userId: string,
    programId: string,
    cycle: number,
  ): Promise<ProgramRunView & { deleted_workouts: number }>;
  /** The lifter follows no program any more; the run keeps where it was. */
  stop(userId: string, programId: string): Promise<void>;
}

export interface ProgramRunsDeps {
  scope: UserScope;
  writer: RowWriter;
  now: () => Date;
}

async function runs(trx: UserTransaction): Promise<ProgramRunView[]> {
  const rows = await trx
    .selectFrom('program_runs as r')
    .innerJoin('programs as p', (join) =>
      join.onRef('p.user_id', '=', 'r.user_id').onRef('p.id', '=', 'r.id'),
    )
    .selectAll('r')
    .select('p.name as program_name')
    .where('r.deleted_at', 'is', null)
    .where('p.deleted_at', 'is', null)
    .orderBy('r.is_active', 'desc')
    .orderBy('r.updated_at', 'desc')
    .execute();
  return rows.map((row) => {
    const decoded = decodeRow('program_runs', row);
    return {
      ...decoded.data,
      program_id: decoded.id,
      program_name: row.program_name,
      updated_at: decoded.updatedAt,
    };
  });
}

async function find(trx: UserTransaction, programId: string): Promise<RunRow | null> {
  const row = await trx
    .selectFrom('program_runs')
    .selectAll()
    .where('id', '=', programId)
    .where('deleted_at', 'is', null)
    .executeTakeFirst();
  return row === undefined ? null : decodeRow('program_runs', row);
}

async function programExists(trx: UserTransaction, programId: string): Promise<boolean> {
  const row = await trx
    .selectFrom('programs')
    .select('id')
    .where('id', '=', programId)
    .where('deleted_at', 'is', null)
    .executeTakeFirst();
  return row !== undefined;
}

/** The workouts logged in the runs of a program, begun or finished, with the cycle of each. */
async function loggedIn(trx: UserTransaction, programId: string) {
  const rows = await trx
    .selectFrom('workouts')
    .selectAll()
    .where('program_id', '=', programId)
    .where('deleted_at', 'is', null)
    .execute();
  return rows.map((row) => decodeRow('workouts', row));
}

/**
 * The number a new cycle gets: past the current one and past every cycle that has workouts, so it
 * never starts with someone else's log in it (app/lib/domain/run/run_rules.dart).
 */
async function nextCycleNumber(trx: UserTransaction, run: RunRow): Promise<number> {
  const logged = await loggedIn(trx, run.id);
  return Math.max(run.data.cycle, ...logged.map(({ data }) => data.cycle ?? 0)) + 1;
}

/** Without the day "up next" was moved to: it follows the log again. */
const NO_POINTER = { next_week_number: null, next_day_id: null, next_set_at: null };

const noRun = () => new ApiError(404, 'not_found', 'This program has no run');

async function shown(trx: UserTransaction, programId: string): Promise<ProgramRunView> {
  const view = (await runs(trx)).find((run) => run.program_id === programId);
  if (view === undefined) throw noRun();
  return view;
}

/** Makes a program the one the lifter follows, inside a transaction the caller holds. */
export async function startRun(
  deps: Omit<ProgramRunsDeps, 'scope'>,
  trx: UserTransaction,
  userId: string,
  input: StartRunInput,
): Promise<ProgramRunView> {
  if (!(await programExists(trx, input.program_id)))
    throw new ApiError(404, 'not_found', 'No such program');
  const existing = await find(trx, input.program_id);
  const others = (await runs(trx)).filter(
    (run) => run.is_active && run.program_id !== input.program_id,
  );
  const at = writeMoment(deps.now, ...(existing ? [existing.updatedAt] : []));
  const startedAt = input.start_day === undefined ? at : `${input.start_day}T00:00:00.000Z`;
  const fresh = existing === null || input.restart === true;
  const data: RowDataOf<'program_runs'> = fresh
    ? {
        cycle: existing === null ? 1 : await nextCycleNumber(trx, existing),
        is_active: true,
        started_at: startedAt,
        paused_at: null,
        ...NO_POINTER,
        // Skips of earlier cycles stay: they belong to the log of those cycles.
        skipped_days: existing?.data.skipped_days ?? [],
      }
    : { ...existing.data, is_active: true, paused_at: null };
  await writeThrough(deps.writer, trx, userId, [
    ...others.map((run) =>
      liveRow('program_runs', run.program_id, at, {
        cycle: run.cycle,
        is_active: false,
        started_at: run.started_at,
        paused_at: run.paused_at,
        next_week_number: run.next_week_number,
        next_day_id: run.next_day_id,
        next_set_at: run.next_set_at,
        skipped_days: run.skipped_days,
      }),
    ),
    liveRow('program_runs', input.program_id, at, data),
  ]);
  return shown(trx, input.program_id);
}

type RunPatch = Partial<RowDataOf<'program_runs'>>;

/** Changes the run by what `patchOf` makes of it, inside one transaction. */
const changing =
  ({ scope, writer, now }: ProgramRunsDeps) =>
  (
    userId: string,
    programId: string,
    patchOf: (trx: UserTransaction, run: RunRow) => RunPatch | Promise<RunPatch>,
  ) =>
    scope(userId, async (trx) => {
      const run = await find(trx, programId);
      if (run === null) throw noRun();
      const patch = await patchOf(trx, run);
      const at = writeMoment(now, run.updatedAt);
      await writeThrough(writer, trx, userId, [
        liveRow('program_runs', programId, at, { ...run.data, ...patch }),
      ]);
      return shown(trx, programId);
    });

/** Deletes the workouts of the run's cycle; how many there were. */
async function deleteCycle(
  deps: ProgramRunsDeps,
  trx: UserTransaction,
  userId: string,
  run: RunRow,
): Promise<number> {
  const logged = (await loggedIn(trx, run.id)).filter(({ data }) => data.cycle === run.data.cycle);
  await writeThrough(
    deps.writer,
    trx,
    userId,
    logged.map(({ id, updatedAt }) => deletedRow('workouts', id, writeMoment(deps.now, updatedAt))),
  );
  return logged.length;
}

export function createProgramRunsService(deps: ProgramRunsDeps): ProgramRunsService {
  const { scope, now } = deps;
  const change = changing(deps);
  return {
    list: (userId) => scope(userId, runs),
    start: (userId, input) => scope(userId, (trx) => startRun(deps, trx, userId, input)),
    setPaused: (userId, programId, paused) =>
      change(userId, programId, (_, { data }) => {
        const at = now().toISOString();
        if (paused) return { paused_at: at };
        return { paused_at: null, ...(data.started_at > at && { started_at: at }) };
      }),
    startNextCycle: (userId, programId) =>
      change(userId, programId, async (trx, run) => ({
        cycle: await nextCycleNumber(trx, run),
        ...NO_POINTER,
      })),
    restartCycle: async (userId, programId, cycle) => {
      let deleted = 0;
      const view = await change(userId, programId, async (trx, run) => {
        if (run.data.cycle !== cycle)
          throw new ApiError(
            409,
            'other_cycle',
            `The run is in cycle ${run.data.cycle}, not ${cycle}; nothing was deleted`,
          );
        deleted = await deleteCycle(deps, trx, userId, run);
        return {
          ...NO_POINTER,
          skipped_days: run.data.skipped_days.filter((day) => day.cycle !== cycle),
        };
      });
      return { ...view, deleted_workouts: deleted };
    },
    stop: async (userId, programId) => {
      await change(userId, programId, () => ({ is_active: false }));
    },
  };
}
