import type { RecordEvent } from '../api/types';
import { formatWeightOf } from '../prefs/appPrefs';
import { recordLabel, recordValue, type Units } from './words';
import { t } from '../text/text';

export interface RecordText {
  label: string;
  value: string;
  /** The set it was done with, where the value does not say it. */
  from: string | null;
  /** What it beat. */
  before: string;
}

type Told = Pick<
  RecordEvent,
  'kind' | 'value' | 'previous' | 'previous_weight' | 'weight' | 'reps'
>;

/** A record in words: "Most reps · 15 reps at 40 kg, before 15 reps at 37.5 kg". */
export function recordText(event: Told, units: Units): RecordText {
  const { kind, value, previous, previous_weight: previousWeight, weight, reps } = event;
  const says = (amount: number, load: number | null) =>
    kind === 'reps' && load !== null
      ? t('{count, plural, one{{count} rep at {weight}} other{{count} reps at {weight}}}', {
          count: Math.round(amount),
          weight: formatWeightOf(load, units.weight),
        })
      : recordValue(kind, amount, units);
  const set =
    weight !== null && reps !== null ? `${formatWeightOf(weight, units.weight)} × ${reps}` : null;
  return {
    label: recordLabel(kind),
    value: says(value, weight),
    from: kind === 'oneRepMax' ? set : kind === 'weight' && reps !== null ? `× ${reps}` : null,
    before: says(previous, previousWeight),
  };
}
