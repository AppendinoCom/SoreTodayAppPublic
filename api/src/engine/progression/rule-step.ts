import type { ProgressionRule } from './progression-rule.js';

/** What a progression rule concluded from the last session (the app's `RuleOutcome`). */
export const RULE_OUTCOMES = [
  /** Every target reached: one step heavier. */
  'up',
  /** Greyskull: the last set made 10 reps or more, two steps heavier. */
  'doubleUp',
  /** Double progression: the same weight, one more rep than the weakest set. */
  'climb',
  /** A miss: the same weight again. */
  'hold',
  /** Too many misses: 10 % lighter. */
  'reset',
  /** Without a weight: one more rep, or the same reps again. */
  'repsUp',
  'repsHold',
  /** A timed exercise: longer, the same time again, or 10 % shorter. */
  'timeUp',
  'timeHold',
  'timeReset',
] as const;
export type RuleOutcome = (typeof RULE_OUTCOMES)[number];

/** What a rule asks for in the next session, and why. Kilograms. */
export interface RuleStep {
  rule: ProgressionRule;
  outcome: RuleOutcome;
  /** Null for an exercise without a weight. */
  weight: number | null;
  /** The weight of the last session. */
  baseWeight: number | null;
  /** The reps to aim for, when the rule sets them; null keeps the plan's. */
  repsMin: number | null;
  repsMax: number | null;
  seconds: number | null;
  /** The time held in the last session. */
  baseSeconds: number | null;
  /** The reps that earned the step: what every set reached, or Greyskull's last set made. */
  reached: number | null;
  /** Missed sessions in a row, the last one included. */
  misses: number;
  /** After how many missed sessions in a row the rule resets. */
  missLimit: number | null;
}

/** The outcome raises what the lifter does. */
export const isIncrease = (outcome: RuleOutcome): boolean =>
  outcome === 'up' || outcome === 'doubleUp' || outcome === 'repsUp' || outcome === 'timeUp';

/** The outcome takes something off. */
export const isReset = (outcome: RuleOutcome): boolean =>
  outcome === 'reset' || outcome === 'timeReset';
