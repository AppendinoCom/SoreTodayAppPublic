import { isRecord } from '../plan/program-day.js';
import type { BandRole } from './band-role.js';

/** A list a set's load is picked from: bands, machine levels, pins (the app's `ChoiceScale`). */

/** A load picked by its name; it answers to the names of `aka` too. */
export interface ChoiceValue {
  label: string;
  color: string | null;
  aka: string[];
}

export interface ChoiceScale {
  values: ChoiceValue[];
  /** Which way the list runs: a thicker band is harder as the load, easier as help. */
  laterIs: 'harder' | 'easier';
  /** What a band does, for a list of the gym's bands; null for a list of its own. */
  band: BandRole | null;
}

const namesIn = (value: unknown): string[] =>
  Array.isArray(value) ? value.filter((name) => typeof name === 'string') : [];

/** A stored list as its own values say it. */
export function scaleFrom(choices: unknown): ChoiceScale {
  const stored = isRecord(choices) ? choices : {};
  const values = Array.isArray(stored['values']) ? stored['values'] : [];
  return {
    values: values
      .filter(isRecord)
      .flatMap(({ label, color, aka }) =>
        typeof label === 'string'
          ? [{ label, color: typeof color === 'string' ? color : null, aka: namesIn(aka) }]
          : [],
      ),
    laterIs: stored['laterIs'] === 'easier' ? 'easier' : 'harder',
    band: null,
  };
}

const keyOf = (text: string): string => text.trim().toLowerCase();

/** The place of the value `label` names, now or before a rename; null when it is not on the list. */
export function placeOf(values: readonly ChoiceValue[], label: string | null): number | null {
  if (label === null) return null;
  const wanted = keyOf(label);
  const at = values.findIndex(({ label: now, aka }) =>
    [now, ...aka].some((name) => keyOf(name) === wanted),
  );
  return at === -1 ? null : at;
}

/** How hard the value `label` names is: 0 for the easiest, one more for each harder one. */
export function difficultyOf({ values, laterIs }: ChoiceScale, label: string | null) {
  const at = placeOf(values, label);
  if (at === null) return null;
  return laterIs === 'harder' ? at : values.length - 1 - at;
}

/** The values from the easiest to the hardest. */
export const easiestFirst = ({ values, laterIs }: ChoiceScale): ChoiceValue[] =>
  laterIs === 'harder' ? [...values] : values.toReversed();

/** The value one step harder than `label`; null when it is the hardest or not on the list. */
export function harderThan(scale: ChoiceScale, label: string | null): ChoiceValue | null {
  const difficulty = difficultyOf(scale, label);
  return difficulty === null ? null : (easiestFirst(scale)[difficulty + 1] ?? null);
}
