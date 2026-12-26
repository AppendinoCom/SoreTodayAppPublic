import type { PlannedSet } from '../plan/planned-sets.js';
import { repRangeOf } from '../plan/rep-target.js';
import type { DoneSet } from '../workout/sheet-types.js';
import { difficultyOf, harderThan, placeOf, type ChoiceScale } from './choice-scale.js';

/** Progress on a list a load is picked from (the app's `choice_progress.dart`). */

/** The sets of one workout. */
export interface ChoiceSession<S extends LabelledSet = LabelledSet> {
  sets: readonly S[];
}

export type LabelledSet = Pick<DoneSet, 'type' | 'weightText' | 'reps'>;

/** One set logged at a value of the list, by its name now. */
export interface ChoiceSet<T> {
  label: string;
  /** 0 for the easiest value of the list, one more for each harder one. */
  difficulty: number;
  reps: number | null;
  session: T;
}

/** The work sets that name a value; one typed before the list, or since removed, has no place. */
const choiceSetsOf = <T extends ChoiceSession>(session: T, scale: ChoiceScale): ChoiceSet<T>[] =>
  session.sets.flatMap(({ type, weightText, reps }) => {
    const at = placeOf(scale.values, weightText);
    const difficulty = difficultyOf(scale, weightText);
    if (type === 'warmup' || at === null || difficulty === null) return [];
    return [{ label: scale.values[at]!.label, difficulty, reps, session }];
  });

/** The harder of two sets; of equally hard ones the one with more reps, then the earlier. */
function harder<T>(best: ChoiceSet<T> | null, set: ChoiceSet<T>): ChoiceSet<T> {
  if (best === null || set.difficulty > best.difficulty) return set;
  if (set.difficulty < best.difficulty) return best;
  return (set.reps ?? 0) > (best.reps ?? 0) ? set : best;
}

const hardestOf = <T>(sets: readonly ChoiceSet<T>[]): ChoiceSet<T> | null =>
  sets.reduce<ChoiceSet<T> | null>(harder, null);

/** The hardest set of each session; one without a set on the list is left out. */
export const choiceProgressOf = <T extends ChoiceSession>(
  sessions: readonly T[],
  scale: ChoiceScale,
): ChoiceSet<T>[] => sessions.flatMap((session) => hardestOf(choiceSetsOf(session, scale)) ?? []);

/** The hardest value ever used, and the most reps done at each value, the hardest first. */
export function choiceRecordsOf<T extends ChoiceSession>(
  sessions: readonly T[],
  scale: ChoiceScale,
): { hardest: ChoiceSet<T> | null; mostReps: ChoiceSet<T>[] } {
  const sets = sessions.flatMap((session) => choiceSetsOf(session, scale));
  const best = new Map<number, ChoiceSet<T>>();
  for (const set of sets) best.set(set.difficulty, harder(best.get(set.difficulty) ?? null, set));
  return {
    hardest: hardestOf(sets),
    mostReps: [...best.values()].toSorted((a, b) => b.difficulty - a.difficulty),
  };
}

/** A suggestion to move one step harder on the list. */
export interface ChoiceTip {
  /** The value to try. */
  value: string;
  /** The value last time's set was done at, and the reps done there. */
  from: string;
  reps: number;
}

/**
 * The next harder value for a working set whose last time (`previous`) reached the top of its
 * planned reps with some to spare: a logged RIR of at least one, or none logged. On an assistance
 * ladder the hardest value is no band at all; past it the lifter adds weight.
 */
export function choiceTipOf(
  scale: ChoiceScale,
  planned: PlannedSet | null,
  previous: Pick<DoneSet, 'weightText' | 'reps' | 'rir'> | null,
): ChoiceTip | null {
  if (planned?.type !== 'working' || previous === null) return null;
  const { weightText, reps, rir } = previous;
  const top = repRangeOf(planned['reps'])?.max ?? null;
  if (top === null || reps === null || reps < top || (rir ?? 1) < 1) return null;
  const next = harderThan(scale, weightText);
  return next === null ? null : { value: next.label, from: weightText ?? '', reps };
}
