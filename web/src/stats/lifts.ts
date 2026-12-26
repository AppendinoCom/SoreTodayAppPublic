import type { StrengthTrend } from '../api/types';
import { formatWeightOf } from '../prefs/appPrefs';
import { effortText } from '../prefs/effort';
import type { Units } from './words';

type BestSet = StrengthTrend['earlier'];

/** "82.5 kg × 8 · RIR 1", without the effort when it was not counted; it never breaks in two. */
export function bestSetText({ weight, reps, rir }: BestSet, units: Units): string {
  const effort = rir === null ? '' : ` · ${effortText(rir, units.effort ?? 'rir')}`;
  return `${formatWeightOf(weight, units.weight)} × ${reps}${effort}`.replaceAll(' ', '\u00a0');
}

/** "80 kg × 8 → 85 kg × 8 · RIR 1": the best sets of both halves of a trend. */
export const trendText = (
  { earlier, recent }: Pick<StrengthTrend, 'earlier' | 'recent'>,
  units: Units,
): string => `${bestSetText(earlier, units)} → ${bestSetText(recent, units)}`;

/** "Bench Press: 80 kg × 8 → 85 kg × 8". */
export const liftLine = (lift: StrengthTrend, units: Units): string =>
  `${lift.exercise_name ?? lift.exercise_id}: ${trendText(lift, units)}`;
