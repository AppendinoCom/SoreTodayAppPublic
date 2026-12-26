import type { LoggedSet } from '../../../api/types';

/** The one line an exercise gets on a shared workout: its best set (the app's `bestSetOf`). */

export type SharedSet = Pick<
  LoggedSet,
  'type' | 'weight' | 'weight_text' | 'reps' | 'seconds' | 'meters'
>;

export type BestSet =
  | { kind: 'weighted'; weight: number; reps: number }
  | { kind: 'reps'; reps: number }
  | { kind: 'timed'; seconds: number }
  | { kind: 'label'; label: string; reps: number | null }
  | { kind: 'cardio'; seconds: number; meters: number };

const isDone = ({ type, weight, weight_text, reps, seconds, meters }: SharedSet): boolean =>
  [reps, weight, weight_text, meters].some((value) => value !== null) ||
  (seconds !== null && type !== 'hold');

export const isWorkSet = (set: SharedSet): boolean => set.type !== 'warmup' && isDone(set);
export const isDoneWarmup = (set: SharedSet): boolean => set.type === 'warmup' && isDone(set);

/** Past this many reps no one-rep max is estimated from a set. */
const REP_CAP = 12;

/** Estimated one-rep max by Epley; null where the reps do not allow one. */
const oneRepMax = (weight: number, reps: number): number | null =>
  reps > REP_CAP ? null : reps === 1 ? weight : weight * (1 + reps / 30);

/** The first of `items` with the most of `score`; undefined for none. */
function most<T>(items: readonly T[], score: (item: T) => number): T | undefined {
  return items.reduce<T | undefined>(
    (best, item) => (best === undefined || score(item) > score(best) ? item : best),
    undefined,
  );
}

/** The set with the best estimate; without any the heaviest, more reps breaking a tie. */
function bestWeighted(sets: readonly SharedSet[]) {
  const loaded = sets.flatMap(({ weight, reps }) =>
    (weight ?? 0) > 0 && (reps ?? 0) > 0 ? [{ weight: weight!, reps: reps! }] : [],
  );
  const estimated = loaded.filter(({ weight, reps }) => oneRepMax(weight, reps) !== null);
  return (
    most(estimated, ({ weight, reps }) => oneRepMax(weight, reps)!) ??
    most(loaded, ({ weight, reps }) => weight * 1000 + reps)
  );
}

const isCardio = (sets: readonly SharedSet[], byDistance: boolean): boolean =>
  byDistance || sets.some(({ meters }) => meters !== null);

const total = (values: readonly (number | null)[]): number =>
  values.reduce<number>((sum, value) => sum + (value ?? 0), 0);

export interface BestSetOptions {
  /** The exercise is logged by distance. */
  byDistance: boolean;
  hideWeights: boolean;
  /** Only the warm-ups count, for a workout of nothing else. */
  warmups?: boolean;
}

/** The best set, warm-ups aside; null when nothing counts. Cardio adds up its time and distance. */
export function bestSetOf(all: readonly SharedSet[], options: BestSetOptions): BestSet | null {
  if (isCardio(all, options.byDistance)) {
    const seconds = total(all.map((set) => set.seconds));
    const meters = total(all.map((set) => set.meters));
    return seconds === 0 && meters === 0 ? null : { kind: 'cardio', seconds, meters };
  }
  const sets = all.filter(options.warmups ? isDoneWarmup : isWorkSet);
  const weighted = bestWeighted(sets);
  if (weighted)
    return options.hideWeights
      ? { kind: 'reps', reps: weighted.reps }
      : { kind: 'weighted', ...weighted };
  const labelled = most(
    sets.filter((set) => set.weight_text !== null),
    (set) => set.reps ?? 0,
  );
  if (labelled) return { kind: 'label', label: labelled.weight_text!, reps: labelled.reps };
  const repeated = sets.flatMap(({ reps }) => (reps === null ? [] : [reps]));
  if (repeated.length > 0) return { kind: 'reps', reps: Math.max(...repeated) };
  const held = sets.flatMap(({ seconds }) => (seconds === null ? [] : [seconds]));
  return held.length > 0 ? { kind: 'timed', seconds: Math.max(...held) } : null;
}
