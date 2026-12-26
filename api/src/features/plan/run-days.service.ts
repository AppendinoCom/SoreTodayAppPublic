import { liveRow, writeMoment, writeThrough, type RowWriter } from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { programDays, resolveRunDay, weekCount } from '../../engine/plan/program-day.js';
import type { DayStatus, Position } from '../../engine/plan/run-position.js';
import { readLifterCalendar } from '../../db/lifter-calendar.js';
import { localDay } from '../../engine/calendar/lifter-calendar.js';
import { LEFTOVER_SETTINGS, leftoverKey } from '../../engine/plan/week-leftover.js';
import { decodeRow } from '../../model/decode.js';
import { ApiError } from '../../plugins/api-error.js';
import type { PlanRepository } from './plan.repository.js';
import { runCycleOf, type RunCycle } from './run-cycle.js';

/**
 * The days of a run's current cycle with where each stands, and skipping them (ADR 0007). A skip
 * is a lifter's own training choice, not a change of the plan: a client whose coach manages the
 * plan may skip, and the coach may skip for the client.
 */

export interface RunDayView {
  week_number: number;
  day_id: string;
  day_name: string | null;
  status: DayStatus;
  /** The workout of the day, the latest when trained twice; null when never begun. */
  workout_id: string | null;
}

export interface LeftoverView {
  week_number: number;
  days: { week_number: number; day_id: string; day_name: string | null }[];
  next_week_day: { week_number: number; day_id: string; day_name: string | null } | null;
  prompt: 'none' | 'ask' | 'carried_on' | 'skip_rest';
}

export interface RunDaysView {
  program_id: string;
  program_name: string;
  cycle: number;
  /** Workouts logged in the cycle, begun or finished: what restarting it would delete. */
  logged_workouts: number;
  paused: boolean;
  /** The day it begins while that lies ahead; null once begun. */
  starts_on: string | null;
  next: { week_number: number; day_id: string; day_name: string | null } | null;
  /** Every day of every week, rest days included, in order. */
  weeks: { week_number: number; days: RunDayView[] }[];
  leftover: LeftoverView | null;
}

export interface SkipInput {
  week_number: number;
  day_id: string;
  /** `rest_of_week` also skips every open training day after it in its week. */
  scope: 'day' | 'rest_of_week';
}

export interface RunDaysService {
  days(userId: string, programId: string): Promise<RunDaysView>;
  /** Skips open training days; says which, for an undo. */
  skip(
    userId: string,
    programId: string,
    input: SkipInput,
  ): Promise<RunDaysView & { skipped: Position[] }>;
  /**
   * Takes skips back: "Do it anyway", or the undo of a skip. With `carryOn` the lifter also
   * answers the leftover question of the days' week with "carry on", so it is not asked again.
   */
  unskip(
    userId: string,
    programId: string,
    days: readonly Position[],
    carryOn: boolean,
  ): Promise<RunDaysView>;
  /** Makes a day the one up next; a skipped one is taken back first ("Do it anyway"). */
  moveUpNext(userId: string, programId: string, day: Position): Promise<RunDaysView>;
}

export interface RunDaysDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: PlanRepository;
  now: () => Date;
}

const same = (a: Position, b: Position) => a.weekNumber === b.weekNumber && a.dayId === b.dayId;

function dayName(cycle: RunCycle, p: Position): string | null {
  return (
    resolveRunDay(cycle.document, cycle.changes, {
      cycle: cycle.active.run.data.cycle,
      weekNumber: p.weekNumber,
      dayId: p.dayId,
    })?.name ?? null
  );
}

function ref(cycle: RunCycle, p: Position) {
  return { week_number: p.weekNumber, day_id: p.dayId, day_name: dayName(cycle, p) };
}

export function runDaysView(cycle: RunCycle): RunDaysView {
  const { progress } = cycle;
  const weeks = Array.from({ length: weekCount(cycle.document) }, (_, index) => {
    const weekNumber = index + 1;
    return {
      week_number: weekNumber,
      days: programDays(cycle.document).map((day): RunDayView => {
        const p = { weekNumber, dayId: String(day['id']) };
        const workout = progress.workouts.filter((w) => same(w as Position, p)).at(-1);
        return { ...ref(cycle, p), status: progress.statusOf(p), workout_id: workout?.id ?? null };
      }),
    };
  });
  const leftover = cycle.leftover;
  return {
    program_id: cycle.active.program.id,
    program_name: cycle.active.program.data.name,
    cycle: cycle.active.run.data.cycle,
    logged_workouts: progress.workouts.length,
    paused: cycle.active.run.data.paused_at !== null,
    starts_on: cycle.startsOn,
    next: progress.next === null ? null : ref(cycle, progress.next),
    weeks,
    leftover:
      leftover === null
        ? null
        : {
            week_number: leftover.leftover.weekNumber,
            days: leftover.leftover.days.map((d) => ref(cycle, d)),
            next_week_day:
              leftover.leftover.nextWeekDay === null
                ? null
                : ref(cycle, leftover.leftover.nextWeekDay),
            prompt: leftover.prompt,
          },
  };
}

const noRun = () => new ApiError(404, 'not_found', 'This program has no run');

/** The training days a skip leaves out; a day finished, skipped or without training is refused. */
function toSkip(cycle: RunCycle, input: SkipInput): Position[] {
  const { progress } = cycle;
  const at = { weekNumber: input.week_number, dayId: input.day_id };
  const index = progress.days.findIndex((d) => same(d, at));
  const day = progress.days[index];
  if (day === undefined || !progress.isOpen(day))
    throw new ApiError(
      409,
      'not_skippable',
      'Only a training day that is neither finished nor skipped can be skipped',
    );
  if (input.scope === 'day') return [day];
  return progress.days
    .slice(index)
    .filter((d) => d.weekNumber === day.weekNumber && progress.isOpen(d));
}

