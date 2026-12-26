import type { BodyWeightTrend } from '../../api/types';
import { formatNumber } from '../../lib/format';
import { formatWeightOf, type WeightUnit } from '../../prefs/appPrefs';
import type { ChangeTone } from '../../stats/Figures';
import { shownWeight } from '../../stats/metrics';
import { t } from '../../text/text';

/** "−0.3 kg" with a true minus, as the app writes a change; "no change" for zero. */
export function weightChange(delta: number | null, unit: WeightUnit): string | null {
  if (delta === null) return null;
  const rounded = Math.round(shownWeight(delta, unit) * 10) / 10;
  if (rounded === 0) return t('no change');
  return `${rounded > 0 ? '+' : '\u2212'}${formatNumber(Math.abs(rounded))} ${unit}`;
}

type Direction = NonNullable<BodyWeightTrend['week_change']>['direction'];

/** A change is good or bad only against a goal the lifter set. */
export const DIRECTION_TONE: Record<Direction, ChangeTone> = {
  toward: 'good',
  away: 'bad',
  neutral: 'plain',
};

/** How far the goal is, and when it comes at the present rate. */
export function goalText({ left, weeks }: NonNullable<BodyWeightTrend['goal']>, unit: WeightUnit) {
  const amount = Math.abs(left);
  if (Math.round(shownWeight(amount, unit) * 10) === 0) return t('reached');
  const weight = formatWeightOf(amount, unit);
  return weeks === null
    ? t('{weight} to go', { weight })
    : t(
        '{weight} to go, about {count, plural, one{{count} week} other{{count} weeks}} at this rate',
        { weight, count: Math.ceil(weeks) },
      );
}

/** Kilograms around the readings within which a goal line does not flatten their course. */
const NEAR_GOAL = 3;

/** Whether the goal fits into the chart: near the readings, or no farther than they spread. */
export function isGoalNear(goal: number, kilograms: readonly number[]): boolean {
  if (kilograms.length === 0) return false;
  const low = Math.min(...kilograms);
  const high = Math.max(...kilograms);
  const away = Math.max(low - goal, goal - high, 0);
  return away <= Math.max(NEAR_GOAL, 1.5 * (high - low));
}

/** Whether `typed` can be a body weight. */
export const isWeight = (typed: string): boolean =>
  typed.trim() !== '' && Number(typed) > 0 && Number(typed) < 1000;
