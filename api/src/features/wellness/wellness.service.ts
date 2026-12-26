import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { dayBeginsAt, localDay } from '../../engine/calendar/lifter-calendar.js';
import type { ExerciseKind } from '../../engine/cardio/log.js';
import { addDays } from '../../engine/plan/week-plan.js';
import { loadPoints } from '../../engine/wellness/load-points.js';
import {
  sleepGoalOf,
  TONIGHT_DAYS,
  tonightOf,
  type NightFacts,
  type Tonight,
} from '../../engine/wellness/tonight.js';
import {
  joinWellnessDays,
  withDetails,
  type WellnessDayView,
} from '../../engine/wellness/wellness-days.js';
import type { WellnessRange } from '../../engine/wellness/wellness-range.js';
import type { WellnessDayResource } from '../../model/wellness.js';
import { SNAPSHOT_DETAILS, type SnapshotDetail } from '../../model/wellness-snapshot.js';
import type { WellnessRepository } from './wellness.repository.js';

export interface TonightView extends Tonight {
  day: string;
  goalMinutes: number;
}

export interface WellnessService {
  /**
   * The days of `range` with signals, a score snapshot or a check-in, newest first; each with the
   * day's Readiness answer when there is one. `details` are the blocks of the snapshot to keep;
   * all of them when it is left out.
   */
  days(
    userId: string,
    range: WellnessRange,
    details?: readonly SnapshotDetail[],
  ): Promise<WellnessDayResource[]>;
  /** The night after `day`, today on the lifter's calendar when it is left out. */
  tonight(userId: string, day: string | undefined): Promise<TonightView>;
}

export interface WellnessServiceDeps {
  scope: UserScope;
  repository: WellnessRepository;
  /** Which activity each exercise is; one nobody knows is left out. */
  kinds: (trx: UserTransaction, ids: readonly string[]) => Promise<Map<string, ExerciseKind>>;
  now: () => Date;
}

/** The days of `range` as they are stored, joined day by day, newest first. */
async function readWellnessDays(
  trx: UserTransaction,
  repository: WellnessRepository,
  { from, to }: WellnessRange,
): Promise<WellnessDayView[]> {
  return joinWellnessDays(
    await repository.days(trx, from, to),
    await repository.checkIns(trx, from, to),
    await repository.plans(trx, from, to),
  );
}

/** Every day there is, for a file of them all. */
export const readEveryWellnessDay = (trx: UserTransaction, repository: WellnessRepository) =>
  readWellnessDays(trx, repository, { from: '0001-01-01', to: '9999-12-31' });

export function createWellnessService(deps: WellnessServiceDeps): WellnessService {
  const { scope, repository, now } = deps;
  return {
    days: (userId, { from, to }, details = SNAPSHOT_DETAILS) =>
      scope(userId, async (trx) => {
        const days = await readWellnessDays(trx, repository, { from, to });
        // Every document passed its schema when it was read (decodeRow), so the shapes hold.
        return days.map((day) => ({
          ...day,
          scores: withDetails(day.scores, SNAPSHOT_DETAILS, details),
        })) as WellnessDayResource[];
      }),
    tonight: (userId, asked) =>
      scope(userId, async (trx) => {
        const calendar = await readLifterCalendar(trx);
        const day = asked ?? localDay(now(), calendar);
        const goalMinutes = sleepGoalOf(await repository.sleepGoal(trx));
        const tonight = tonightOf({
          today: day,
          days: await lastNights(trx, repository, day),
          goalMinutes,
          loadPoints: await pointsBetween(trx, deps, {
            from: dayBeginsAt(day, calendar),
            to: dayBeginsAt(addDays(day, 1), calendar),
          }),
          utcOffsetMinutes: calendar.utcOffsetMinutes,
        });
        return { day, goalMinutes, ...tonight };
      }),
  };
}

async function lastNights(
  trx: UserTransaction,
  repository: WellnessRepository,
  day: string,
): Promise<Map<string, NightFacts>> {
  const from = addDays(day, 1 - TONIGHT_DAYS);
  const nights = new Map<string, NightFacts>();
  for (const stored of await repository.days(trx, from, day))
    nights.set(stored.day, { document: stored.document });
  for (const stored of await repository.checkIns(trx, from, day))
    nights.set(stored.day, { ...nights.get(stored.day), checkIn: stored.document });
  return nights;
}

async function pointsBetween(
  trx: UserTransaction,
  { repository, kinds }: WellnessServiceDeps,
  { from, to }: { from: string; to: string },
): Promise<number> {
  const done = await repository.done(trx, from, to);
  const known = await kinds(trx, [...new Set(done.map((entry) => entry.exerciseId))]);
  return loadPoints(done, (id) => known.get(id));
}
