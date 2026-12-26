import type { WeekKind } from '../plan/week-kind.js';
import type { RuleStep } from '../progression/rule-step.js';

/** Why a set is suggested the way it is (the app's `TipReason`); the client words it. */
export const TIP_REASONS = [
  /** A warm-up: a share of the first working weight, or as the lifter did it before. */
  'warmup',
  'warmupHistory',
  /** Rescaled because an earlier warm-up of today was more than 10 % off its tip. */
  'warmupAdjusted',
  /** Last time the top of the range was reached, or the reps fell under it. */
  'historyIncrease',
  'historyDecrease',
  /** Inside the range: the same weight, aim for the top. */
  'aimHigher',
  /** Every working set goes to failure in one range: all take the heaviest weight. */
  'syncedToHeaviest',
  /** From the working set before it today: over the range, its top exactly, kept, under it. */
  'sessionIncrease',
  'sessionTopHit',
  'sessionCarry',
  'sessionDecrease',
  /** Today's warm-ups went more than 10 % off their tips, or are all there is to go by. */
  'warmupIncrease',
  'warmupDecrease',
  'warmupBased',
  'deload',
  /** The first training after a break, or an intro week: the weight of before. */
  'afterBreak',
  'intro',
  /** A set extension: its weight follows the set before it. */
  'derived',
  /** What the exercise's progression rule asks for. */
  'rule',
  /** Kept at last time's, or lighter, for the day's Readiness. */
  'readinessHold',
  'readinessLighter',
  /** The plan gives the load as a percentage of the lifter's one-rep max. */
  'percent',
] as const;
export type TipReason = (typeof TIP_REASONS)[number];

/** How a workout is eased for the day's Readiness (the app's `ReadinessEase`). */
export type ReadinessEase = 'none' | 'hold' | 'lighter';

/** The suggestion for one planned set. Kilograms. */
export interface SetTip {
  type: string;
  /** Place among the sets of its type of the slot, from 0. */
  index: number;
  reason: TipReason;
  weight: number | null;
  /** The reps to aim for; both the same for a single number. */
  repsMin: number | null;
  repsMax: number | null;
  rir: number | null;
  /** The weight the tip starts from, and the reps done at it. */
  baseWeight: number | null;
  baseReps: number | null;
  /** How far those reps were outside the range: over its top, or (negative) under its bottom. */
  repsOff: number | null;
  /** The multiplier behind the weight: a share, or the done-to-suggested ratio of the warm-ups. */
  factor: number | null;
  /** The time to hold, for an exercise logged by time. */
  seconds: number | null;
  /** The reps are a minimum: as many as possible. */
  orMore: boolean;
  /** The progression rule behind the tip, also when its increase is held back. */
  rule: RuleStep | null;
  /** The planned percentage behind the weight (`75-80`), and the one-rep max it counts from. */
  percent: string | null;
  oneRepMax: number | null;
}

/** The suggestions for a slot, and what to tell the lifter about the day as a whole. */
export interface SlotTips {
  /** One entry per planned set, in plan order; null where nothing can be suggested. */
  sets: (SetTip | null)[];
  /** The highest target RIR of the working sets in an easy week, when the plan sets one. */
  deloadRir: number | null;
  /** The week is a deload or an intro one: the effort target is a limit, not a goal. */
  easyWeek: Exclude<WeekKind, 'normal'> | null;
  /** Days since the lifter last trained, when it is a break. */
  breakDays: number | null;
}

export const NO_TIPS: SlotTips = { sets: [], deloadRir: null, easyWeek: null, breakDays: null };
