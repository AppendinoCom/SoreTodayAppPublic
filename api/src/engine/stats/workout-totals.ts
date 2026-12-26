import { isWorkSet, setVolume, type SetFacts } from './sets.js';

/** One exercise of a workout as its totals read it. */
export interface TotalsExercise {
  sets: (SetFacts & { loggedAt: string })[];
}

/** What one workout amounts to (the app's `WorkoutTotals`). */
export interface WorkoutTotals {
  /** Work sets; warm-ups and sets with nothing done in them are not counted. */
  workSets: number;
  /** Weight × reps of the work sets, in the unit the weights are in. */
  volume: number;
  /** Exercises with at least one set. */
  exercises: number;
  /**
   * From the start to the finish, or to the last set of an unfinished workout, pauses left out;
   * null when unknown.
   */
  durationSeconds: number | null;
}

/** A span longer than this says nothing (a set added days later), as in the app. */
const LONGEST_SECONDS = 6 * 60 * 60;

/** The workout's pauses: seconds in those ended, and when the one going on began. */
export interface Pauses {
  pausedSeconds: number;
  pausedAt: string | null;
}

const NO_PAUSES: Pauses = { pausedSeconds: 0, pausedAt: null };

export function workoutTotals(
  startedAt: string,
  completedAt: string | null,
  exercises: readonly TotalsExercise[],
  pauses: Pauses = NO_PAUSES,
): WorkoutTotals {
  const sets = exercises.flatMap((exercise) => exercise.sets);
  const work = sets.filter(isWorkSet);
  return {
    workSets: work.length,
    volume: work.reduce((sum, set) => sum + setVolume(set), 0),
    exercises: exercises.filter((exercise) => exercise.sets.length > 0).length,
    durationSeconds: durationSeconds(startedAt, completedAt, sets, pauses),
  };
}

/** Seconds paused by `end` (ms): the ended pauses and the part of the one going on before it. */
function pausedBy(pauses: Pauses, end: number): number {
  const since = pauses.pausedAt === null ? null : Date.parse(pauses.pausedAt);
  return pauses.pausedSeconds + (since !== null && end > since ? (end - since) / 1000 : 0);
}

function durationSeconds(
  startedAt: string,
  completedAt: string | null,
  sets: readonly { loggedAt: string }[],
  pauses: Pauses,
): number | null {
  let end = completedAt === null ? null : Date.parse(completedAt);
  if (end === null) {
    for (const set of sets) {
      const at = Date.parse(set.loggedAt);
      if (end === null || at > end) end = at;
    }
  }
  if (end === null) return null;
  const span = Math.floor((end - Date.parse(startedAt)) / 1000 - pausedBy(pauses, end));
  return span <= 0 || span > LONGEST_SECONDS ? null : span;
}
