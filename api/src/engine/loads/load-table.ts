import { ONE_REP_MAX_REP_CAP } from '../stats/one-rep-max.js';
import { weightForReps } from './epley.js';
import type { WeightGrid } from './weight-grid.js';

export interface LoadForReps {
  reps: number;
  /** In kilograms. */
  weight: number;
}

/**
 * The weight for each count of reps up to 12 at a one-rep max, by Epley, as the nearest the lifter
 * can load (the app's `loadTable`). One rep is the max itself.
 */
export const loadTable = (oneRepMax: number, grid: WeightGrid): LoadForReps[] =>
  Array.from({ length: ONE_REP_MAX_REP_CAP }, (_, index) => {
    const reps = index + 1;
    return { reps, weight: grid.nearest(reps === 1 ? oneRepMax : weightForReps(oneRepMax, reps)) };
  });
