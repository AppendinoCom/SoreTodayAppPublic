import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { dayBeginsAt } from '../../engine/calendar/lifter-calendar.js';
import { cardioTotals } from '../../engine/cardio/totals.js';
import { addDays } from '../../engine/plan/week-plan.js';
import type { JsonRecord } from '../../engine/plan/program-day.js';
import { setTypeOrder } from '../../engine/set-types.js';
import { workoutTotals } from '../../engine/stats/workout-totals.js';
import { flat, type WorkoutResource } from '../../model/resources.js';
import { inSheetOrder } from './live/live-sheet.js';
import type { WorkoutTree, WorkoutsRepository } from './workouts.repository.js';

/** A workout with its exercises in order and their sets as a workout sheet shows them. */
export function workoutView(tree: WorkoutTree): WorkoutResource {
  const { started_at, completed_at, paused_seconds, paused_at } = tree.workout.data;
  const totals = workoutTotals(
    started_at,
    completed_at,
    tree.exercises.map(({ sets }) => ({
      sets: sets.map(({ data }) => ({
        type: data.type,
        weight: data.weight,
        weightText: data.weight_text,
        reps: data.reps,
        seconds: data.seconds,
        meters: data.meters,
        loggedAt: data.logged_at,
      })),
    })),
    { pausedSeconds: paused_seconds, pausedAt: paused_at },
  );
  const cardio = cardioTotals(
    tree.exercises.map(({ sets }) =>
      sets.map(({ data: { seconds, meters, cardio: details } }) => ({
        ...{ seconds, meters },
        heartRate: details?.hr ?? null,
      })),
    ),
  );
  return {
    ...flat(tree.workout),
    totals: {
      work_sets: totals.workSets,
      volume: totals.volume,
      exercises: totals.exercises,
      duration_seconds: totals.durationSeconds,
      cardio_meters: cardio.meters,
      cardio_heart_rate: cardio.heartRate,
    },
    exercises: tree.exercises.map(({ exercise, sets }) => ({
      ...flat(exercise),
      sets: [...sets]
        .sort(
          (a, b) =>
            setTypeOrder(a.data.type) - setTypeOrder(b.data.type) ||
            a.data.set_index - b.data.set_index,
        )
        .map(flat),
    })),
  };
}

export type WorkoutView = WorkoutResource;

/** `<started_at>|<id>` of the last workout of a page. */
export function encodeCursor(view: WorkoutView): string {
  return `${view.started_at}|${view.id}`;
}

export function decodeCursor(cursor: string): { startedAt: string; id: string } | null {
  const bar = cursor.indexOf('|');
  if (bar < 1) return null;
  return { startedAt: cursor.slice(0, bar), id: cursor.slice(bar + 1) };
}

/** Whole days of the lifter's calendar, both included. */
interface DaySpan {
  from?: string | undefined;
  to?: string | undefined;
}

/** The moments the days begin and end at. */
async function momentsOf(trx: UserTransaction, { from, to }: DaySpan) {
  if (from === undefined && to === undefined) return {};
  const calendar = await readLifterCalendar(trx);
  return {
    since: from && dayBeginsAt(from, calendar),
    until: to && dayBeginsAt(addDays(to, 1), calendar),
  };
}

export interface WorkoutsService {
  list(
    userId: string,
    page: { before?: string | undefined; limit: number } & DaySpan,
  ): Promise<{ workouts: WorkoutView[]; next: string | null }>;
  get(userId: string, id: string): Promise<WorkoutView | null>;
}

export function createWorkoutsService(
  scope: UserScope,
  repository: WorkoutsRepository,
  plannedSlots: (
    trx: UserTransaction,
    workouts: readonly WorkoutTree['workout'][],
  ) => Promise<JsonRecord[][]>,
): WorkoutsService {
  /** Each with its exercises in the order they were trained in. */
  const views = async (trx: UserTransaction, trees: readonly WorkoutTree[]) => {
    const slots = await plannedSlots(
      trx,
      trees.map(({ workout }) => workout),
    );
    return trees.map((tree, at) => workoutView(inSheetOrder(tree, slots[at] ?? [])));
  };
  return {
    list(userId, { before, limit, ...days }) {
      return scope(userId, async (trx) => {
        const cursor = before === undefined ? undefined : (decodeCursor(before) ?? undefined);
        const page = { before: cursor, limit, ...(await momentsOf(trx, days)) };
        const workouts = await views(trx, await repository.list(trx, page));
        const last = workouts.at(-1);
        const next = workouts.length === limit && last !== undefined ? encodeCursor(last) : null;
        return { workouts, next };
      });
    },
    get: (userId, id) =>
      scope(userId, async (trx) => {
        const tree = await repository.get(trx, id);
        if (tree === null) return null;
        return (await views(trx, [tree]))[0] ?? null;
      }),
  };
}
