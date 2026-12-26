import type { ExerciseSession } from '../api/types';
import { formatClock } from '../lib/format';
import { formatWeightOf } from '../prefs/appPrefs';
import { effortText } from '../prefs/effort';
import { distanceText, type Units } from './words';
import { countOfReps } from '../text/counts';
import { t, tc } from '../text/text';

type LoggedSet = Omit<ExerciseSession['sets'][number], 'heart_rate'>;

/** What a set is when it is not a plain working one. */
const TYPES: Record<string, string> = {
  warmup: t('warm-up'),
  drop: tc('set', 'drop'),
  partial: t('partials'),
  hold: tc('set', 'hold'),
  myoRep: t('myo-rep'),
  extension: t('extension'),
};

const loadOf = ({ weight, weight_text }: LoggedSet, units: Units): string | null =>
  weight === null ? (weight_text ?? null) : formatWeightOf(weight, units.weight, 2);

const joined = (parts: readonly (string | number | false | null)[]): string =>
  parts.filter((part) => part !== null && part !== false).join(' · ') || '–';

/** What stands behind the load and the reps: "0:45", "RIR 1" on the lifter's scale. */
const restOf = ({ seconds, rir }: LoggedSet, units: Units) => [
  seconds !== null && formatClock(seconds),
  rir !== null && effortText(rir, units.effort ?? 'rir'),
];

/** A set as the page of a workout has it: "35 kg × 10 · RIR 2", "12 reps", "5 km · 28:00", "0:45". */
export function setText(set: LoggedSet, units: Units): string {
  const load = loadOf(set, units);
  const { meters, reps } = set;
  return joined([
    meters !== null && distanceText(meters, units.distance),
    reps === null ? load : load === null ? countOfReps(reps) : `${load} × ${reps}`,
    ...restOf(set, units),
  ]);
}

/** The same set so many times over: "2 × 8 · 42.5 kg · RIR 1". */
function repeatedText(count: number, set: LoggedSet, units: Units): string {
  const load = loadOf(set, units);
  if (set.reps === null || set.meters !== null || load === null)
    return `${count} × ${setText(set, units)}`;
  return joined([`${count} × ${set.reps}`, load, ...restOf(set, units)]);
}

/** Sets in a row that read the same, said once. */
export interface SetRun {
  type: string;
  count: number;
  text: string;
  /** One of them is a record. */
  isRecord: boolean;
}

/** The runs of the sets, told which of them are `records`. */
export function setRuns(
  sets: readonly LoggedSet[],
  units: Units,
  records: ReadonlySet<LoggedSet> = new Set(),
): SetRun[] {
  const runs: { set: LoggedSet; count: number; isRecord: boolean }[] = [];
  for (const set of sets) {
    const last = runs.at(-1);
    const isSame = last?.set.type === set.type && setText(last.set, units) === setText(set, units);
    const isRecord = records.has(set);
    if (last && isSame) {
      last.count += 1;
      last.isRecord ||= isRecord;
    } else runs.push({ set, count: 1, isRecord });
  }
  return runs.map(({ set, count, isRecord }) => ({
    type: set.type,
    count,
    text: count === 1 ? setText(set, units) : repeatedText(count, set, units),
    isRecord,
  }));
}

/** The sets in one line: "2 × 8 · 42.5 kg · RIR 1, 42.5 kg × 7 · RIR 0". */
export const setsLine = (sets: readonly LoggedSet[], units: Units): string =>
  setRuns(sets, units)
    .map(({ text }) => text)
    .join(', ');

export const setType = (type: string): string | null => TYPES[type] ?? null;
export const isWarmup = (set: Pick<LoggedSet, 'type'>) => set.type === 'warmup';
