import type { LiveExercise } from '../api/types';
import { isWarmup, rowKey } from './types';

/** A set heavier than anything the lifter lifted in the exercise before (the app's `LiveRecord`). */
export interface LiveRecord {
  exercise: LiveExercise;
  weight: number;
}

/**
 * The sets that are a weight record so far, by their row: a set with reps, warm-ups aside, heavier
 * than the exercise's best before this workout and than the sets before it. An exercise done for
 * the first time sets none.
 */
export function liveRecords(exercises: readonly LiveExercise[]): Map<string, LiveRecord> {
  const lifted = exercises
    .flatMap((exercise) =>
      exercise.lines.flatMap((line) => {
        const { logged } = line;
        if (isWarmup(line) || logged === null || logged.weight === null) return [];
        if ((logged.reps ?? 0) <= 0) return [];
        return [{ exercise, line, weight: logged.weight, at: Date.parse(logged.logged_at) }];
      }),
    )
    .sort((a, b) => a.at - b.at);
  const heaviest = new Map(exercises.map((each) => [each.exercise_id, each.best_weight]));
  const records = new Map<string, LiveRecord>();
  for (const { exercise, line, weight } of lifted) {
    const best = heaviest.get(exercise.exercise_id) ?? null;
    if (best === null || weight <= best) continue;
    heaviest.set(exercise.exercise_id, weight);
    records.set(rowKey(exercise.key, line), { exercise, weight });
  }
  return records;
}

/**
 * The records not told yet (the app's `SeenRecords`): never those the workout held when it was
 * opened, and none twice.
 */
export function recordTeller() {
  let seen: ReadonlySet<string> | null = null;
  return (now: ReadonlyMap<string, LiveRecord>): LiveRecord[] => {
    const known = seen;
    seen = new Set([...(known ?? []), ...now.keys()]);
    return known === null ? [] : [...now].flatMap(([key, value]) => (known.has(key) ? [] : value));
  };
}
