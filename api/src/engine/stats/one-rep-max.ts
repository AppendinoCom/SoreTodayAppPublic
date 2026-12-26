import { singleOf } from '../loads/epley.js';

/**
 * Past this many reps a set tells more about endurance than about the heaviest single, and an
 * estimate from it would flatter.
 */
export const ONE_REP_MAX_REP_CAP = 12;

/**
 * The one-rep max a set stands for, by Epley, in the unit of its weight (the app's
 * `estimateOneRepMax`). Null where the set says nothing about it: no weight, no reps, or more of
 * them than the cap.
 */
export function estimateOneRepMax(weight: number | null, reps: number | null): number | null {
  if (weight === null || weight <= 0) return null;
  if (reps === null || reps < 1 || reps > ONE_REP_MAX_REP_CAP) return null;
  // Epley's formula puts a single over the weight that was lifted.
  return reps === 1 ? weight : singleOf(weight, reps);
}
