import type { UserTransaction } from '../../db/user-scope.js';
import type { LifterCalendar } from '../../engine/calendar/lifter-calendar.js';
import { localDay } from '../../engine/calendar/lifter-calendar.js';
import type { CardioActivity } from '../../engine/cardio/log.js';
import { plansCardio, type CardioPrefs } from '../../engine/cardio/prefs.js';
import { weekProgress } from '../../engine/cardio/week.js';
import type { PastWorkout } from '../../engine/generator/past.js';
import { addDays, canMoveDay } from '../../engine/plan/week-plan.js';
import { activityOf, isAfterLifting, type PlanItem } from '../../engine/week-planner/item.js';
import { changeWeek } from './week-changes.js';
import { readWeek, UPCOMING_DAYS, type WeekFacts, type WeekPlannerDeps } from './week-facts.js';
import { isAccepted, programAhead, workoutsOfToday } from './week-plan.js';

/** What a workout put together today needs to know of the week around it. */
export interface WeekAround {
  now: Date;
  today: string;
  calendar: LifterCalendar;
  workouts: PastWorkout[];
  workoutIds: ReadonlySet<string>;
  cardio: CardioActivity[];
  /** The items kept for this week, and those of the two weeks after today. */
  stored: PlanItem[];
  upcoming: PlanItem[];
  isAccepted: boolean;
  /** Lifting planned for today that no workout of today stands for yet. */
  liftingLeft: number;
  /** Cardio planned for today that no workout of today stands for yet, in its order. */
  cardioLeft: PlanItem[];
  cardioPrefs: CardioPrefs;
  /** Minutes the week's cardio target still needs. */
  cardioMinutesLeft: number;
}

/** A session still to do today; `item_id` is its item of the weekly plan, when it is one. */
export interface SessionLeft {
  /** Null for one that has no name of its own. */
  name: string | null;
  item_id: string | null;
}

/** The lifting the program or the week of routines has for today. */
function liftingOfToday({ lifting, today, ...facts }: WeekFacts): SessionLeft[] {
  const { run } = lifting;
  if (run !== null) {
    const day = programAhead(run, { lifting, today, ...facts }).get(today);
    return day === undefined ? [] : [{ name: run.dayOf(day)?.name ?? null, item_id: null }];
  }
  const routineId = lifting.routineDays.find(({ day }) => day === today)?.routineId ?? null;
  const routine = routineId === null ? undefined : lifting.routines.get(routineId);
  return routine === undefined ? [] : [{ name: routine.name, item_id: null }];
}

const textOf = (value: unknown): string | null =>
  typeof value === 'string' && value !== '' ? value : null;

/** An item of the weekly plan by its title, the program's day or the routine it is. */
function sessionOf({ lifting }: WeekFacts, { id, document }: PlanItem): SessionLeft {
  const { strength } = document as { strength?: Record<string, unknown> };
  const { source, routineId, weekNumber, dayId } = strength ?? {};
  const isDay = source === 'program' && typeof weekNumber === 'number' && typeof dayId === 'string';
  const day = isDay ? lifting.run?.dayOf({ weekNumber, dayId }) : undefined;
  const routine = typeof routineId === 'string' ? lifting.routines.get(routineId) : undefined;
  return { name: textOf(document['title']) ?? day?.name ?? routine?.name ?? null, item_id: id };
}

/** Neither ticked off nor skipped by the lifter. */
const isOpen = (item: PlanItem): boolean => {
  const activity = activityOf(item);
  return activity === null || !(activity.isSkipped || activity.isDone);
};

/**
 * As the app's Today counts it: the accepted week, else the program or the routines with the
 * lifter's own items; a planned session is stood for by any workout of its kind.
 */
export function liftingLeft(facts: WeekFacts): SessionLeft[] {
  const { today, stored } = facts;
  const kept = stored
    .filter((item) => item.day === today && item.kind === 'strength' && isOpen(item))
    .toSorted((a, b) => a.sort_order - b.sort_order)
    .map((item) => sessionOf(facts, item));
  const cardio = cardioOfToday(facts);
  const done = workoutsOfToday(facts).filter(({ id }) => !cardio.has(id)).length;
  return [...(isAccepted(facts) ? [] : liftingOfToday(facts)), ...kept].slice(done);
}

