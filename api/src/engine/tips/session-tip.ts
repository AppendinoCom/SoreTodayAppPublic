import { projectedWeight } from '../loads/epley.js';
import { repRangeOf, sameRange, type RepRange } from '../plan/rep-target.js';
import type { DoneSet } from '../workout/sheet-types.js';
import { rirOf } from './deload-week.js';
import { bestSet } from './exercise-history.js';
import type { SetTip } from './tip.js';
import { doneToday, tipFor, type TipContext } from './tip-context.js';

/** The target RIR assumed for a working set that names none: it makes its tips a little careful. */
export const ASSUMED_RIR = 2;
/** A weight lowered inside a workout never goes under this share of the weight just used. */
const SESSION_FLOOR = 0.8;

type Done = DoneSet & { weight: number; reps: number };

/** The last working set logged today before `index`, with a weight and reps. */
export function lastDoneBefore(context: TipContext, index: number): Done | null {
  for (let at = index - 1; at >= 0; at -= 1) {
    const done = doneToday(context, 'working', at);
    if (done !== null && done.reps !== null && done.reps > 0) return done as Done;
  }
  return null;
}

/** Over the range: the Epley weight for its top, a little less at RIR 2 or more, at least a step. */
function heavier({ grid }: TipContext, done: Done, top: number, rir: number): number {
  const careful = rir >= 2 ? 1 - rir * 0.025 : 1;
  const next = grid.nearest(projectedWeight(done.weight, done.reps, top) * careful);
  return next > done.weight ? next : grid.above(done.weight);
}

/** Under the range: a step per missing rep on a compound lift, half of it on an isolation one. */
function lighter({ grid, isCompound }: TipContext, { weight, reps }: Done, low: number): number {
  const perRep = isCompound ? grid.step : grid.step / 2;
  let next = grid.nearest(weight - (low - reps) * perRep);
  // Half a step for one missing rep must not round back to the same weight.
  if (next >= weight) next = grid.below(weight) ?? weight;
  return Math.max(next, Math.min(weight, grid.nearest(weight * SESSION_FLOOR)));
}

/**
 * What the working set logged before `index` today says about it (the app's `_sessionTip`): over
 * its range heavier, under it lighter, inside it the same weight, a step up once the top was hit.
 * Only between sets of one rep range: a top set says nothing direct about a back-off set.
 */
export function sessionTip(context: TipContext, index: number): SetTip | null {
  const previous = lastDoneBefore(context, index);
  const set = context.working[index]!;
  const range = repRangeOf(set['reps']);
  if (previous === null || range === null) return null;
  if (!sameRange(repRangeOf(context.working[previous.index]?.['reps']), range)) return null;
  return judged(context, index, previous, range);
}

function judged(context: TipContext, index: number, done: Done, range: RepRange): SetTip {
  const set = context.working[index]!;
  const { weight, reps } = done;
  const { min: low, max: top } = range;
  const from = { baseWeight: weight, baseReps: reps };
  if (reps > top) {
    const next = heavier(context, done, top, rirOf(set) ?? ASSUMED_RIR);
    return tipFor(set, index, 'sessionIncrease', { ...from, weight: next, repsOff: reps - top });
  }
  if (reps < low) {
    const next = lighter(context, done, low);
    return tipFor(set, index, 'sessionDecrease', { ...from, weight: next, repsOff: reps - low });
  }
  const best = bestSet(context.history, index)?.weight ?? null;
  if (best !== null && weight > best)
    return tipFor(set, index, 'sessionCarry', { ...from, weight, baseWeight: best });
  if (reps === top)
    return tipFor(set, index, 'sessionTopHit', { ...from, weight: context.grid.above(weight) });
  return tipFor(set, index, 'aimHigher', { ...from, weight, repsMin: top, repsMax: top });
}
