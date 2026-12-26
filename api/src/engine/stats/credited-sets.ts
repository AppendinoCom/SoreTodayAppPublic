import { sumBy, type InfoOf, type LogWorkout } from './log.js';
import { exerciseShares } from './muscles.js';
import { setCredit } from './sets.js';

/** Credited sets per muscle of some workouts together. */
export function creditedSets(workouts: readonly LogWorkout[], infoOf: InfoOf): Map<string, number> {
  const sets = new Map<string, number>();
  for (const { exercises } of workouts) {
    for (const exercise of exercises) {
      const info = infoOf(exercise.exerciseId);
      if (info === undefined) continue;
      const credit = sumBy(exercise.sets, setCredit);
      if (credit === 0) continue;
      for (const [muscle, share] of exerciseShares(info.primaryMuscles, info.secondaryMuscles))
        sets.set(muscle, (sets.get(muscle) ?? 0) + credit * share);
    }
  }
  return sets;
}