/** The workouts of today with cardio and no lifting. */
function cardioOfToday({ today, actuals, cardio, calendar }: WeekFacts): Set<string> {
  const lifted = new Set(actuals.find(({ day }) => day === today)?.liftedIds);
  const moved = cardio.filter(({ at }) => localDay(at, calendar) === today);
  return new Set(moved.map(({ workoutId }) => workoutId).filter((id) => !lifted.has(id)));
}

/** The same for cardio; a block after lifting goes with the lifting of its day. */
export function cardioLeft(facts: WeekFacts): PlanItem[] {
  const { today, stored } = facts;
  const items = stored.filter(({ day }) => day === today);
  const isLiftingDay = items.some(({ kind }) => kind === 'strength');
  return items
    .filter((item) => item.kind === 'cardio' && isOpen(item))
    .filter((item) => !(isLiftingDay && isAfterLifting(item)))
    .toSorted((a, b) => a.sort_order - b.sort_order)
    .slice(cardioOfToday(facts).size);
}

export async function weekAround(
  deps: WeekPlannerDeps,
  trx: UserTransaction,
  asked: string | undefined,
): Promise<WeekAround> {
  const facts = await readWeek(deps, trx, { today: asked });
  const { now, today, calendar, workouts, workoutIds, cardio, stored, setup } = facts;
  const target = plansCardio(setup.cardio) ? setup.cardio.weeklyMinutes : 0;
  const { minutesDone } = weekProgress(cardio, today, calendar);
  return {
    ...{ now, today, calendar, workouts, workoutIds, cardio, stored },
    upcoming: await deps.store.between(trx, addDays(today, 1), addDays(today, UPCOMING_DAYS)),
    isAccepted: isAccepted(facts),
    liftingLeft: liftingLeft(facts).length,
    cardioLeft: cardioLeft(facts),
    cardioPrefs: setup.cardio,
    cardioMinutesLeft: Math.max(0, target - minutesDone),
  };
}

/** What is still planned today, and how one session of it goes to tomorrow. */
export interface PlannedToday {
  today: string;
  calendar: LifterCalendar;
  /** The first of each kind still to do. */
  lifting: SessionLeft | null;
  cardio: SessionLeft | null;
  /** Moves a session to tomorrow; false when the week is over by then. */
  moveToTomorrow(userId: string, session: SessionLeft): Promise<boolean>;
}

export async function plannedToday(
  deps: WeekPlannerDeps,
  trx: UserTransaction,
  asked: string | undefined,
): Promise<PlannedToday> {
  const facts = await readWeek(deps, trx, { today: asked });
  const { today, calendar } = facts;
  const [cardio] = cardioLeft(facts);
  return {
    ...{ today, calendar },
    lifting: liftingLeft(facts)[0] ?? null,
    cardio: cardio === undefined ? null : sessionOf(facts, cardio),
    async moveToTomorrow(userId, { item_id: id }) {
      const to = addDays(today, 1);
      if (!canMoveDay(today, to, today)) return false;
      const { store, newId, moves } = deps;
      if (id === null) await moves.add(trx, userId, { from: today, to, today });
      else await changeWeek({ trx, userId, facts, store, newId }, { type: 'move', id, to });
      return true;
    },
  };
}

/** Takes a move to tomorrow back: of an item of the weekly plan, or of the day itself. */
export async function moveBack(
  deps: WeekPlannerDeps,
  trx: UserTransaction,
  userId: string,
  { today, itemId }: { today: string; itemId: string | null },
): Promise<void> {
  if (itemId === null) {
    await deps.moves.takeBack(trx, userId, today);
    return;
  }
  const facts = await readWeek(deps, trx, { today });
  // Gone or moved on since: then there is nothing of ours to take back.
  if (!facts.stored.some(({ id, day }) => id === itemId && day === addDays(today, 1))) return;
  const { store, newId } = deps;
  const back = { type: 'move', id: itemId, to: today } as const;
  await changeWeek({ trx, userId, facts, store, newId }, back);
}
