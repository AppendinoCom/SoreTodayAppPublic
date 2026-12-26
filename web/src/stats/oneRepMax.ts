/**
 * The max of the app's 1RM calculator (app/lib/domain/progression/estimated_max.dart), in the unit
 * the lifter types in; its loads come from the API. All read `fixtures/load-table.json`.
 */

/** Past this many reps a set says more about endurance than about the heaviest single. */
export const REP_CAP = 12;

const epley = (reps: number) => 1 + reps / 30;

/** The max a set stands for; null where no honest estimate exists. */
export function oneRepMaxOf(weight: number, reps: number): number | null {
  if (!(weight > 0) || !Number.isInteger(reps) || reps < 1 || reps > REP_CAP) return null;
  return reps === 1 ? weight : weight * epley(reps);
}
