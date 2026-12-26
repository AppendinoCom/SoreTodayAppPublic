import { needsOf, normalizedName } from '../library/equipment-needs.js';
import { gymItemsOf, loadOfMachine } from '../library/gym-items.js';
import { detectBarKind } from '../workout/exercise-load.js';
import { readGymWeights, stackWeights, type GymWeightsRead } from './gym-weights-of.js';
import { loadingOf, PlateLoading, type PlatesConfig } from './plate-loading.js';
import { listedWeights, plateWeights, type WeightSteps } from './weight-steps.js';

/** The weights an exercise can be loaded with in a gym (the app's `weightStepsFor`). */

export interface LoadedExercise {
  name: string;
  equipment: readonly string[];
}

/** The gym trained at: what it has and what it says about its weights. */
export interface GymHere {
  equipment: readonly string[];
  weights: unknown;
}

/** The fixed dumbbells a gym usually has: 1 to 10 kg in ones, then in 2.5 kg steps to 50. */
export const USUAL_DUMBBELLS = [...stackWeights(1, 10, 1), ...stackWeights(12.5, 50, 2.5)];
export const USUAL_KETTLEBELLS = [4, 6, 8, 10, 12, 14, 16, 20, 24, 28, 32, 36, 40, 48];
export const USUAL_STACK_RANGE = { min: 5, max: 100, step: 5 };
const USUAL_STACK = stackWeights(5, 100, 5);

/**
 * What says an exercise holds a kettlebell in each hand: an exercise does not list how many bells
 * it takes, so its name decides. One that does not say so is taken as one bell.
 */
const TWO_BELLS =
  /\b(double|alternating|seesaw|renegade|arnold|seated press|two arm (military|row)|(two|2|pair of) (kettlebells|kettle bells|kbs|bells))\b/;

/** What the machine or cable of the gym the exercise is done on is loaded with, if it is on one. */
function machineLoad(exercise: LoadedExercise, items: ReadonlySet<string>) {
  for (const { anyOf } of needsOf(exercise))
    for (const id of anyOf) {
      const load = items.has(id) ? loadOfMachine(id) : null;
      if (load !== null) return load;
    }
  return null;
}

/** What the free weights of the gym offer; undefined for an exercise done with neither. */
function freeWeights(
  exercise: LoadedExercise,
  items: ReadonlySet<string>,
  said: GymWeightsRead,
  onHandles: () => WeightSteps,
): WeightSteps | null | undefined {
  const { name, equipment } = exercise;
  if (equipment.includes('kettlebell') && items.has('kettlebell')) {
    // A bell in each hand: only weights the gym has two of, while it has any twice.
    const pairs = TWO_BELLS.test(normalizedName(name)) ? said.kettlebellPairs : null;
    if (pairs !== null && pairs.length > 0) return listedWeights(pairs, true);
    return listedWeights(said.kettlebells ?? USUAL_KETTLEBELLS, said.kettlebells !== null);
  }
  if (!equipment.includes('dumbbell')) return undefined;
  if (items.has('dumbbell') || items.has('adjustable-dumbbells'))
    return listedWeights(said.dumbbells ?? USUAL_DUMBBELLS, said.dumbbells !== null);
  return items.has('dumbbell-handles') ? onHandles() : null;
}

/**
 * The weights `exercise` can be loaded with in `gym`; null when the gym says nothing that would
 * limit them (bodyweight, bands, an exercise it cannot do). The bar and plates are the gym's own,
 * else the lifter's (`own`).
 */
export function weightStepsFor(
  exercise: LoadedExercise,
  gym: GymHere,
  own: PlatesConfig,
): WeightSteps | null {
  const items = gymItemsOf(gym.equipment);
  const said = readGymWeights(gym.weights);
  const plates = said.plates ?? own;
  const onPlates = (loading: PlateLoading) => plateWeights(loading, said.plates !== null);
  const free = freeWeights(exercise, items, said, () => onPlates(loadingOf('dumbbell', plates)));
  if (free !== undefined) return free;
  const machine = machineLoad(exercise, items);
  if (machine === 'stack') return listedWeights(said.stack ?? USUAL_STACK, said.stack !== null);
  if (machine === 'plates')
    return onPlates(new PlateLoading({ bar: 0, plates: plates.plates, sides: 2 }));
  const bar = detectBarKind(exercise.name, exercise.equipment);
  return bar === null || bar === 'dumbbell' ? null : onPlates(loadingOf(bar, plates));
}
