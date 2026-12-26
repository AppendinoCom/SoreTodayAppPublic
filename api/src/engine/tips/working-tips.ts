import { projectedWeight } from '../loads/epley.js';
import { repRangeOf, sameRange } from '../plan/rep-target.js';
import { rirOf } from './deload-week.js';
import { bestSet } from './exercise-history.js';
import { easedHistoryTip, easedSessionTip } from './readiness-tips.js';
import { ASSUMED_RIR, lastDoneBefore, sessionTip } from './session-tip.js';
import type { SetTip, TipReason } from './tip.js';
import {
  deloadShare,
  markedDeloadShare,
  targetRirOf,
  tipFor,
  type TipContext,
} from './tip-context.js';
import { warmupRatio } from './warmup-tips.js';

/** A heavier weight from history is at most this many steps up at once (10 kg, 20 lb). */
const MAX_INCREASE_STEPS = 4;

/**
 * The tips of the working sets (the app's `working_tips.dart`), for each in this order: an easy
 * week; what the previous working set of today says; what the best earlier performance says, raised
 * when today's warm-ups ask for even more; what today's warm-ups say alone.
 */
export function workingTips(context: TipContext): (SetTip | null)[] {
  const history = context.working.map((_, index) =>
    easedHistoryTip(context, index, historyTip(context, index)),
  );
  if (context.isDeload) return history;
  const first = history[0]?.weight ?? null;
  if (context.isIntro) {
    const ratio = warmupRatio(context, first);
    return history.map((_, index) => introTip(context, index, ratio));
  }
  // After a break or on a Readiness day nothing from history or the warm-ups raises a weight.
  const isHeld = context.breakDays !== null || context.eased;
  const synced = isHeld ? history : syncedToHeaviest(context, history);
  const ratio = isHeld ? null : warmupRatio(context, synced[0]?.weight ?? null);
  return synced.map(
    (tip, index) =>
      easedSessionTip(context, sessionTip(context, index)) ??
      withWarmups(context, index, tip, ratio),
  );
}

/** The Epley weight for `top` reps, at least one step and at most four over `weight`. */
function increased({ grid }: TipContext, weight: number, reps: number, top: number): number {
  const asked = projectedWeight(weight, reps, top) - weight;
  const increase = Math.min(Math.max(asked, grid.step), MAX_INCREASE_STEPS * grid.step);
  const next = grid.nearest(weight + increase);
  return next > weight ? next : grid.above(weight);
}

/** From the best earlier performance of the set. */
function historyTip(context: TipContext, index: number): SetTip | null {
  const { grid, week } = context;
  const best = bestSet(context.history, index);
  const reps = best?.reps ?? 0;
  if (best === null || best.weight === null || reps <= 0) return null;
  const set = context.working[index]!;
  const weight = best.weight;
  const tip = (reason: TipReason, says: Parameters<typeof tipFor>[3] = {}) =>
    tipFor(set, index, reason, { weight, baseWeight: weight, baseReps: reps, ...says });
  if (context.isDeload) {
    const rir = targetRirOf(context, index);
    const factor = week.kind === 'deload' ? markedDeloadShare(rir) : deloadShare(rir);
    return tip('deload', { weight: grid.nearest(weight * factor), factor });
  }
  if (context.breakDays !== null) return tip('afterBreak');
  const range = repRangeOf(set['reps']);
  if (range === null) return null;
  const { min: low, max: top } = range;
  if (reps >= top)
    return tip('historyIncrease', {
      ...{ weight: increased(context, weight, reps, top), repsOff: reps - top },
    });
  if (reps < low) {
    const next = grid.nearest(weight - grid.step);
    const lighter = next < weight ? next : (grid.below(weight) ?? weight);
    return tip('historyDecrease', { weight: lighter, repsOff: reps - low });
  }
  return tip('aimHigher', { repsMin: top, repsMax: top });
}

/**
 * A set of an intro week: the weight of the set before it today, or of its best earlier
 * performance, and nothing heavier; lighter only when today's set before it fell under its range.
 * Never trained before: a starting weight from today's warm-ups.
 */
function introTip(context: TipContext, index: number, ratio: number | null): SetTip | null {
  const session = sessionTip(context, index);
  if (session?.reason === 'sessionDecrease') return session;
  const before = lastDoneBefore(context, index) ?? bestSet(context.history, index);
  const weight = before?.weight ?? 0;
  if (weight <= 0) return withWarmups(context, index, null, ratio);
  const says = { weight, baseWeight: weight, baseReps: before?.reps ?? null };
  return tipFor(context.working[index]!, index, 'intro', says);
}

/**
 * When every working set goes to failure in the same rep range, all of them take the heaviest
 * weight suggested for any: the first is then heavy enough, and the later ones get fewer reps.
 */
function syncedToHeaviest(
  { working }: TipContext,
  tips: readonly (SetTip | null)[],
): readonly (SetTip | null)[] {
  const range = repRangeOf(working[0]?.['reps']);
  const weights = tips.flatMap((tip) => tip?.weight ?? []);
  if (working.length < 2 || range === null || weights.length < tips.length) return tips;
  const isAlike = working.every(
    (set) => rirOf(set) === 0 && sameRange(repRangeOf(set['reps']), range),
  );
  if (!isAlike) return tips;
  const weight = Math.max(...weights);
  return tips.map((tip, index) => {
    if (tip === null || (tip.weight ?? 0) >= weight) return tip;
    const { baseWeight, baseReps } = tip;
    return tipFor(working[index]!, index, 'syncedToHeaviest', { weight, baseWeight, baseReps });
  });
}

/**
 * Brings into a tip from history how much heavier or lighter than suggested the warm-ups went. A
 * change history already makes is only ever raised; without one, a change over 5 % counts, and a
 * first set never trained starts from the warm-ups alone.
 */
function withWarmups(
  context: TipContext,
  index: number,
  tip: SetTip | null,
  ratio: number | null,
): SetTip | null {
  if (ratio === null) return tip;
  const { grid, projected } = context;
  const set = context.working[index]!;
  const best = bestSet(context.history, index)?.weight ?? null;
  const scaled = (reason: TipReason, weight: number) =>
    tipFor(set, index, reason, {
      ...{ weight, baseWeight: best, baseReps: tip?.baseReps ?? null, factor: ratio },
    });
  if (best === null) {
    const isFirst = tip === null && index === 0 && projected !== null;
    return isFirst ? scaled('warmupBased', grid.nearest(projected * ratio)) : tip;
  }
  const asked = grid.nearest(best * ratio);
  if (tip !== null && tip.reason !== 'aimHigher') {
    const raises = tip.reason !== 'historyDecrease' && asked > (tip.weight ?? 0);
    return raises ? scaled('warmupIncrease', asked) : tip;
  }
  const weight = careful(context, index, best, asked);
  if (Math.abs(weight - best) / best <= 0.05) return tip;
  return scaled(weight > best ? 'warmupIncrease' : 'warmupDecrease', weight);
}

/** At RIR 2, or without a target, nine tenths of the change the warm-ups ask for. */
function careful({ grid, working }: TipContext, index: number, best: number, asked: number) {
  const rir = rirOf(working[index]) ?? ASSUMED_RIR;
  return rir === 2 ? grid.nearest(best + (asked - best) * 0.9) : asked;
}
