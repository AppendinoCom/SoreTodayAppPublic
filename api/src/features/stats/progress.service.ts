import type { UserTransaction } from '../../db/user-scope.js';
import { addDays } from '../../engine/plan/week-plan.js';
import { canonicalMuscle, FIGURE_MUSCLES } from '../../engine/stats/muscles.js';
import { musclesView, muscleView, recoveryView } from './muscle-views.js';
import { listRecordsView, type ListRecordsDeps } from './list-records.js';
import { readLog, type ProgressDeps, type TrainingLog } from './progress-log.js';
import {
  activityView,
  cardioView,
  exercisesView,
  exerciseView,
  progressView,
  recordEventsView,
  trainingView,
  workoutRecordsView,
  type MusclesQuery,
  type PeriodQuery,
} from './progress-views.js';

/** Statistics over a period of the log, for the pages that go into depth. */
export function createProgressService(deps: ProgressDeps & { lists: ListRecordsDeps }) {
  /** Reads the log in the lifter's scope and answers from it. */
  const answer = <T>(
    userId: string,
    day: string | undefined,
    work: (log: TrainingLog, trx: UserTransaction) => T | Promise<T>,
  ): Promise<T> => deps.scope(userId, async (trx) => work(await readLog(deps, trx, day), trx));

  return {
    async training(userId: string, query: PeriodQuery) {
      // The plan up to tomorrow in UTC holds the lifter's today wherever they are.
      const until = query.day ?? addDays(deps.now().toISOString().slice(0, 10), 1);
      const planned = await deps.plannedBetween(userId, '2000-01-01', until);
      return answer(userId, query.day, (log, trx) => trainingView(deps, trx, log, query, planned));
    },
    progress: (userId: string, query: PeriodQuery) =>
      answer(userId, query.day, (log, trx) => progressView(deps, trx, log, query)),
    muscles: (userId: string, query: MusclesQuery) =>
      answer(userId, query.day, (log, trx) => musclesView(deps, trx, log, query)),
    recovery: (userId: string) => answer(userId, undefined, (log) => recoveryView(log)),
    /** One muscle and what fed it; null for a name the figure does not have. */
    async muscle(userId: string, muscle: string, query: MusclesQuery) {
      const name = canonicalMuscle(muscle);
      if (!FIGURE_MUSCLES.includes(name)) return null;
      return answer(userId, query.day, (log, trx) => muscleView(deps, trx, log, name, query));
    },
    exercises: (userId: string, query: PeriodQuery) =>
      answer(userId, query.day, (log) => exercisesView(log, query)),
    exercise: (userId: string, exerciseId: string, query: PeriodQuery) =>
      answer(userId, query.day, async (log, trx) => ({
        ...exerciseView(log, exerciseId, query),
        listRecords: await listRecordsView(deps.lists, trx, log, exerciseId),
      })),
    activity: (userId: string, year: number | undefined) =>
      answer(userId, undefined, (log) => activityView(log, year)),
    workoutRecords: (userId: string) => answer(userId, undefined, workoutRecordsView),
    recordEvents: (userId: string, query: PeriodQuery) =>
      answer(userId, query.day, (log) => recordEventsView(log, query)),
    cardio: (userId: string, query: PeriodQuery) =>
      answer(userId, query.day, (log) => cardioView(log, query)),
  };
}

export type ProgressService = ReturnType<typeof createProgressService>;
