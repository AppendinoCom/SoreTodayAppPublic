import type { DistanceUnit } from '../prefs/appPrefs';
import { distanceText, paceText } from './details';
import { formatClock } from '../lib/format';
import { t } from '../text/text';

/** A kilometre or a mile of an outing recorded with GPS, as the app lists them. */
export interface Split {
  /** `Km 3`, `Mile 3`, `0.42 km` for what is left at the end. */
  label: string;
  time: string;
  pace: string;
}

interface SplitSet {
  meters: number | null;
  cardio: { splits?: readonly number[] | undefined; splitM?: number | undefined } | null;
}

const MILE = 1609;

/**
 * The splits of an exercise. The phone sends them with the last set, in the unit they were taken
 * in; the last one is partial by what the whole distance leaves for it.
 */
export function splitsOf(sets: readonly SplitSet[]): Split[] {
  const { splits = [], splitM: length } =
    sets.findLast(({ cardio }) => (cardio?.splits?.length ?? 0) > 0)?.cardio ?? {};
  if (length === undefined || length <= 0) return [];
  const unit: DistanceUnit = Math.abs(length - MILE) <= 1 ? 'mi' : 'km';
  const total = sets.reduce((sum, { meters }) => sum + (meters ?? 0), 0);
  return splits.map((seconds, at) => {
    const isLast = at === splits.length - 1;
    const left = Math.min(length, Math.max(1, total - length * at));
    const meters = isLast && total > 0 ? left : length;
    const isPartial = meters < length - 1;
    return {
      label: isPartial
        ? distanceText(meters, unit)
        : unit === 'mi'
          ? t('Mile {number}', { number: at + 1 })
          : t('Km {number}', { number: at + 1 }),
      time: formatClock(seconds),
      pace: paceText((seconds / meters) * 1000, 'perDistance', unit) ?? '',
    };
  });
}
