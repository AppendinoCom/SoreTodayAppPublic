import type { WellnessDay } from '../api/types';
import { addDays } from '../lib/format';
import { hasData } from './snapshot';
import { sleepMinutesOf } from './wellnessMath';
import { t } from '../text/text';

/**
 * Why a trend has a gap. The phone works the scores out, so a day without one is either a day
 * nothing was recorded on, or one the phone has yet to count; the page never says the first of
 * the second.
 */

export const NOT_WORKED_OUT = t(
  'Your phone has not worked this out for these days yet. Open the app and let it sync.',
);

export const NO_NIGHTS = t('No nights in this range');

/** Whether a night is known: recorded by the health store, or logged in the check-in. */
const hasNight = (day: WellnessDay): boolean =>
  sleepMinutesOf(day) !== null || (day.check_in?.bedtime != null && day.check_in.wakeTime != null);

/** What to say of a score no day from `from` on has. */
export function scoreGap(
  days: readonly WellnessDay[],
  from: string,
  score: 'readiness' | 'sleep',
): string {
  const ofSleep = score === 'sleep';
  const recorded = days.filter((day) => day.day >= from && (ofSleep ? hasNight : hasData)(day));
  if (recorded.length === 0) return ofSleep ? NO_NIGHTS : t('No days in this range');
  if (recorded.every(({ scores }) => scores === null)) return NOT_WORKED_OUT;
  return ofSleep ? t('No Sleep score in this range') : t('No Readiness in this range');
}

/** What to say when no night from `from` on can be drawn. */
export const nightGap = (days: readonly WellnessDay[], from: string): string =>
  days.some((day) => day.day >= from && hasNight(day)) ? NOT_WORKED_OUT : NO_NIGHTS;

const isStrainKnown = ({ scores }: WellnessDay): boolean => scores?.strain != null;

/** Whether the phone has worked out the Strain of any day from `from` on, a rest day's too. */
export const knowsStrain = (days: readonly WellnessDay[], from: string): boolean =>
  days.some((day) => day.day >= from && isStrainKnown(day));

/** What an empty column of Strain is: a rest day or week, or days the phone has yet to count. */
export function strainGap(days: readonly WellnessDay[], weekly: boolean) {
  const uncounted = days.filter((day) => !isStrainKnown(day)).map(({ day }) => day);
  return (last: string): string => {
    const first = weekly ? addDays(last, -6) : last;
    if (uncounted.some((day) => day >= first && day <= last)) return t('Not worked out yet');
    return weekly ? t('No training this week') : t('No training this day');
  };
}
