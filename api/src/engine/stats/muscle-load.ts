import { groupBy, sumBy } from './log.js';
import type { MuscleStatus } from './muscle-progress.js';
import type { MuscleWorkEntry } from './muscle-period.js';

/**
 * How much a muscle gets against what the lifter's goal and level ask for, by the app's own table
 * (`app/lib/domain/analysis/plan_standards.dart`, `volume_checks.dart`). Pinned by
 * `fixtures/weekly-set-ranges.json`.
 */

export const TRAINING_GOALS = ['loseFat', 'generalFitness', 'buildMuscle', 'getStronger'] as const;
export type TrainingGoal = (typeof TRAINING_GOALS)[number];

export const EXPERIENCE_LEVELS = ['beginner', 'intermediate', 'advanced'] as const;
export type ExperienceLevel = (typeof EXPERIENCE_LEVELS)[number];

/** What the ranges are for. */
export interface TrainingAim {
  goal: TrainingGoal;
  level: ExperienceLevel;
}

/** The goal and level of a training profile; what it does not say is the app's default. */
export function aimOf(profile: { goal: string | null; level: string | null }): TrainingAim {
  return {
    goal: TRAINING_GOALS.find((goal) => goal === profile.goal) ?? 'buildMuscle',
    level: EXPERIENCE_LEVELS.find((level) => level === profile.level) ?? 'intermediate',
  };
}

/** The back is graded whole: exercises split it into lats and mid back unevenly. */
export const WHOLE_BACK = 'Back';
const PARTS_OF_BACK = new Set(['Lats', 'Mid Back']);

/** The big muscles a plan stands on. */
export const MAJOR_MUSCLES = ['Chest', WHOLE_BACK, 'Quads', 'Hamstrings'];
/** The small ones also grow from the big lifts, so they get a lower floor. */
export const MINOR_MUSCLES = [
  'Glutes',
  'Side Delts',
  'Rear Delts',
  'Biceps',
  'Triceps',
  'Calves',
  'Abs',
];

interface Standard {
  /** Weekly sets of a big muscle. */
  low: number;
  high: number;
  /** Under it a big muscle gets far too little. */
  holdsBackBelow: number;
}

const standard = (low: number, high: number, holdsBackBelow: number): Standard => ({
  low,
  high,
  holdsBackBelow,
});

const FITNESS: Record<ExperienceLevel, Standard> = {
  beginner: standard(4, 12, 2),
  intermediate: standard(6, 16, 3),
  advanced: standard(8, 18, 4),
};

const STANDARDS: Record<TrainingGoal, Record<ExperienceLevel, Standard>> = {
  buildMuscle: {
    beginner: standard(8, 16, 3),
    intermediate: standard(10, 20, 4),
    advanced: standard(12, 24, 5),
  },
  getStronger: {
    beginner: standard(4, 14, 2),
    intermediate: standard(6, 16, 2),
    advanced: standard(8, 18, 3),
  },
  generalFitness: FITNESS,
  loseFat: FITNESS,
};

export const standardFor = ({ goal, level }: TrainingAim): Standard => STANDARDS[goal][level];

const MINOR_FLOOR_SHARE = 0.5;
const FAR_ABOVE_SHARE = 1.5;

/** What a muscle of the figure is graded as; null for one mostly worked along the way. */
export function gradedAs(muscle: string): string | null {
  if (PARTS_OF_BACK.has(muscle)) return WHOLE_BACK;
  return MAJOR_MUSCLES.includes(muscle) || MINOR_MUSCLES.includes(muscle) ? muscle : null;
}

export type SetRange = [low: number, high: number];

/** Sets a week for a muscle; null where the goal asks for nothing in particular. */
export function weeklyRange(muscle: string, aim: TrainingAim): SetRange | null {
  const graded = gradedAs(muscle);
  if (graded === null) return null;
  const { low, high } = standardFor(aim);
  return [MAJOR_MUSCLES.includes(graded) ? low : Math.round(low * MINOR_FLOOR_SHARE), high];
}

