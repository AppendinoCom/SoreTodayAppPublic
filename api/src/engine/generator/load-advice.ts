import { isCompoundFamily, movementOf } from '../library/movement.js';
import { weightForReps } from '../loads/epley.js';
import { recentMax } from '../loads/percent-load.js';
import type { WeightGrid } from '../loads/weight-grid.js';
import type { PlannedSet } from '../plan/planned-sets.js';
import { repRangeOf } from '../plan/rep-target.js';
import { nextRuleStep } from '../progression/next-step.js';
import type { ProgressionRule } from '../progression/progression-rule.js';
import { isIncrease, isReset, type RuleStep } from '../progression/rule-step.js';
import { ruleSessions, type RuleSession } from '../progression/rule-sessions.js';
import { exerciseHistoryOf } from '../tips/exercise-history.js';
import { easedWeight } from '../tips/readiness-tips.js';
import type { ReadinessEase } from '../tips/tip.js';
import type { LiftCatalogue, LiftExercise } from './lift-exercise.js';
import { sessionsOf, type PastWorkout } from './past.js';
import type { Level } from './prescription.js';

/** The weight proposed for the working sets of an exercise (the app's `load_advice.dart`). */

/**
 * Where a weight comes from: the progression rule on the last sessions; the estimated one-rep max,
 * for reps not used lately; a like exercise, a little lighter; or a light start to find it from.
 */
export const LOAD_SOURCES = ['progression', 'estimatedMax', 'related', 'starter'] as const;
export type LoadSource = (typeof LOAD_SOURCES)[number];

export interface LoadSuggestion {
  kilograms: number;
  source: LoadSource;
  /** The progression asked for more, and Readiness kept last time's weight or less. */
  isHeld: boolean;
}

export interface LoadInput {
  workouts: readonly PastWorkout[];
  exercises: LiftCatalogue;
  /** Milliseconds. */
  now: number;
  level: Level;
  /** The weights the lifter can load for an exercise. */
  gridOf: (exercise: LiftExercise) => WeightGrid;
  /** The lifter's barbell, the light start of a barbell lift. */
  barWeight: number;
}

export interface LoadWish {
  working: readonly PlannedSet[];
  rule: ProgressionRule;
  /** Held or lighter on a Readiness day. */
  ease: ReadinessEase;
}

/** A like exercise says about this much of the strength in this one. */
const RELATED_SHARE = 0.8;

const NO_LOAD = new Set([
  ...['bodyweight', 'band', 'pull-up-bar', 'dip-station', 'bench', 'ab-wheel', 'stability-ball'],
]);
const isUnloaded = ({ equipment }: LiftExercise): boolean =>
  equipment.every((id) => NO_LOAD.has(id));

const estimateOf = ({ workouts, now }: LoadInput, exerciseId: string): number | null =>
  recentMax(sessionsOf(workouts, exerciseId), null, new Date(now));

/** The best estimate among exercises of the same movement on the same kind of equipment. */
function relatedMax(input: LoadInput, exercise: LiftExercise): number | null {
  const family = movementOf(exercise);
  if (family === 'other') return null;
  const trained = new Set(
    input.workouts.flatMap(({ exercises }) => exercises.map(({ exerciseId }) => exerciseId)),
  );
  const estimates = [...trained].flatMap((id) => {
    const other = input.exercises.get(id);
    const isAlike =
      other !== undefined &&
      id !== exercise.id &&
      movementOf(other) === family &&
      other.equipment[0] === exercise.equipment[0];
    return isAlike ? (estimateOf(input, id) ?? []) : [];
  });
  return estimates.length === 0 ? null : Math.max(...estimates);
}

function fromMax(
  max: number,
  reps: number,
  grid: WeightGrid,
  source: LoadSource,
): LoadSuggestion | null {
  const kilograms = grid.atMost(weightForReps(max, reps));
  return kilograms <= 0 ? null : { kilograms, source, isHeld: false };
}

const START_FACTOR: Readonly<Record<Level, number>> = {
  beginner: 1,
  intermediate: 1.5,
  advanced: 2,
};
const HAND_WEIGHTS = new Set(['dumbbell', 'kettlebell']);
const STACKS = new Set(['machine', 'cable', 'sled-machine']);

/** A light start: the empty bar, light dumbbells, a light stack; lighter still for a beginner. */
function starterWeight({ level, barWeight }: LoadInput, exercise: LiftExercise): number | null {
  const [kind = ''] = exercise.equipment;
  const isBig = isCompoundFamily(movementOf(exercise));
  if (kind === 'barbell' || kind === 'smith-machine') return barWeight;
  if (kind === 'ez-bar') return 10;
  if (kind === 'trap-bar') return 25;
  if (HAND_WEIGHTS.has(kind)) return (isBig ? 8 : 4) * START_FACTOR[level];
  return STACKS.has(kind) ? (isBig ? 20 : 10) * START_FACTOR[level] : null;
}

/** The progression's weight; held on a Readiness day, and about 95 % where a set has no RIR. */
function progressed(
  step: RuleStep,
  weight: number,
  last: RuleSession,
  { working, ease }: LoadWish,
  grid: WeightGrid,
): LoadSuggestion {
  const before = isIncrease(step.outcome) ? (step.baseWeight ?? last.weight) : weight;
  const held = ease === 'none' ? weight : Math.min(before, weight);
  const isEased =
    ease === 'lighter' &&
    !isReset(step.outcome) &&
    working.every((set) => typeof set['rir'] !== 'number');
  return {
    kilograms: isEased ? easedWeight(grid, held) : held,
    source: 'progression',
    isHeld: held < weight,
  };
}

/** The rule's weight while the last session was near the reps planned now. */
function fromProgression(
  input: LoadInput,
  exercise: LiftExercise,
  wish: LoadWish,
  grid: WeightGrid,
): LoadSuggestion | null {
  const history = exerciseHistoryOf(sessionsOf(input.workouts, exercise.id), null, null);
  const last = ruleSessions(history).at(-1);
  const range = repRangeOf(wish.working[0]?.['reps']);
  if (last === undefined || last.weight <= 0 || range === null) return null;
  const [reps = 0] = last.reps(1);
  if (reps < range.min - 2 || reps > range.max + 3) return null;
  const step = nextRuleStep({ rule: wish.rule, working: wish.working, history, grid });
  if (step === null || step.weight === null || step.weight <= 0) return null;
  return progressed(step, step.weight, last, wish, grid);
}

/**
 * The weight for the working sets of an exercise; null where a weight makes no sense (the body
 * alone, a band) or the plan has no reps to aim for.
 */
export function suggestLoad(
  input: LoadInput,
  exercise: LiftExercise,
  wish: LoadWish,
): LoadSuggestion | null {
  const [first] = wish.working;
  const range = repRangeOf(first?.['reps']);
  if (first === undefined || range === null) return null;
  const grid = input.gridOf(exercise);
  const next = fromProgression(input, exercise, wish, grid);
  if (next !== null) return next;
  const rir = first['rir'];
  const reps = range.max + (typeof rir === 'number' ? Math.round(rir) : 1);
  const max = estimateOf(input, exercise.id);
  if (max !== null) return fromMax(max, reps, grid, 'estimatedMax');
  if (isUnloaded(exercise)) return null;
  const related = relatedMax(input, exercise);
  if (related !== null) return fromMax(related * RELATED_SHARE, reps, grid, 'related');
  const start = starterWeight(input, exercise);
  const kilograms = start === null ? 0 : grid.nearest(start);
  return kilograms <= 0 ? null : { kilograms, source: 'starter', isHeld: false };
}
