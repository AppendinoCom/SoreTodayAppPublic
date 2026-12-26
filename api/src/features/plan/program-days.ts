import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { localDay } from '../../engine/calendar/lifter-calendar.js';
import { resolveRunDay, type JsonRecord } from '../../engine/plan/program-day.js';
import { runWaits, type Position } from '../../engine/plan/run-position.js';
import type { PlanRepository } from './plan.repository.js';
import { changeRefs, runCycleOf } from './run-cycle.js';

export interface ProgramDayPosition {
  program_id: string;
  cycle: number;
  week_number: number;
  day_id: string;
}

/** A day of the active run with everything it plans. */
export interface ProgramDayPlan extends ProgramDayPosition {
  program_name: string;
  day_name: string | null;
  /** Paused, or not begun yet. */
  paused: boolean;
  slots: JsonRecord[];
}

type DayAt = Pick<ProgramDayPosition, 'week_number' | 'day_id'>;

/** The days of the active run, for starting one inside a transaction someone else holds. */
export interface ProgramDays {
  /** The day the active run is up to. */
  nextProgramDay(trx: UserTransaction): Promise<ProgramDayPosition | null>;
  /** A day of the active run's current cycle to train; null without a run or such a day. */
  programDay(trx: UserTransaction, at: DayAt): Promise<ProgramDayPosition | null>;
  /**
   * A day of the active run as the lifter would train it: the one up next, or `at`; null without a
   * run or such a day. A paused run has its days too.
   */
  dayPlan(trx: UserTransaction, at?: DayAt): Promise<ProgramDayPlan | null>;
}

export function createProgramDays(repository: PlanRepository, now: () => Date): ProgramDays {
  async function nextProgramDay(trx: UserTransaction): Promise<ProgramDayPosition | null> {
    const active = await repository.activeRun(trx);
    if (active === null) return null;
    const { next } = (await runCycleOf(repository, trx, active, { now: now() })).progress;
    if (next === null) return null;
    return {
      program_id: active.program.id,
      cycle: active.run.data.cycle,
      week_number: next.weekNumber,
      day_id: next.dayId,
    };
  }

  async function programDay(trx: UserTransaction, at: DayAt): Promise<ProgramDayPosition | null> {
    const active = await repository.activeRun(trx);
    if (active === null) return null;
    const { progress } = await runCycleOf(repository, trx, active);
    const isDay = (d: Position) => d.weekNumber === at.week_number && d.dayId === at.day_id;
    if (!progress.days.some(isDay)) return null;
    return { program_id: active.program.id, cycle: active.run.data.cycle, ...at };
  }

  async function dayPlan(trx: UserTransaction, at?: DayAt): Promise<ProgramDayPlan | null> {
    const active = await repository.activeRun(trx);
    const place = at === undefined ? await nextProgramDay(trx) : await programDay(trx, at);
    if (active === null || place === null) return null;
    const { cycle, week_number: weekNumber, day_id: dayId } = place;
    const document = active.program.data.document as JsonRecord;
    const day = resolveRunDay(document, changeRefs(active), { cycle, weekNumber, dayId });
    const calendar = await readLifterCalendar(trx);
    return {
      ...place,
      program_name: active.program.data.name,
      day_name: day?.name ?? null,
      paused: runWaits(active.run.data, localDay(now(), calendar), calendar),
      slots: day?.slots ?? [],
    };
  }

  return { nextProgramDay, programDay, dayPlan };
}
