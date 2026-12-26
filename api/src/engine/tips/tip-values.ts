import type { DoneSet } from '../workout/sheet-types.js';
import type { SetTip } from './tip.js';

/** What following a tip comes to in the fields of a set. */
export interface TipValues {
  weight: number | null;
  weightText: string | null;
  reps: number | null;
  seconds: number | null;
}

/** Something to load, hold or count: a tip that names none of it has nothing to say on a set. */
export const hasTarget = ({ weight, seconds, repsMin, repsMax, rule }: SetTip): boolean =>
  weight !== null ||
  seconds !== null ||
  (repsMin !== null && (rule !== null || repsMin === repsMax));

/**
 * The reps of last time brought into what the tip aims for. A set never done starts at the least it
 * asks for, so that following the tip never logs a weight without reps.
 */
function countOf(tip: SetTip, last: number | null): number | null {
  const { repsMin, repsMax, orMore, baseReps } = tip;
  const done = baseReps ?? last;
  if (repsMin === null || repsMax === null) return last;
  if (repsMin === repsMax && !orMore) return repsMax;
  if (done === null) return repsMin;
  return Math.min(Math.max(done, repsMin), orMore ? Infinity : repsMax);
}

/**
 * The values a set is filled with to follow its tip, over those of `earlier`, the best earlier set
 * of its place. The tip's weight or time as it is; its reps where it names one number, else the
 * reps done last time brought into the range. A hold keeps the time its plan asks for.
 */
export function tipValues(
  tip: SetTip,
  earlier: DoneSet | null,
  holdSeconds: number | null,
): TipValues {
  // An exercise logged by time has its seconds where others have the weight.
  if (tip.seconds !== null)
    return { weight: tip.seconds, weightText: null, reps: null, seconds: null };
  const load =
    tip.weight === null
      ? { weight: earlier?.weight ?? null, weightText: earlier?.weightText ?? null }
      : { weight: tip.weight, weightText: null };
  if (tip.type === 'hold')
    return { ...load, reps: null, seconds: holdSeconds ?? earlier?.seconds ?? null };
  return { ...load, reps: countOf(tip, earlier?.reps ?? null), seconds: null };
}
