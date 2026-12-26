import { sumBy, weekKindAt, type InfoOf, type LogWorkout, type Programs } from './log.js';
import { exerciseShares, primaryReach } from './muscles.js';
import { setCredit } from './sets.js';
import {
  exerciseTrend,
  halfOf,
  medianOf,
  STRENGTH_GAIN,
  STRENGTH_LOSS,
  windowSets,
  type ExerciseTrend,
  type ProgressWindow,
  type WindowSets,
} from './strength-trend.js';

/**
 * Where every muscle stands over the last weeks (the app's `muscle_progress.dart`). Pinned by
 * `fixtures/strength-progress.json`.
 */

/** Worst news first, the order the app lists them in. */
export const MUSCLE_STATUSES = [
  'declining',
  'stagnating',
  'holding',
  'progressing',
  'notEnoughData',
] as const;
export type MuscleStatus = (typeof MUSCLE_STATUSES)[number];

/** Why a muscle has no trend. */
export type NoTrendReason = 'notTrainedRecently' | 'tooFewSessions' | 'noLoads';

/** When the work dropped below this share of what it was, unchanged lifts count as held. */
const LESS_WORK = 0.8;

export interface MuscleProgress {
  muscle: string;
  status: MuscleStatus;
  /** The middle change of its lifts' estimates; null without one. */
  change: number | null;
  /** Its lifts with a trend, biggest gain first. */
  lifts: ExerciseTrend[];
  /** Credited sets per trained week in each half. */
  earlierSetsPerWeek: number;
  recentSetsPerWeek: number;
  noTrendReason: NoTrendReason | null;
}

interface HalfTally {
  sets: Map<string, number>;
  weeks: Set<number>;
}

/** Credited sets per muscle in each half and the weeks trained in each. */
function halfVolume(
  workouts: readonly LogWorkout[],
  infoOf: InfoOf,
  window: ProgressWindow,
  programs: Programs,
): Record<'earlier' | 'recent', HalfTally> {
  const tally = {
    earlier: { sets: new Map<string, number>(), weeks: new Set<number>() },
    recent: { sets: new Map<string, number>(), weeks: new Set<number>() },
  };
  for (const workout of workouts) {
    const half = halfOf(workout.startedAt, window);
    if (half === null || weekKindAt(workout.position, programs) !== 'normal') continue;
    const into = tally[half];
    let credited = 0;
    for (const { exerciseId, sets } of workout.exercises) {
      const info = infoOf(exerciseId);
      if (info === undefined) continue;
      const credit = sumBy(sets, setCredit);
      credited += credit;
      for (const [muscle, share] of exerciseShares(info.primaryMuscles, info.secondaryMuscles))
        into.sets.set(muscle, (into.sets.get(muscle) ?? 0) + credit * share);
    }
    const week = Math.floor((Date.parse(workout.startedAt) - window.from) / (7 * 86_400_000));
    if (credited > 0) into.weeks.add(week);
  }
  return tally;
}

const perWeek = ({ sets, weeks }: HalfTally, muscle: string): number =>
  weeks.size === 0 ? 0 : (sets.get(muscle) ?? 0) / weeks.size;

/** What the exercises that name a muscle as a primary one say about it. */
interface MuscleLifts {
  lifts: ExerciseTrend[];
  trainedRecently: boolean;
  hasLoads: boolean;
}

function liftsByMuscle(
  sets: ReadonlyMap<string, WindowSets>,
  infoOf: InfoOf,
): Map<string, MuscleLifts> {
  const byMuscle = new Map<string, MuscleLifts>();
  for (const [exerciseId, own] of sets) {
    const info = infoOf(exerciseId);
    if (info === undefined) continue;
    const trend = exerciseTrend(exerciseId, own, { highReps: true });
    const hasLoads = [...own.earlier, ...own.recent].some(
      ({ set }) => (set.weight ?? 0) > 0 && (set.reps ?? 0) > 0,
    );
    for (const muscle of primaryReach(info.primaryMuscles)) {
      const known = byMuscle.get(muscle) ?? { lifts: [], trainedRecently: false, hasLoads: false };
      if (trend !== null) known.lifts.push(trend);
      known.trainedRecently ||= own.recent.length > 0;
      known.hasLoads ||= hasLoads;
      byMuscle.set(muscle, known);
    }
  }
  return byMuscle;
}

function statusOf(
  { lifts, trainedRecently, hasLoads }: MuscleLifts,
  earlier: number,
  recent: number,
): Pick<MuscleProgress, 'status' | 'change' | 'noTrendReason'> {
  const without = (noTrendReason: NoTrendReason) =>
    ({ status: 'notEnoughData', change: null, noTrendReason }) as const;
  if (!trainedRecently) return without('notTrainedRecently');
  if (lifts.length === 0) return without(hasLoads ? 'tooFewSessions' : 'noLoads');
  const change = medianOf(lifts.map((lift) => lift.change));
  const found = (status: MuscleStatus) => ({ status, change, noTrendReason: null });
  if (change >= STRENGTH_GAIN) return found('progressing');
  if (change <= -STRENGTH_LOSS) return found('declining');
  const lessWork = earlier > 0 && recent < earlier * LESS_WORK;
  const mixed =
    lifts.some((lift) => lift.direction === 'up') &&
    lifts.some((lift) => lift.direction === 'down');
  return found(lessWork || mixed ? 'holding' : 'stagnating');
}

/**
 * The progress of every muscle trained on purpose in the window, worst news first, then by name.
 * A muscle's lifts are the exercises that name it (or its region) as a primary muscle; it follows
 * the middle change of them, so one odd lift does not decide it.
 */
export function muscleProgress(
  workouts: readonly LogWorkout[],
  infoOf: InfoOf,
  window: ProgressWindow,
  programs: Programs,
): MuscleProgress[] {
  const volume = halfVolume(workouts, infoOf, window, programs);
  return [...liftsByMuscle(windowSets(workouts, window, programs), infoOf)]
    .map(([muscle, own]) => {
      const earlierSetsPerWeek = perWeek(volume.earlier, muscle);
      const recentSetsPerWeek = perWeek(volume.recent, muscle);
      return {
        muscle,
        ...statusOf(own, earlierSetsPerWeek, recentSetsPerWeek),
        lifts: [...own.lifts].sort((a, b) => b.change - a.change),
        earlierSetsPerWeek,
        recentSetsPerWeek,
      };
    })
    .sort(
      (a, b) =>
        MUSCLE_STATUSES.indexOf(a.status) - MUSCLE_STATUSES.indexOf(b.status) ||
        (a.muscle < b.muscle ? -1 : 1),
    );
}
