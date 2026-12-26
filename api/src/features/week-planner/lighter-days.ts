import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { localDay } from '../../engine/calendar/lifter-calendar.js';
import type { JsonRecord } from '../../engine/plan/program-day.js';
import type { ExerciseInfo } from '../../engine/stats/log.js';
import { activityOf } from '../../engine/week-planner/item.js';
import {
  lighterFor,
  lighterRemovals,
  type SlotRemoval,
} from '../../engine/week-planner/lighter-day.js';
import { proposalKey } from '../../engine/week-planner/proposals.js';
import { answered } from './day-proposals.js';
import { activitiesFrom, type WeekStore } from './week-facts.js';

/**
 * What the lifter accepted to do less of on a program day, once its workout is started: the sets
 * to take out. The answer becomes applied, so it happens once, on whichever device it starts.
 */
export type LighterDays = (
  trx: UserTransaction,
  userId: string,
  workout: { startedAt: string; slots: readonly JsonRecord[] },
) => Promise<SlotRemoval[]>;

export interface LighterDaysDeps {
  store: Pick<WeekStore, 'between' | 'save'>;
  infos(
    trx: UserTransaction,
    ids: readonly string[],
  ): Promise<ReadonlyMap<string, Pick<ExerciseInfo, 'primaryMuscles'>>>;
}

export const createLighterDays =
  ({ store, infos }: LighterDaysDeps): LighterDays =>
  async (trx, userId, { startedAt, slots }) => {
    const day = localDay(new Date(startedAt), await readLifterCalendar(trx));
    const accepted = (await activitiesFrom(store, trx, day)).filter(
      (activity) => activityOf(activity)?.answers.get(proposalKey(day)) === 'lighter',
    );
    const [activity] = accepted;
    const lighter = activity === undefined ? null : lighterFor(activity, day);
    if (activity === undefined || lighter === null) return [];
    await store.save(trx, userId, answered(activity, day, 'applied'));
    const exercises = [...new Set(slots.map((slot) => String(slot['exercise'] ?? '')))];
    const known = await infos(trx, exercises);
    return lighterRemovals(slots, (id) => known.get(id)?.primaryMuscles ?? [], lighter);
  };
