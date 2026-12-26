import type { MuscleRow, MusclesOverTime } from '../api/types';
import { formatDay, formatNumber } from '../lib/format';
import { measureChange, measureName } from '../stats/measures';
import { amountChange, daysAgo, MUSCLE_STATUS, type Units } from '../stats/words';
import type { TipRow } from '../ui/charts/ChartParts';
import type { Girths } from './girths';
import { t } from '../text/text';

/** What every view of the figure is made of: its shape, the colours and the rows of the box. */

export type ViewKey = 'sets' | 'goal' | 'strength' | 'recovery' | 'last' | 'program' | 'size';

export interface MuscleState {
  /** Empty for a muscle the view says nothing of. */
  key: string;
  label: string;
  color: string;
}

export interface FigureView {
  key: ViewKey;
  label: string;
  /** What is compared with what. */
  about: string;
  /** In the order of the legend. */
  states: readonly MuscleState[];
  stateOf: (entry: MuscleRow) => MuscleState;
  /** The state with its number, for the table; the label of the state by default. */
  textOf?: (entry: MuscleRow) => string;
  /** What the table sorts by; the order of the states by default. */
  rankOf?: (entry: MuscleRow) => number | null;
  rowsOf: (entry: MuscleRow) => TipRow[];
  noteOf?: (entry: MuscleRow) => string | undefined;
  /** Why the muscle is in its state: a line short enough to stand under it. */
  reasonOf?: (entry: MuscleRow) => string | undefined;
  /** The colours run from one end to the other instead of standing for one state each. */
  scale?: { from: string; to: string; colors: readonly string[] };
}

export interface ViewFacts {
  data: Pick<MusclesOverTime, 'aim' | 'period' | 'plan' | 'run'>;
  girths: Girths;
  units: Units;
}

export const FAR_BELOW = 'var(--state-far-below)';
export const BELOW = 'var(--state-below)';
export const WITHIN = 'var(--state-within)';
export const ABOVE = 'var(--state-above)';
export const FAR_ABOVE = 'var(--state-far-above)';
export const NONE = 'var(--figure-none)';
export const BARE = 'var(--figure-body)';

export const mix = (color: string, percent: number, other: string) =>
  `color-mix(in srgb, ${color} ${percent}%, ${other})`;

export const row = (name: string, value: string, change?: string | null): TipRow => ({
  name,
  color: '',
  value,
  change,
});

/** The states of a view by their keys. */
export function statesBy<K extends string>(states: Record<K, [label: string, color: string]>) {
  const list = Object.entries<[string, string]>(states).map(([key, [label, color]]) => ({
    key,
    label,
    color,
  }));
  const of = (key: K): MuscleState =>
    list.find((state) => state.key === key) ?? { key: '', label: '', color: BARE };
  return { list, of };
}

const hasPartSets = ({ now, before }: MuscleRow) => now.sets + (before?.sets ?? 0) > 0;

/** Why a muscle has no last day: a day counts from one whole set, so part sets leave none. */
export const neverText = (entry: MuscleRow): string =>
  hasPartSets(entry) ? t('Never a whole set') : t('Never trained');

export const lastTrained = (entry: MuscleRow) =>
  row(
    t('Last trained'),
    entry.last_trained_on === null
      ? hasPartSets(entry)
        ? t('Never a whole set')
        : t('Never')
      : (entry.days_since ?? 0) > 1
        ? `${daysAgo(entry.days_since)}, ${formatDay(entry.last_trained_on)}`
        : daysAgo(entry.days_since),
  );

/** The range as the sets of a week stand to it: under, in or over. */
const sideOf = (sets: number, [low = 0, high = 0]: readonly number[]) =>
  sets < low ? 'under' : sets > high ? 'over' : 'in';

/**
 * The range is judged by whole weeks, the bar also holds the running one. Where the two say
 * something else, the number that decided.
 */
export function decidedBy({ range, load, now }: MuscleRow): string | null {
  if (range === null || load === null) return null;
  return sideOf(load.sets_per_week, range) === sideOf(now.sets_per_week, range)
    ? null
    : formatNumber(load.sets_per_week);
}

export function setsAWeek({ now, before }: MuscleRow, compares: boolean): TipRow {
  const was = before?.sets_per_week ?? 0;
  const change = compares && before && now.sets_per_week + was > 0;
  return row(
    t('Sets a week'),
    formatNumber(now.sets_per_week),
    change ? amountChange(now.sets_per_week - was) : null,
  );
}

export const rangeText = (range: MuscleRow['range']): string | null =>
  range && `${range[0]}\u2013${range[1]}`;

export const rangeRows = ({ range }: MuscleRow) =>
  range ? [row(t('Range'), rangeText(range) ?? '')] : [];

/** With a tenth: the line between going up and standing still lies between whole percents. */
export const liftsChange = (change: number): string => {
  const percent = amountChange(change * 100);
  return percent === '0' ? '\u00b10%' : `${percent}%`;
};

export const strengthRow = ({ progress }: MuscleRow) =>
  row(
    t('Its lifts'),
    progress === null
      ? t('None of its own')
      : progress.change === null
        ? MUSCLE_STATUS[progress.status].label
        : liftsChange(progress.change),
  );

export const girthRows = (entry: MuscleRow, { girths, units }: ViewFacts) =>
  (girths.get(entry.muscle) ?? []).map(({ kind, change }) =>
    row(measureName(kind), measureChange(kind, change, units.weight)),
  );
