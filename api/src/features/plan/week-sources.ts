import type { UserTransaction } from '../../db/user-scope.js';
import { localDay, type LifterCalendar } from '../../engine/calendar/lifter-calendar.js';
import { resolveRunDay, weekCount, type JsonRecord } from '../../engine/plan/program-day.js';
import { runCalendar } from '../../engine/plan/run-calendar.js';
import { runWaits, type Position } from '../../engine/plan/run-position.js';
import { programWeekKind } from '../../engine/plan/week-kind.js';
import { movesOfWeek, weekSchedule, type DayMove } from '../../engine/plan/week-plan.js';
import {
  programDaysOfWeek,
  type ProgramWeek,
  type WeekRoutine,
} from '../../engine/week-planner/candidates.js';
import type { ProgramAhead } from '../../engine/week-planner/program-ahead.js';
import type { PlanRepository } from './plan.repository.js';
import { runCycleOf } from './run-cycle.js';

/** The program run of a week, and which of its days a workout was started of. */
export interface RunWeek extends ProgramWeek, ProgramAhead {
  isTrained: (day: Position) => boolean;
  /** How the training days of the program's week stand; skipped ones are not counted. */
  tally: { done: number; planned: number };
}

/** The lifter's own week of routines: the standing one and this week's moves. */
export interface RoutineWeek {
  /** Weekday (1 is Monday) to its routine, those of routines that are gone left out. */
  byWeekday: ReadonlyMap<number, string>;
  /** The moves of the week, in the order they were made. */
  moves: (DayMove & { id: string })[];
  routines: ReadonlyMap<string, WeekRoutine>;
}

/** Where the lifting of the week of a day comes from. */
export interface WeekSources {
  /** The run the lifter follows; null without one and while it is paused. */
  run: RunWeek | null;
  routineWeek: RoutineWeek;
}

export async function routineWeekOf(
  repository: PlanRepository,
  trx: UserTransaction,
  day: string,
): Promise<RoutineWeek> {
  const standing = await repository.weekPlan(trx);
  const stored = await repository.routines(trx, [
    ...new Set(standing.map(({ data }) => data.routine_id)),
  ]);
  const routines = new Map(
    stored.map(({ id, data }) => [
      id,
      { id, name: data.name, slots: slotsOf(data.document as JsonRecord) },
    ]),
  );
  const moves = (await repository.dayMoves(trx)).map(({ id, data }) => ({
    id,
    from: data.from_day,
    to: data.to_day,
    movedAt: data.moved_at,
  }));
  return {
    byWeekday: new Map(
      standing.flatMap(({ id, data }) =>
        routines.has(data.routine_id) ? [[Number(id), data.routine_id] as const] : [],
      ),
    ),
    moves: movesOfWeek(moves, day).sort((a, b) => a.movedAt.localeCompare(b.movedAt)),
    routines,
  };
}

const slotsOf = (document: JsonRecord): JsonRecord[] =>
  Array.isArray(document['slots']) ? (document['slots'] as JsonRecord[]) : [];

async function runWeekOf(
  repository: PlanRepository,
  trx: UserTransaction,
  at: { now: Date; today: string; calendar: LifterCalendar },
  moves: readonly DayMove[],
): Promise<RunWeek | null> {
  const active = await repository.activeRun(trx);
  if (active === null || runWaits(active.run.data, at.today, at.calendar)) return null;
  const { document, changes, progress } = await runCycleOf(repository, trx, active, at);
  const { cycle } = active.run.data;
  const weekNumber = progress.next?.weekNumber ?? weekCount(document);
  const isHere = (day: Position) => day.weekNumber === weekNumber;
  const here = progress.days.filter(isHere);
  const { today } = at;
  const dayOf = (moment: string) => localDay(new Date(moment), at.calendar);
  const calendar = runCalendar({ program: document, progress, today, dayOf });
  return {
    programId: active.program.id,
    weekNumber,
    kind: programWeekKind(document, weekNumber),
    open: here.filter((day) => !progress.isCompleted(day)),
    dayOf: (day) => resolveRunDay(document, changes, { cycle, ...day }),
    calendar,
    scheduled: programDaysOfWeek(calendar, moves, today),
    isTrained: (day) =>
      progress.workouts.some((w) => w.weekNumber === day.weekNumber && w.dayId === day.dayId),
    isOpen: progress.isOpen,
    isCycleDone: progress.next === null,
    hasMoves: moves.length > 0,
    tally: {
      done: here.filter((day) => progress.isCompleted(day)).length,
      planned: here.filter((day) => !progress.isSkipped(day)).length,
    },
  };
}

export async function weekSourcesOf(
  repository: PlanRepository,
  trx: UserTransaction,
  at: { now: Date; today: string; calendar: LifterCalendar },
): Promise<WeekSources> {
  const routineWeek = await routineWeekOf(repository, trx, at.today);
  return { run: await runWeekOf(repository, trx, at, routineWeek.moves), routineWeek };
}

/** The week of routines after its moves; empty when the lifter keeps none. */
export const scheduleOf = ({ byWeekday, moves }: RoutineWeek, day: string) =>
  byWeekday.size === 0 ? [] : weekSchedule(byWeekday, moves, day);
