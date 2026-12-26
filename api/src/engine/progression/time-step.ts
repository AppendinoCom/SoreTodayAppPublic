import type { PlannedSet } from '../plan/planned-sets.js';
import type { DoneSet } from '../workout/sheet-types.js';
import { MISS_LIMITS, missRunAfter, RESET_SHARE } from './miss-run.js';
import { targetsOf, type RuleSession } from './rule-sessions.js';
import type { RuleOutcome, RuleStep } from './rule-step.js';

/** How much longer a hold gets, and what times are rounded to. */
const STEP_SECONDS = 5;

/** A workout logs a timed exercise in the field of the weight, other sources in the seconds. */
const secondsOf = ({ seconds, weight }: DoneSet): number => seconds ?? weight ?? 0;

/** In whole seconds, a part of one dropped: the session the target comes from has to reach it. */
function shortestHold(session: RuleSession | undefined, count: number): number {
  const holds = session?.done(count).map(secondsOf) ?? [];
  return holds.length === 0 ? 0 : Math.floor(Math.min(...holds));
}

/** After a reset: at least one step shorter, which rounding could lose, but never down to nothing. */
function shortened(seconds: number): number {
  const rounded = Math.round((seconds * RESET_SHARE) / STEP_SECONDS) * STEP_SECONDS;
  return Math.max(STEP_SECONDS, Math.min(rounded, seconds - STEP_SECONDS));
}

/**
 * What adding time asks for after `sessions`, oldest first (the app's `timeStep`). The target is
 * not stored: it begins at the plan's time or, where the plan names none, at the shortest hold of
 * the first session, and is followed from there; null when that says nothing either. A session is
 * never held to less than the plan, so a plan made harder counts at once.
 */
export function timeStep(
  working: readonly PlannedSet[],
  sessions: readonly RuleSession[],
): RuleStep | null {
  const planned = targetsOf(working, 'min')?.[0] ?? null;
  let next = planned ?? shortestHold(sessions[0], working.length);
  if (next <= 0) return null;

  const missLimit = MISS_LIMITS.time;
  let baseSeconds = next;
  let misses = 0;
  let outcome: RuleOutcome = 'timeHold';
  for (const session of sessions) {
    const asked = Math.max(next, planned ?? 0);
    const result = session.judge(working.length, (set) => secondsOf(set) >= asked);
    misses = missRunAfter(misses, result, missLimit);
    const isReset = result === 'miss' && misses === missLimit;
    outcome = result === 'hit' ? 'timeUp' : isReset ? 'timeReset' : 'timeHold';
    next = result === 'hit' ? asked + STEP_SECONDS : isReset ? shortened(asked) : asked;
    baseSeconds = asked;
  }
  return {
    rule: 'time',
    ...{ outcome, seconds: next, baseSeconds, misses, missLimit },
    ...{ weight: null, baseWeight: null, repsMin: null, repsMax: null, reached: null },
  };
}
