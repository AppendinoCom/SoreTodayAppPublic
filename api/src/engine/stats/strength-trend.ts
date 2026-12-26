import { weekKindAt, type LogSet, type LogWorkout, type Programs } from './log.js';
import { ONE_REP_MAX_REP_CAP } from './one-rep-max.js';
import { isWorkSet } from './sets.js';

/**
 * How lifts move (the app's `strength_trend.dart`): the best straight working set of the last four
 * weeks against that of the four before. Pinned by `fixtures/strength-progress.json`.
 */

const DAY = 86_400_000;

export interface ProgressWindow {
  /** Milliseconds; the earlier half is [from, middle), the recent one [middle, to]. */
  from: number;
  middle: number;
  to: number;
}

export function progressWindow(now: Date, halfWeeks = 4): ProgressWindow {
  const to = now.getTime();
  return { from: to - 14 * halfWeeks * DAY, middle: to - 7 * halfWeeks * DAY, to };
}

export type Half = 'earlier' | 'recent';

export function halfOf(moment: string, window: ProgressWindow): Half | null {
  const at = Date.parse(moment);
  if (at >= window.middle && at <= window.to) return 'recent';
  return at >= window.from && at < window.middle ? 'earlier' : null;
}

/** A smaller change of an estimated max than this share is day-to-day noise. */
export const STRENGTH_GAIN = 0.02;
/** A loss must be a little larger than a gain to count. */
export const STRENGTH_LOSS = 0.03;
/** Reps past which even the high-rep score stops counting a set. */
const HIGH_REP_CAP = 50;

export interface BestSet {
  weight: number;
  reps: number;
  /** Reps in reserve, when it was logged and counted. */
  rir: number | null;
  /** Estimated one-rep max in kilograms; for high reps a score only good for comparing. */
  estimate: number;
  at: string;
}

export type StrengthDirection = 'up' | 'flat' | 'down';

export interface ExerciseTrend {
  exerciseId: string;
  /** One-rep maxes, or for work only done past twelve reps the same score without the cap. */
  measure: 'oneRepMax' | 'highReps';
  earlier: BestSet;
  recent: BestSet;
  /** Sessions in the whole window, normal weeks only. */
  sessions: number;
  countsRir: boolean;
  /** Relative change of the estimate, 0.04 for 4 % up. */
  change: number;
  direction: StrengthDirection;
}

interface DatedSet {
  at: string;
  set: LogSet;
}

/** The straight working sets of one exercise in the window. */
export interface WindowSets {
  earlier: DatedSet[];
  recent: DatedSet[];
  sessions: number;
}

/**
 * The straight working sets of every exercise in the window by half, without intro and deload
 * weeks (lighter on purpose), warm-ups and sets that continue the one before.
 */
export function windowSets(
  workouts: readonly LogWorkout[],
  window: ProgressWindow,
  programs: Programs,
): Map<string, WindowSets> {
  const found = new Map<string, WindowSets & { ids: Set<string> }>();
  for (const workout of workouts) {
    const half = halfOf(workout.startedAt, window);
    if (half === null || weekKindAt(workout.position, programs) !== 'normal') continue;
    for (const exercise of workout.exercises) {
      const work = exercise.sets.filter((set) => isWorkSet(set) && set.type === 'working');
      if (work.length === 0) continue;
      const known = found.get(exercise.exerciseId) ?? {
        earlier: [],
        recent: [],
        sessions: 0,
        ids: new Set<string>(),
      };
      known[half].push(...work.map((set) => ({ at: workout.startedAt, set })));
      known.ids.add(workout.id);
      known.sessions = known.ids.size;
      found.set(exercise.exerciseId, known);
    }
  }
  return found;
}

/** The Epley score of `reps` at `weight`; null past `cap` reps. */
function score(weight: number, reps: number, cap: number): number | null {
  if (weight <= 0 || reps < 1 || reps > cap) return null;
  return reps === 1 ? weight : weight * (1 + reps / 30);
}

/**
 * The set with the highest estimate. With `countsRir` the reps in reserve are added to the reps
 * done: 8 reps with 2 left say what 10 to failure would.
 */
function bestOf(sets: readonly DatedSet[], countsRir: boolean, cap: number): BestSet | null {
  let best: BestSet | null = null;
  for (const { at, set } of sets) {
    const { weight, reps } = set;
    if (weight === null || reps === null) continue;
    const rir = countsRir ? set.rir : null;
    const spare = rir === null ? 0 : Math.min(5, Math.max(0, Math.round(rir)));
    const estimate = score(weight, reps + spare, cap);
    if (estimate === null || (best !== null && estimate <= best.estimate)) continue;
    best = { weight, reps, rir, estimate, at };
  }
  return best;
}

function directionOf(change: number): StrengthDirection {
  if (change >= STRENGTH_GAIN) return 'up';
  return change <= -STRENGTH_LOSS ? 'down' : 'flat';
}

/**
 * The trend of an exercise, or null when the window cannot tell one: not done in both halves, done
 * fewer than `minSessions` times, or without a set that has a weight and few enough reps. With
 * `highReps` an exercise that lacks such a set is compared by the high-rep score, in both halves.
 */
export function exerciseTrend(
  exerciseId: string,
  sets: WindowSets | undefined,
  { minSessions = 3, highReps = false }: { minSessions?: number; highReps?: boolean } = {},
): ExerciseTrend | null {
  if (sets === undefined || sets.earlier.length === 0 || sets.recent.length === 0) return null;
  if (sets.sessions < minSessions) return null;
  const countsRir = [...sets.earlier, ...sets.recent].every(({ set }) => set.rir !== null);
  const compare = (cap: number) => {
    const earlier = bestOf(sets.earlier, countsRir, cap);
    const recent = bestOf(sets.recent, countsRir, cap);
    return earlier === null || recent === null ? null : { earlier, recent };
  };
  const capped = compare(ONE_REP_MAX_REP_CAP);
  const found = capped ?? (highReps ? compare(HIGH_REP_CAP) : null);
  if (found === null) return null;
  const change = found.recent.estimate / found.earlier.estimate - 1;
  return {
    exerciseId,
    measure: capped === null ? 'highReps' : 'oneRepMax',
    ...found,
    sessions: sets.sessions,
    countsRir,
    change,
    direction: directionOf(change),
  };
}

/** The lifts done most that have a one-rep-max trend, most sessions first. */
export function keyLifts(trends: readonly ExerciseTrend[], count = 4): ExerciseTrend[] {
  return trends
    .filter((trend) => trend.measure === 'oneRepMax')
    .sort((a, b) => b.sessions - a.sessions || b.recent.estimate - a.recent.estimate)
    .slice(0, count);
}

/** The middle value, the mean of the two middle ones for an even count; `values` is not empty. */
export function medianOf(values: readonly number[]): number {
  const sorted = [...values].sort((a, b) => a - b);
  const middle = Math.floor(sorted.length / 2);
  const upper = sorted[middle] as number;
  return sorted.length % 2 === 1 ? upper : ((sorted[middle - 1] as number) + upper) / 2;
}

/** Whether strength held across the lifts: their middle change is no real loss; null without any. */
export function strengthKept(lifts: readonly ExerciseTrend[]): boolean | null {
  return lifts.length === 0 ? null : medianOf(lifts.map((lift) => lift.change)) > -STRENGTH_LOSS;
}
