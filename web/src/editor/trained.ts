import type { PlanUnit } from './planUnit';
import { t } from '../text/text';

/** What of a program was trained: the log holds these days and weeks in their place. */
export interface Trained {
  /** The last week of the current cycle with a workout in it; 0 for none. */
  week: number;
  /** The days with a workout in any cycle. */
  day_ids: readonly string[];
}

export const NOTHING_TRAINED: Trained = { week: 0, day_ids: [] };

/** The rules of the app's `EditSession`; the API refuses a save that breaks them. */
export const canRemoveWeek = (trained: Trained, week: number): boolean => week > trained.week;
export const canDuplicateWeek = (trained: Trained, week: number): boolean => week >= trained.week;
export const canMoveWeek = (trained: Trained, from: number, to: number): boolean =>
  Math.min(from, to) > trained.week;
export const canRemoveDay = (trained: Trained, dayId: string): boolean =>
  !trained.day_ids.includes(dayId);

/** Why a trained week of the plan cannot go or move; where the weeks are cycles, a run holds them. */
export const weekStays = (unit: PlanUnit): string =>
  unit === 'Cycle'
    ? t('Cycles you already trained in this run keep their place, so the log stays with its cycle.')
    : t(
        'Weeks you already trained in this cycle keep their place, so the log stays with its week.',
      );
export const DAY_STAYS = t(
  'This day has workouts logged, so it stays. Take its exercises out to make it a rest day.',
);