type SkippedRows = RunCycle['active']['run']['data']['skipped_days'];

/** The stored skips, with the ones "Start the next week" only implies made real. */
function skipsOf(cycle: RunCycle, at: string): SkippedRows {
  const run = cycle.active.run.data;
  const implied = cycle.leftover?.prompt === 'skip_rest' ? cycle.leftover.leftover.days : [];
  return [
    ...run.skipped_days,
    ...implied.map((d) => ({
      cycle: run.cycle,
      week_number: d.weekNumber,
      day_id: d.dayId,
      skipped_at: at,
    })),
  ];
}

async function answerCarryOn(
  deps: RunDaysDeps,
  trx: UserTransaction,
  userId: string,
  key: string,
): Promise<void> {
  const existing = await trx
    .selectFrom('settings')
    .selectAll()
    .where('id', '=', LEFTOVER_SETTINGS.answer)
    .executeTakeFirst();
  const calendar = await readLifterCalendar(trx);
  const stored = existing === undefined ? [] : [decodeRow('settings', existing).updatedAt];
  const at = writeMoment(deps.now, ...stored);
  await writeThrough(deps.writer, trx, userId, [
    liveRow('settings', LEFTOVER_SETTINGS.answer, at, {
      value: { key, answer: 'carry_on', day: localDay(deps.now(), calendar) },
    }),
  ]);
}

/** The run's skips once `days` are skipped at `at`. */
function withSkips(cycle: RunCycle, days: readonly Position[], at: string): SkippedRows {
  const { cycle: number } = cycle.active.run.data;
  return [
    ...skipsOf(cycle, at),
    ...days.map((d) => ({
      cycle: number,
      week_number: d.weekNumber,
      day_id: d.dayId,
      skipped_at: at,
    })),
  ];
}

/** The run's skips once `days` are trained after all. */
function withoutSkips(cycle: RunCycle, days: readonly Position[], at: string): SkippedRows {
  const { cycle: number } = cycle.active.run.data;
  return skipsOf(cycle, at).filter(
    (s) =>
      s.cycle !== number ||
      !days.some((d) => d.weekNumber === s.week_number && d.dayId === s.day_id),
  );
}

/**
 * The day "up next" may move to: a training day neither finished nor up next already
 * (app/lib/domain/run/run_rules.dart).
 */
function toMoveTo({ progress }: RunCycle, at: Position): Position {
  const day = progress.days.find((d) => same(d, at));
  if (day === undefined || progress.isCompleted(day))
    throw new ApiError(409, 'not_movable', 'Only a training day not yet finished can be up next');
  if (progress.next !== null && same(progress.next, day))
    throw new ApiError(409, 'not_movable', 'This day is up next already');
  return day;
}

type RunData = RunCycle['active']['run']['data'];

const pointerTo = (day: Position, at: string) => ({
  next_week_number: day.weekNumber,
  next_day_id: day.dayId,
  next_set_at: at,
});

/** Answers the leftover question of the week of `day` with "carry on". */
const carryOn = (
  deps: RunDaysDeps,
  trx: UserTransaction,
  userId: string,
  { active: { program, run } }: RunCycle,
  day: Position,
) => answerCarryOn(deps, trx, userId, leftoverKey(program.id, run.data.cycle, day.weekNumber));

export function createRunDaysService(deps: RunDaysDeps): RunDaysService {
  const { scope, writer, repository } = deps;
  const cycleOf = async (trx: UserTransaction, programId: string) => {
    const active = await repository.runOf(trx, programId);
    if (active === null) throw noRun();
    return runCycleOf(repository, trx, active, { now: deps.now() });
  };
  const write = async (
    trx: UserTransaction,
    userId: string,
    cycle: RunCycle,
    patch: Partial<RunData>,
  ) => {
    const run = cycle.active.run;
    const at = writeMoment(deps.now, run.updatedAt);
    await writeThrough(writer, trx, userId, [
      liveRow('program_runs', run.id, at, { ...run.data, ...patch }),
    ]);
    return runDaysView(await cycleOf(trx, run.id));
  };
  return {
    days: (userId, programId) =>
      scope(userId, async (trx) => runDaysView(await cycleOf(trx, programId))),
    skip: (userId, programId, input) =>
      scope(userId, async (trx) => {
        const cycle = await cycleOf(trx, programId);
        const days = toSkip(cycle, input);
        const at = deps.now().toISOString();
        const view = await write(trx, userId, cycle, {
          skipped_days: withSkips(cycle, days, at),
        });
        return { ...view, skipped: days };
      }),
    unskip: (userId, programId, days, carriesOn) =>
      scope(userId, async (trx) => {
        const cycle = await cycleOf(trx, programId);
        const [first] = days;
        if (carriesOn && first !== undefined) await carryOn(deps, trx, userId, cycle, first);
        const at = deps.now().toISOString();
        return write(trx, userId, cycle, { skipped_days: withoutSkips(cycle, days, at) });
      }),
    moveUpNext: (userId, programId, at) =>
      scope(userId, async (trx) => {
        const cycle = await cycleOf(trx, programId);
        const day = toMoveTo(cycle, at);
        const isSkipped = cycle.progress.isSkipped(day);
        if (isSkipped) await carryOn(deps, trx, userId, cycle, day);
        const now = deps.now().toISOString();
        return write(trx, userId, cycle, {
          ...pointerTo(day, now),
          ...(isSkipped && { skipped_days: withoutSkips(cycle, [day], now) }),
        });
      }),
  };
}
