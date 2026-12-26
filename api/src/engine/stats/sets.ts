/** A logged set as the statistics read it. */
export interface SetFacts {
  type: string;
  weight: number | null;
  weightText: string | null;
  reps: number | null;
  seconds: number | null;
  meters: number | null;
}

/**
 * Everything but a warm-up, once something was done in it (the app's `isWorkSet`). A distance
 * counts on its own; a time counts on its own only for a set that is not a static hold (a hold
 * extends the set before it).
 */
export function isWorkSet(set: SetFacts): boolean {
  return (
    set.type !== 'warmup' &&
    (set.reps !== null ||
      set.weight !== null ||
      set.weightText !== null ||
      set.meters !== null ||
      (set.seconds !== null && set.type !== 'hold'))
  );
}

/** Kinds of set that continue the one before them and count half for muscle volume. */
const CONTINUING_SET_TYPES = new Set(['drop', 'partial', 'hold', 'myoRep', 'extension']);

/**
 * How much of one set counts for muscle volume (the app's `setCredit`): a working set whole,
 * whether or not it went to failure; a set that continues the one before it (a drop, partials, a
 * hold, a myo-rep, an extension) half; a warm-up, a set with nothing logged and a set that covered
 * a distance (a run or a row trains no muscle set by set) nothing. A kind a newer app added counts
 * as a working set.
 */
export function setCredit(set: SetFacts): number {
  if (!isWorkSet(set) || set.meters !== null) return 0;
  return CONTINUING_SET_TYPES.has(set.type) ? 0.5 : 1;
}

/** Whether a set counts towards muscle volume at all (its {@link setCredit} is above 0). */
export function isMuscleSet(set: SetFacts): boolean {
  return setCredit(set) > 0;
}

/** Weight times reps; nothing without both. */
export function setVolume(set: SetFacts): number {
  if (set.weight === null || set.reps === null || set.weight <= 0 || set.reps <= 0) return 0;
  return set.weight * set.reps;
}
