import type { LogWorkout } from './log.js';
import type { MuscleProgress } from './muscle-progress.js';
import {
  medianOf,
  STRENGTH_GAIN,
  STRENGTH_LOSS,
  strengthKept,
  type ExerciseTrend,
} from './strength-trend.js';

/**
 * The answer to "am I progressing?" for the lifter's goal (the app's `progress_summary.dart`):
 * the last four weeks against the four before. Too little data is a verdict of its own, never a
 * guess. Pinned by `fixtures/strength-progress.json`.
 */

export const VERDICTS = [
  'noData',
  'notEnoughData',
  'nothingRecent',
  'muscleGrowing',
  'muscleHolding',
  'muscleSlipping',
  'strengthUp',
  'strengthHolding',
  'strengthDown',
  'losingKeepingStrength',
  'losingStrengthSlipping',
  'losing',
  'weightHolding',
  'weightGoingUp',
  'trainingMore',
  'trainingSteady',
  'trainingLess',
] as const;
export type ProgressVerdict = (typeof VERDICTS)[number];

export interface VerdictInput {
  /** The goal of the training profile; null when none was chosen. */
  goal: string | null;
  workouts: readonly LogWorkout[];
  now: Date;
  muscles: readonly MuscleProgress[];
  lifts: readonly ExerciseTrend[];
  /** Kilograms a week the body weight moves by; null when unknown. */
  weightPerWeek: number | null;
  /** The lifter's day of a moment. */
  dayOf: (moment: string) => string;
}

export interface Verdict {
  verdict: ProgressVerdict;
  /** The number behind it: a share of the estimated maxes, or kilograms a week. */
  change: number | null;
}

/** Fewer assessed muscles than this cannot tell how the body grows. */
const MIN_ASSESSED_MUSCLES = 3;
/** Fewer key lifts than this cannot tell how strength moves. */
const MIN_KEY_LIFTS = 2;
/** A body weight within this many kilograms a week either way holds. */
const WEIGHT_HOLDS = 0.1;

/** Workouts started in the four weeks that end `weeksAgo` weeks before now. */
function fourWeeks(workouts: readonly LogWorkout[], now: Date, weeksAgo: number): LogWorkout[] {
  const week = 7 * 86_400_000;
  const end = now.getTime() - weeksAgo * week;
  return workouts.filter((workout) => {
    const at = Date.parse(workout.startedAt);
    return at > end - 4 * week && at <= end;
  });
}

function muscleVerdict(muscles: readonly MuscleProgress[]): Verdict {
  const assessed = muscles.filter((muscle) => muscle.status !== 'notEnoughData');
  const count = (status: string) => assessed.filter((muscle) => muscle.status === status).length;
  const up = count('progressing');
  const down = count('declining');
  const say = (verdict: ProgressVerdict): Verdict => ({ verdict, change: null });
  if (assessed.length < MIN_ASSESSED_MUSCLES) return say('notEnoughData');
  if (down > up) return say('muscleSlipping');
  return say(up > down && up * 2 >= assessed.length ? 'muscleGrowing' : 'muscleHolding');
}

function strengthVerdict(lifts: readonly ExerciseTrend[]): Verdict {
  if (lifts.length < MIN_KEY_LIFTS) return { verdict: 'notEnoughData', change: null };
  const change = medianOf(lifts.map((lift) => lift.change));
  if (change >= STRENGTH_GAIN) return { verdict: 'strengthUp', change };
  return { verdict: change <= -STRENGTH_LOSS ? 'strengthDown' : 'strengthHolding', change };
}

function weightVerdict(perWeek: number | null, lifts: readonly ExerciseTrend[]): Verdict {
  if (perWeek === null) return { verdict: 'notEnoughData', change: null };
  const say = (verdict: ProgressVerdict): Verdict => ({ verdict, change: perWeek });
  if (perWeek > WEIGHT_HOLDS) return say('weightGoingUp');
  if (perWeek > -WEIGHT_HOLDS) return say('weightHolding');
  if (lifts.length < MIN_KEY_LIFTS) return say('losing');
  return say(strengthKept(lifts) === true ? 'losingKeepingStrength' : 'losingStrengthSlipping');
}

function trainingVerdict({ workouts, now, dayOf }: VerdictInput): Verdict {
  const days = (weeksAgo: number) =>
    new Set(fourWeeks(workouts, now, weeksAgo).map((workout) => dayOf(workout.startedAt))).size;
  const recent = days(0);
  const before = days(4);
  const say = (verdict: ProgressVerdict): Verdict => ({ verdict, change: null });
  if (before === 0) return say('notEnoughData');
  if (recent === before) return say('trainingSteady');
  return say(recent > before ? 'trainingMore' : 'trainingLess');
}

export function progressVerdict(input: VerdictInput): Verdict {
  const { workouts, now } = input;
  if (workouts.length === 0) return { verdict: 'noData', change: null };
  if (fourWeeks(workouts, now, 0).length === 0) return { verdict: 'nothingRecent', change: null };
  switch (input.goal) {
    case 'buildMuscle':
      return muscleVerdict(input.muscles);
    case 'getStronger':
      return strengthVerdict(input.lifts);
    case 'loseFat':
      return weightVerdict(input.weightPerWeek, input.lifts);
    default:
      return trainingVerdict(input);
  }
}
