/** The Epley estimate as the weight tips use it (the app's `epley.dart`), without a cap on reps. */

/** The heaviest single a set of `reps` at `weight` stands for. */
export const singleOf = (weight: number, reps: number): number => weight * (1 + reps / 30);

/** The weight for `reps` at a known one-rep max. */
export const weightForReps = (oneRepMax: number, reps: number): number =>
  oneRepMax / (1 + reps / 30);

/** The weight at which the effort of `reps` at `weight` would have been exactly `target` reps. */
export const projectedWeight = (weight: number, reps: number, target: number): number =>
  weightForReps(singleOf(weight, reps), target);
