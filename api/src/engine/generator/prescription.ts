import type { TrainingGoal } from '../cardio/prefs.js';
import {
  equipmentClassOf,
  isCompoundFamily,
  movementOf,
  type RankedExercise,
} from '../library/movement.js';
import type { PlannedSet } from '../plan/planned-sets.js';
import type { RepRange } from '../plan/rep-target.js';
import type { ProgressionRule } from '../progression/progression-rule.js';

/**
 * How a goal trains (the app's `goal_prescription.dart`): reps, rest, effort and sets for the big
 * lifts and for the small ones, and how much weekly work a muscle should get.
 */

export const LEVELS = ['beginner', 'intermediate', 'advanced'] as const;
export type Level = (typeof LEVELS)[number];

interface LiftPrescription {
  reps: RepRange;
  rest: number;
  /** Reps to leave in reserve, used only when the lifter wants RIR. */
  rir: number;
}

export interface GoalPrescription {
  compound: LiftPrescription;
  isolation: LiftPrescription;
  /** Working sets an exercise gets when the time allows, and at most. */
  defaultSets: number;
  maxSets: number;
  /** Hard sets a week a trained muscle should get. */
  weeklySets: number;
  /** How the weight moves from one session to the next. */
  rule: ProgressionRule;
}

/** Fewest working sets an exercise of a Smart workout is planned with. */
export const MIN_SETS = 2;

const lift = (min: number, max: number, rest: number, rir: number): LiftPrescription => ({
  reps: { min, max },
  rest,
  rir,
});

const BY_GOAL: Readonly<Record<TrainingGoal, GoalPrescription>> = {
  getStronger: {
    compound: lift(3, 6, 180, 2),
    isolation: lift(6, 10, 90, 1),
    ...{ defaultSets: 3, maxSets: 5, weeklySets: 10, rule: 'linear' },
  },
  buildMuscle: {
    compound: lift(6, 10, 120, 2),
    isolation: lift(10, 15, 75, 1),
    ...{ defaultSets: 3, maxSets: 4, weeklySets: 12, rule: 'double' },
  },
  generalFitness: {
    compound: lift(8, 12, 90, 3),
    isolation: lift(12, 15, 60, 2),
    ...{ defaultSets: 3, maxSets: 3, weeklySets: 8, rule: 'double' },
  },
  loseFat: {
    compound: lift(10, 15, 60, 2),
    isolation: lift(12, 20, 45, 1),
    ...{ defaultSets: 3, maxSets: 3, weeklySets: 8, rule: 'double' },
  },
};

const easier = (each: LiftPrescription): LiftPrescription => ({ ...each, rir: each.rir + 1 });

/**
 * Heavy, few reps and long rests to get stronger; the middle range to build muscle; lighter, more
 * reps and brisk rests for fitness and fat loss. A beginner does a little less and learns the lifts
 * with a few more reps, an advanced lifter does a little more.
 */
export function prescriptionFor(goal: TrainingGoal, level: Level): GoalPrescription {
  const base = BY_GOAL[goal];
  const { compound, isolation, defaultSets, maxSets, weeklySets } = base;
  if (level === 'intermediate') return base;
  if (level === 'advanced')
    return { ...base, maxSets: maxSets + 1, weeklySets: Math.round(weeklySets * 1.3) };
  const reps = goal === 'getStronger' ? { min: 5, max: 8 } : compound.reps;
  return {
    ...base,
    compound: easier({ ...compound, reps }),
    isolation: easier(isolation),
    maxSets: Math.max(defaultSets, maxSets - 1),
    weeklySets: Math.round(weeklySets * 0.75),
  };
}

/** Small muscles that do best with more reps whatever the goal. */
const HIGH_REP_FAMILIES = new Set([
  ...['calfRaise', 'core', 'forearm', 'hipIsolation', 'lateralRaise', 'rearFly'],
]);

const written = ({ min, max }: RepRange): string => (min === max ? `${min}` : `${min}-${max}`);

function repsFor(exercise: RankedExercise, usual: RepRange, isCompound: boolean): RepRange {
  // Without a load to add, more reps do the work.
  if (isCompound && equipmentClassOf(exercise) === 'bodyweight')
    return { min: Math.max(8, usual.min), max: Math.max(15, usual.max) };
  return HIGH_REP_FAMILIES.has(movementOf(exercise)) && usual.min < 12
    ? { min: 12, max: 20 }
    : usual;
}

/** One working set of an exercise under a prescription; a target RIR only when asked for. */
export function workingSetFor(
  exercise: RankedExercise,
  prescription: GoalPrescription,
  withRir: boolean,
): PlannedSet {
  const isCompound = isCompoundFamily(movementOf(exercise));
  const { reps, rir, rest } = isCompound ? prescription.compound : prescription.isolation;
  return {
    type: 'working',
    reps: written(repsFor(exercise, reps, isCompound)),
    ...(withRir && { rir }),
    rest,
  };
}

const WARMUPS: readonly PlannedSet[] = [
  { type: 'warmup', reps: '10', rest: 45, intensity: 'light' },
  { type: 'warmup', reps: '5', rest: 45, intensity: 'moderate' },
];

/** The warm-ups before a big lift: a light set, and before the first lift a second, heavier one. */
export const warmupSets = (count: number): readonly PlannedSet[] => WARMUPS.slice(0, count);
