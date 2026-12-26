import type { ProgressionRule } from './progression-rule.js';
import type { SessionResult } from './rule-sessions.js';

/** What a reset leaves of the weight or the time: 10 % comes off. */
export const RESET_SHARE = 0.9;

/**
 * The missed sessions in a row after which each rule resets. Greyskull's open last set makes a miss
 * a clear sign, so it does not wait for more; no rule never resets.
 */
export const MISS_LIMITS: Readonly<Record<ProgressionRule, number>> = {
  none: 0,
  linear: 3,
  double: 3,
  greyskull: 1,
  time: 3,
};

/**
 * The missed sessions in a row once a session came out as `result`, with `run` of them before it. A
 * run that got to the limit was answered with a reset, and the session after it starts a new one.
 */
export function missRunAfter(run: number, result: SessionResult, limit: number): number {
  if (result === 'hit') return 0;
  const before = run >= limit ? 0 : run;
  return result === 'miss' ? before + 1 : before;
}