/** From far too little to far too much. */
export const LOAD_STATES = ['farBelow', 'below', 'within', 'above', 'farAbove'] as const;
export type LoadState = (typeof LOAD_STATES)[number];

/** Where `sets` a week stand; a strength goal puts its lifts first, so no volume is far off. */
export function loadState(muscle: string, sets: number, aim: TrainingAim): LoadState | null {
  const range = weeklyRange(muscle, aim);
  if (range === null) return null;
  const [low, high] = range;
  const canBeFar = aim.goal !== 'getStronger';
  if (sets < low) {
    const isMajor = MAJOR_MUSCLES.includes(gradedAs(muscle) ?? '');
    return canBeFar && isMajor && sets < standardFor(aim).holdsBackBelow ? 'farBelow' : 'below';
  }
  if (sets <= high) return 'within';
  return canBeFar && sets > high * FAR_ABOVE_SHARE ? 'farAbove' : 'above';
}

/**
 * The sets each graded muscle got from `work`. The whole back takes of an exercise as much as its
 * lats or its mid back do, whichever takes more.
 */
export function gradedSets(work: readonly MuscleWorkEntry[]): Map<string, number> {
  const sets = new Map<string, number>();
  const add = (muscle: string, amount: number) =>
    sets.set(muscle, (sets.get(muscle) ?? 0) + amount);
  const back: MuscleWorkEntry[] = [];
  for (const entry of work) {
    if (PARTS_OF_BACK.has(entry.muscle)) back.push(entry);
    else if (gradedAs(entry.muscle) !== null) add(entry.muscle, entry.sets);
  }
  for (const [, exercise] of groupBy(back, (entry) => `${entry.workoutId} ${entry.exerciseId}`)) {
    const parts = [...groupBy(exercise, (entry) => entry.muscle).values()];
    add(WHOLE_BACK, Math.max(...parts.map((part) => sumBy(part, (entry) => entry.sets))));
  }
  return sets;
}

/** The sets a week of a muscle and where they stand. */
export interface MuscleLoad {
  state: LoadState;
  /** Of the whole back for its two parts. */
  setsPerWeek: number;
  /** Weeks it is the mean of. */
  weeks: number;
}

/** Where every graded muscle stands with the work of `weeks` weeks. */
export function muscleLoads(
  work: readonly MuscleWorkEntry[],
  weeks: number,
  aim: TrainingAim,
): (muscle: string) => MuscleLoad | null {
  const sets = gradedSets(work);
  return (muscle) => {
    const graded = gradedAs(muscle);
    if (graded === null || weeks < 1) return null;
    const setsPerWeek = (sets.get(graded) ?? 0) / weeks;
    const state = loadState(muscle, setsPerWeek, aim);
    return state && { state, setsPerWeek, weeks };
  };
}

/**
 * What the last four weeks say of a muscle for the goal. None of it claims that a muscle grew: it
 * says whether the sets are there and what its lifts do.
 */
export const OUTLOOKS = [
  'falling',
  'over',
  'under',
  'standing',
  'met',
  'unknown',
  'untrained',
] as const;
export type Outlook = (typeof OUTLOOKS)[number];

/** Lifts that do what the goal wants: rise, or while losing fat at least hold. */
const isGood = (status: MuscleStatus | null, goal: TrainingGoal) =>
  status === 'progressing' ||
  (goal === 'loseFat' && (status === 'holding' || status === 'stagnating'));

/**
 * Falling lifts come first, then too many sets. Building muscle asks for enough sets and for
 * rising lifts; every other goal is met by the lifts alone, whatever the sets.
 */
export function outlookOf(
  goal: TrainingGoal,
  sets: number,
  load: LoadState | null,
  status: MuscleStatus | null,
): Outlook {
  if (sets <= 0) return 'untrained';
  if (status === 'declining') return 'falling';
  if (load === 'above' || load === 'farAbove') return 'over';
  const isUnder = load === 'below' || load === 'farBelow';
  if (isGood(status, goal) && !(isUnder && goal === 'buildMuscle')) return 'met';
  if (isUnder) return 'under';
  return status === 'holding' || status === 'stagnating' ? 'standing' : 'unknown';
}
