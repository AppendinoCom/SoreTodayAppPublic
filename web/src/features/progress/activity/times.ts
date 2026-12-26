import { t } from '../../../text/text';

export const WEEKDAYS = [
  t('Monday'),
  t('Tuesday'),
  t('Wednesday'),
  t('Thursday'),
  t('Friday'),
  t('Saturday'),
  t('Sunday'),
] as const;

/** The usual waking hours always show; nights only when something was trained in them. */
const FIRST_HOUR = 6;
const LAST_HOUR = 21;

/** The hours worth a column: the day, stretched to the earliest and latest workout. */
export function shownHours<T extends { hour: number; workouts: number }>(hours: readonly T[]): T[] {
  const trained = hours.filter((entry) => entry.workouts > 0).map((entry) => entry.hour);
  const from = Math.min(FIRST_HOUR, ...trained);
  const to = Math.max(LAST_HOUR, ...trained);
  return hours.filter((entry) => entry.hour >= from && entry.hour <= to);
}
