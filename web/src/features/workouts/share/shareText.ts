import type { RecordKind } from '../../../api/types';
import { formatClock, minutesLabel } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { distanceText, paceText, RECORD_KINDS, type Units } from '../../../stats/words';
import type { BestSet } from './bestSet';
import type { ShareCard, ShareRow } from './shareCard';
import { countOfReps, countOfSets, countOfWarmups } from '../../../text/counts';
import { locale, t } from '../../../text/text';

/** The words of the image, as the app's card has them (`share_text.dart`). */

function cardioText(seconds: number, meters: number, units: Units): string {
  return [
    meters > 0 && distanceText(meters, units.distance),
    seconds > 0 && formatClock(seconds),
    meters > 0 && seconds > 0 && paceText((seconds / meters) * 1000, units.distance),
  ]
    .filter(Boolean)
    .join(' · ');
}

/** `92.5 kg × 8`, `12 reps`, `1:15`, `Red × 15`, `5 km · 25:30 · 5:06 /km`. */
export function bestText(best: BestSet, units: Units): string {
  switch (best.kind) {
    case 'weighted':
      return `${formatWeightOf(best.weight, units.weight, 2)} × ${best.reps}`;
    case 'reps':
      return countOfReps(best.reps);
    case 'timed':
      return formatClock(best.seconds);
    case 'label':
      return best.reps === null ? best.label : `${best.label} × ${best.reps}`;
    case 'cardio':
      return cardioText(best.seconds, best.meters, units);
  }
}

const recordsText = (kinds: readonly RecordKind[]): string =>
  RECORD_KINDS.filter(({ kind }) => kinds.includes(kind))
    .map(({ label }) => label)
    .join(', ');

/** What stands under an exercise on a story: its records, else how many sets it was. */
export function rowText({ records, sets, isWarmup }: ShareRow): string {
  if (records.length > 0) return recordsText(records);
  return isWarmup ? countOfWarmups(sets) : countOfSets(sets);
}

export function factsOf(card: ShareCard, seconds: number | null, units: Units) {
  return [
    { label: t('Duration'), value: minutesLabel(seconds) ?? '–' },
    ...(card.volume === null
      ? []
      : [{ label: t('Volume'), value: formatWeightOf(card.volume, units.weight, 0) }]),
    ...(card.meters === null
      ? []
      : [{ label: t('Distance'), value: distanceText(card.meters, units.distance) }]),
    { label: t('Records'), value: String(card.recordCount) },
  ];
}

const dayFormat = new Intl.DateTimeFormat(locale(), {
  ...{ weekday: 'short', month: 'short', day: 'numeric', year: 'numeric' },
});

/** `Tue, Dec 8, 2026 · Body weight 82.4 kg` */
export const dayLine = (startedAt: string, bodyWeight: number | null, units: Units): string =>
  [
    dayFormat.format(new Date(startedAt)),
    bodyWeight !== null &&
      t('Body weight {weight}', { weight: formatWeightOf(bodyWeight, units.weight) }),
  ]
    .filter(Boolean)
    .join(' · ');

export const moreText = (more: number): string =>
  t('{count, plural, one{+{count} more exercise} other{+{count} more exercises}}', { count: more });

/** `sore-today-2026-12-08-square.png`, by the day where the lifter is. */
export function shareFileName(startedAt: string, format: string): string {
  const day = new Date(startedAt);
  const two = (value: number) => String(value).padStart(2, '0');
  return `sore-today-${day.getFullYear()}-${two(day.getMonth() + 1)}-${two(day.getDate())}-${format}.png`;
}
