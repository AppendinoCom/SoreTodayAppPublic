import { isWorkSet } from './sets.js';
import type { ExerciseSession } from './exercise-history.js';

/** The heaviest weight lifted for one number of reps (the app's `RepRecord`). */
export interface RepRecord {
  reps: number;
  /** Kilograms. */
  weight: number;
  /** Reps of the set behind it: more than `reps` where a longer set was the heaviest. */
  setReps: number;
  workoutId: string;
  startedAt: string;
}

/**
 * For each number of reps from 1 to `maxReps`, the heaviest weight a work set was done for (the
 * app's `repRecordsOf`). A set counts for its own reps and every lower count; the earliest set that
 * reached a weight holds it; counts no set reached are left out.
 */
export function repRecords(sessions: readonly ExerciseSession[], maxReps = 12): RepRecord[] {
  const best = new Map<number, RepRecord>();
  const ordered = [...sessions].sort((a, b) => a.startedAt.localeCompare(b.startedAt));
  for (const session of ordered) {
    for (const set of session.sets.filter(isWorkSet)) {
      const { weight, reps } = set;
      if (weight === null || weight <= 0 || reps === null || reps < 1) continue;
      for (let count = 1; count <= Math.min(reps, maxReps); count++) {
        const known = best.get(count);
        if (known === undefined || weight > known.weight)
          best.set(count, {
            reps: count,
            weight,
            setReps: reps,
            workoutId: session.workoutId,
            startedAt: session.startedAt,
          });
      }
    }
  }
  return [...best.values()].sort((a, b) => a.reps - b.reps);
}
