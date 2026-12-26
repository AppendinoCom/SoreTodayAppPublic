import { formatClock } from '../../lib/format';
import { effortName, showEffort, storeEffort } from '../../prefs/effort';
import type { EffortScale } from '../../prefs/appPrefs';
import { parseSeconds } from '../cells';
import { percentLabel, readPercent } from '../percent';
import type { PlannedSet } from '../model';
import { setTypeOf } from '../sets';
import { t } from '../../text/text';

/** One field of a set: how it reads, what typing means, and the words for it. */
export interface SetField {
  key: string;
  label: string;
  /** Undefined for a text nobody can read, null for nothing. */
  read: (text: string) => unknown;
  show?: (value: unknown) => string;
  /** What the value comes to, under the field. */
  note?: (value: unknown) => string | null;
  placeholder?: string;
}

const words = (text: string): string | null => text.trim() || null;
const optional =
  (parse: (text: string) => number | undefined) =>
  (text: string): number | null | undefined =>
    text.trim() === '' ? null : parse(text);
const numberOf = optional((text) => {
  const value = Number(text.trim().replace(',', '.'));
  return Number.isFinite(value) && value >= 0 ? value : undefined;
});
const clock = (value: unknown): string => (typeof value === 'number' ? formatClock(value) : '');
const repsOf = (text: string): string | null =>
  text.trim().replace(/^(\d+)\s*[-–—]\s*(\d+)$/, '$1-$2') || null;

export const REPS: SetField = { key: 'reps', label: t('Reps'), read: repsOf };
export const REST: SetField = {
  key: 'rest',
  label: t('Rest'),
  read: optional(parseSeconds),
  show: clock,
};
const HOLD: SetField = {
  key: 'holdSeconds',
  label: t('Hold'),
  read: optional(parseSeconds),
  show: clock,
};

export const EFFORT = (scale: EffortScale): SetField => ({
  key: 'rir',
  label: effortName(scale),
  read: (text) => {
    const typed = numberOf(text);
    return typed == null ? typed : storeEffort(typed, scale);
  },
  show: (value) => (typeof value === 'number' ? String(showEffort(value, scale)) : ''),
});

export const PERCENT = (weightOf: (percent: string) => string | null): SetField => ({
  key: 'percent',
  label: t('% of 1RM'),
  placeholder: '%',
  read: (text) => {
    if (text.trim() === '') return null;
    const target = readPercent(text);
    return target ? percentLabel(target) : undefined;
  },
  show: (value) => (value == null ? '' : String(value).replace('-', '–')),
  note: (value) => (value == null ? null : weightOf(String(value))),
});

/** What a kind of set has of its own, beside the reps, the effort and the rest. */
const OWN_FIELD: Record<string, SetField | undefined> = {
  drop: { key: 'weightChange', label: t('Weight'), placeholder: '-25%', read: words },
  partial: {
    key: 'rom',
    label: t('Range of motion'),
    placeholder: t('stretched half'),
    read: words,
  },
  hold: { key: 'holdPosition', label: t('Position'), placeholder: t('stretched'), read: words },
  extension: { key: 'technique', label: t('Technique'), placeholder: t('rest-pause'), read: words },
};

/**
 * The fields of a set after the working ones, as its kind has them in the app: a hold lasts, so it
 * has a time in place of reps. What a set holds beyond that is shown too, never hidden.
 */
export function intensityFields(
  set: PlannedSet,
  effort: EffortScale | null,
  weightOf: (percent: string) => string | null,
): SetField[] {
  const type = setTypeOf(set);
  const own = OWN_FIELD[type];
  return [
    ...(type === 'hold' ? [HOLD] : [REPS]),
    ...(own ? [own] : []),
    ...(type === 'hold' && set.reps ? [REPS] : []),
    ...(set.percent ? [PERCENT(weightOf)] : []),
    ...(effort ? [EFFORT(effort)] : []),
    REST,
  ];
}
