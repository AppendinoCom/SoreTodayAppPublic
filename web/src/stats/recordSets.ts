import type { RecordKind } from '../api/types';
import { oneRepMaxOf } from './oneRepMax';

/** What a set is judged by. */
interface Lifted {
  type: string;
  weight: number | null;
  reps: number | null;
}

/** The first set that is worth the most; null where none is worth anything. */
function bestOf<S extends Lifted>(sets: readonly S[], worth: (set: S) => number): S | null {
  const most = Math.max(0, ...sets.map(worth));
  return most > 0 ? (sets.find((set) => worth(set) === most) ?? null) : null;
}

const maxOf = ({ weight, reps }: Lifted): number =>
  weight === null || reps === null ? 0 : (oneRepMaxOf(weight, reps) ?? 0);

/**
 * The sets that are the records of these `kinds` their workout beat (the app's `_recordSets`): the
 * heaviest, with the most reps of equally heavy ones, and the one the best estimated 1RM is of. The
 * other kinds are of the whole exercise, or say themselves which set they are.
 */
export function recordSetsOf<S extends Lifted>(
  sets: readonly S[],
  kinds: readonly RecordKind[],
): ReadonlySet<S> {
  const work = sets.filter(({ type }) => type !== 'warmup');
  const heaviest = Math.max(0, ...work.map(({ weight }) => weight ?? 0));
  const heavy = work.filter(({ weight }) => weight === heaviest && heaviest > 0);
  const found = [
    // One more, so that a weight without reps counts too.
    kinds.includes('weight') && bestOf(heavy, ({ reps }) => (reps ?? 0) + 1),
    kinds.includes('oneRepMax') && bestOf(work, maxOf),
  ];
  return new Set(found.filter((set) => set !== false && set !== null));
}
