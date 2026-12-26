/** What a band does in an exercise: it helps, it is the load, or it is added to a weight. */
export type BandRole = 'assistance' | 'resistance' | 'addedToWeight';

/** What says how a band is used: the exercise's name and what it lists. */
export interface BandedExercise {
  name: string;
  equipment: readonly string[];
}

/** What lists only how an exercise is held or done on, not a load. */
const NOT_A_LOAD = new Set([
  ...['band', 'bodyweight', 'pull-up-bar', 'dip-station'],
  ...['bench', 'stability-ball', 'bosu', 'other'],
]);

/** What a band does in an exercise by what it lists and its name; null without a band. */
export function bandRoleOf({ name, equipment }: BandedExercise): BandRole | null {
  if (!equipment.includes('band')) return null;
  if (/\bassist(ed|ance)?\b/.test(name.toLowerCase())) return 'assistance';
  return equipment.some((id) => !NOT_A_LOAD.has(id)) ? 'addedToWeight' : 'resistance';
}
