import { bestUnloadedSet } from './exercise-history.js';
import type { SetTip } from './tip.js';
import { tipFor, type TipContext } from './tip-context.js';

/**
 * The working tips of a bodyweight exercise where the weighted rules have nothing to say because
 * the set was done with no added weight (the app's `withBodyweightTips`): one rep more than the
 * set's best, the same reps after a break or on a Readiness day, nothing in an easy week.
 */
export function withBodyweightTips(
  context: TipContext,
  working: readonly (SetTip | null)[],
): (SetTip | null)[] {
  return working.map((tip, index) =>
    tip === null && context.easyWeek === null ? repsTip(context, index) : tip,
  );
}

function repsTip(context: TipContext, index: number): SetTip | null {
  const reps = bestUnloadedSet(context.history, index)?.reps ?? 0;
  if (reps <= 0) return null;
  const isBreak = context.breakDays !== null;
  const again = isBreak || context.eased;
  const target = again ? reps : reps + 1;
  const reason = !again ? 'aimHigher' : isBreak ? 'afterBreak' : 'readinessHold';
  const says = { repsMin: target, repsMax: target, baseReps: reps };
  return tipFor(context.working[index]!, index, reason, says);
}
