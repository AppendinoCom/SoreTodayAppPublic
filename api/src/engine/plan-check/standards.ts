import {
  MAJOR_MUSCLES,
  MINOR_MUSCLES,
  standardFor,
  weeklyRange,
  type ExperienceLevel,
  type TrainingAim,
  type TrainingGoal,
} from '../stats/muscle-load.js';
import type { Band, CheckStatus } from './finding.js';

/**
 * What a goal and a level ask of a plan (`app/lib/domain/analysis/plan_standards.dart`). The
 * weekly sets of a muscle are the ones the statistics grade by (`muscle-load.ts`). Pinned by
 * `fixtures/plan-check.json`.
 */
export interface PlanStandard {
  /** Weekly sets under which a big muscle gets too little to grow well. */
  holdsBackBelow: number;
  /** Days a week a big muscle should be trained on. */
  minDaysPerMuscle: number;
  /** Sets of one muscle in one session past which more does little. */
  sessionMuscleCap: number;
  /** Work sets in a session past which it gets long and sloppy. */
  sessionWorkSets: number;
  /**
   * Direct weekly sets of a main lift and the days it is trained on; null where the goal does not
   * grade the lifts. Where it does, muscle volume is graded up to "worth a look" only.
   */
  keyLifts: { sets: number; days: number } | null;
  /** The most of the working sets that may be five reps or fewer. */
  maxHeavyShare: number | null;
  /** The least of the sets of compound lifts that should be. */
  minHeavyShare: number | null;
}

/** Big ones first. */
export const GRADED_MUSCLES: readonly string[] = [...MAJOR_MUSCLES, ...MINOR_MUSCLES];

/** Slow enough to recover that hard training on two days in a row is worth a look. */
export const SLOW_MUSCLES: readonly string[] = [...MAJOR_MUSCLES, 'Glutes', 'Lower Back'];

type Row = Omit<PlanStandard, 'holdsBackBelow'>;

const growth = (sessionMuscleCap: number, sessionWorkSets: number): Row => ({
  minDaysPerMuscle: 2,
  sessionMuscleCap,
  sessionWorkSets,
  keyLifts: null,
  maxHeavyShare: 0.5,
  minHeavyShare: null,
});

const strength = (cap: number, workSets: number, sets: number, heavy: number | null): Row => ({
  minDaysPerMuscle: 1,
  sessionMuscleCap: cap,
  sessionWorkSets: workSets,
  keyLifts: { sets, days: 2 },
  maxHeavyShare: null,
  minHeavyShare: heavy,
});

const fitness = (minDaysPerMuscle: number, cap: number, workSets: number): Row => ({
  minDaysPerMuscle,
  sessionMuscleCap: cap,
  sessionWorkSets: workSets,
  keyLifts: null,
  maxHeavyShare: 0.4,
  minHeavyShare: null,
});

const FITNESS: Record<ExperienceLevel, Row> = {
  beginner: fitness(1, 8, 18),
  intermediate: fitness(2, 10, 22),
  advanced: fitness(2, 11, 26),
};

const TABLE: Record<TrainingGoal, Record<ExperienceLevel, Row>> = {
  buildMuscle: {
    beginner: growth(10, 22),
    intermediate: growth(11, 26),
    advanced: growth(12, 30),
  },
  getStronger: {
    beginner: strength(10, 20, 3, null),
    intermediate: strength(11, 24, 4, 0.25),
    advanced: strength(12, 28, 5, 0.3),
  },
  generalFitness: FITNESS,
  loseFat: FITNESS,
};

export const planStandardFor = (aim: TrainingAim): PlanStandard => ({
  ...TABLE[aim.goal][aim.level],
  holdsBackBelow: standardFor(aim).holdsBackBelow,
});

/** Who a plan is checked for. */
export interface CheckSettings extends TrainingAim {
  /** Minutes a session may take; null until the lifter says so. */
  sessionMinutes: number | null;
  /** Whether effort is tracked where the plan does not say; no targets are then just as meant. */
  tracksEffort: boolean;
}

/** The weekly sets a graded muscle should get. */
export function weeklyBandOf(muscle: string, aim: TrainingAim): Band {
  const range = weeklyRange(muscle, aim);
  return range === null ? { min: null, max: null } : { min: range[0], max: range[1] };
}

/** A goal that grades its lifts first never holds a plan back over muscle volume. */
export const capForGoal = (status: CheckStatus, { keyLifts }: PlanStandard): CheckStatus =>
  keyLifts !== null && status === 'holdingBack' ? 'worthALook' : status;
