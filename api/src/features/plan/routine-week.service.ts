import { readLifterCalendar } from '../../db/lifter-calendar.js';
import {
  deletedRow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import {
  dayBeginsAt,
  localDay,
  type LifterCalendar,
} from '../../engine/calendar/lifter-calendar.js';
import { runWaits } from '../../engine/plan/run-position.js';
import {
  addDays,
  canMoveDay,
  weekSchedule,
  weekStart,
  type ScheduledDay,
} from '../../engine/plan/week-plan.js';
import { ROW_DATA } from '../../model/rows.js';
import { ApiError } from '../../plugins/api-error.js';
import { createDayMoves } from './day-moves.js';
import type { PlanRepository } from './plan.repository.js';
import type { RoutineWeekView } from './routine-week.schemas.js';
import { routineWeekOf } from './week-sources.js';

/**
 * The lifter's own week of routines for training without a program: a routine for each weekday,
 * and this week's workouts moved to other days, as the app's `WeekPlanActions` writes them.
 */
export interface RoutineWeekService {
  get(userId: string): Promise<RoutineWeekView>;
  /** Puts a routine on a weekday (1 is Monday) of every week; null makes it a rest day. */
  setDay(userId: string, weekday: number, routineId: string | null): Promise<RoutineWeekView>;
  /** Trains the workout of one day of this week on another; two days with one each trade. */
  move(userId: string, days: { from: string; to: string }): Promise<RoutineWeekView>;
  /** Puts this week back the way every week has it. */
  undoMoves(userId: string): Promise<RoutineWeekView>;
}

export interface RoutineWeekDeps {
  scope: UserScope;
  writer: RowWriter;
  now: () => Date;
  newId: () => string;
  isManaged: (userId: string) => Promise<boolean>;
  repository: PlanRepository;
}

interface Read {
  schedule: ScheduledDay[];
  trained: ReadonlySet<string>;
  today: string;
  view: Omit<RoutineWeekView, 'is_managed'>;
}

/** The days this week's workout of `day` may go to: none once trained, no day trained on. */
const targetsOf = (
  { day, routineId }: ScheduledDay,
  { schedule, trained, today }: Omit<Read, 'view'>,
): string[] =>
  routineId === null || trained.has(day)
    ? []
    : schedule
        .map((other) => other.day)
        .filter((to) => canMoveDay(day, to, today) && !trained.has(to));

async function trainedDays(
  { repository }: RoutineWeekDeps,
  trx: UserTransaction,
  monday: string,
  calendar: LifterCalendar,
): Promise<Set<string>> {
  const started = await repository.startedBetween(
    trx,
    dayBeginsAt(monday, calendar),
    dayBeginsAt(addDays(monday, 7), calendar),
  );
  return new Set(started.map((at) => localDay(at, calendar)));
}

async function read(deps: RoutineWeekDeps, trx: UserTransaction): Promise<Read> {
  const calendar = await readLifterCalendar(trx);
  const today = localDay(deps.now(), calendar);
  const { byWeekday, moves, routines } = await routineWeekOf(deps.repository, trx, today);
  const schedule = weekSchedule(byWeekday, moves, today);
  const trained = await trainedDays(deps, trx, weekStart(today), calendar);
  const run = await deps.repository.activeRun(trx);
  const nameOf = (id: string | null) => (id === null ? null : (routines.get(id)?.name ?? null));
  return {
    schedule,
    trained,
    today,
    view: {
      today,
      follows_program: run !== null && !runWaits(run.run.data, today, calendar),
      weekdays: Array.from({ length: 7 }, (_, index) => {
        const routine_id = byWeekday.get(index + 1) ?? null;
        return { weekday: index + 1, routine_id, routine_name: nameOf(routine_id) };
      }),
      days: schedule.map((day) => ({
        day: day.day,
        routine_id: day.routineId,
        routine_name: nameOf(day.routineId),
        moved_from: day.movedFrom,
        moved_to: day.movedTo,
        is_trained: trained.has(day.day),
        can_move_to: targetsOf(day, { schedule, trained, today }),
      })),
      has_moves: moves.length > 0,
    },
  };
}

async function writeDay(
  { repository, writer, now }: RoutineWeekDeps,
  trx: UserTransaction,
  userId: string,
  { weekday, routineId }: { weekday: number; routineId: string | null },
): Promise<void> {
  const id = String(weekday);
  const stored = (await repository.weekPlan(trx)).find((row) => row.id === id);
  const at = writeMoment(now, ...(stored === undefined ? [] : [stored.updatedAt]));
  if (routineId === null) {
    if (stored !== undefined)
      await writeThrough(writer, trx, userId, [deletedRow('week_plan_days', id, at)]);
    return;
  }
  if ((await repository.routines(trx, [routineId])).length === 0)
    throw new ApiError(404, 'routine_not_found', 'Routine not found');
  const data = ROW_DATA.week_plan_days.parse({ routine_id: routineId });
  await writeThrough(writer, trx, userId, [liveRow('week_plan_days', id, at, data)]);
}

async function writeMove(
  deps: RoutineWeekDeps,
  trx: UserTransaction,
  userId: string,
  { from, to }: { from: string; to: string },
): Promise<void> {
  const { schedule, trained, today } = await read(deps, trx);
  const day = schedule.find((candidate) => candidate.day === from);
  if (day === undefined || !targetsOf(day, { schedule, trained, today }).includes(to))
    throw new ApiError(
      400,
      'move_not_allowed',
      'A workout moves to another day of this week, from today on, that was not trained on',
    );
  await createDayMoves(deps).add(trx, userId, { from, to, today });
}

async function clearMoves(
  { repository, writer, now }: RoutineWeekDeps,
  trx: UserTransaction,
  userId: string,
): Promise<void> {
  const calendar = await readLifterCalendar(trx);
  const monday = weekStart(localDay(now(), calendar));
  const sunday = addDays(monday, 6);
  const isHere = (day: string) => day >= monday && day <= sunday;
  const moves = (await repository.dayMoves(trx)).filter(
    ({ data }) => isHere(data.from_day) || isHere(data.to_day),
  );
  if (moves.length === 0) return;
  const at = writeMoment(now, ...moves.map(({ updatedAt }) => updatedAt));
  await writeThrough(
    writer,
    trx,
    userId,
    moves.map(({ id }) => deletedRow('day_moves', id, at)),
  );
}

export function createRoutineWeekService(deps: RoutineWeekDeps): RoutineWeekService {
  const writing = (userId: string, write: (trx: UserTransaction) => Promise<void>) =>
    deps.scope(userId, async (trx) => {
      await write(trx);
      return { ...(await read(deps, trx)).view, is_managed: false };
    });
  return {
    async get(userId) {
      const is_managed = await deps.isManaged(userId);
      return deps.scope(userId, async (trx) => ({ ...(await read(deps, trx)).view, is_managed }));
    },
    setDay: (userId, weekday, routineId) =>
      writing(userId, (trx) => writeDay(deps, trx, userId, { weekday, routineId })),
    move: (userId, days) => writing(userId, (trx) => writeMove(deps, trx, userId, days)),
    undoMoves: (userId) => writing(userId, (trx) => clearMoves(deps, trx, userId)),
  };
}
