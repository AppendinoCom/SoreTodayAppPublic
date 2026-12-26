import { normalizedName } from '../library/equipment-needs.js';
import { readGymWeights } from '../loads/gym-weights-of.js';

/**
 * Exercises that hold a kettlebell in each hand (the app's `kettlebell_pairs.dart`): an exercise
 * does not list how many bells it takes, so its name decides, by the same words the loads of a gym
 * go by.
 */
const TWO_BELLS =
  /\b(double|alternating|seesaw|renegade|arnold|seated press|two arm (military|row)|(two|2|pair of) (kettlebells|kettle bells|kbs|bells))\b/;

/**
 * Whether a gym has the kettlebells an exercise needs: false only for one of two bells in a gym
 * that said how many of each it has and has no weight twice.
 */
export function hasKettlebellsFor(
  { name, equipment }: { name: string; equipment: readonly string[] },
  weights: unknown,
): boolean {
  if (!equipment.includes('kettlebell') || !TWO_BELLS.test(normalizedName(name))) return true;
  const pairs = readGymWeights(weights).kettlebellPairs;
  return pairs === null || pairs.length > 0;
}
