import type { GymWeights } from '../../api/types';
import { fromDisplayedWeight, type PlatesConfig, type WeightUnit } from '../../prefs/appPrefs';
import { withPart } from './weightLists';
import { toGram } from './weightSeries';

/**
 * The bars, plates and machine stacks of a gym (the app's `gym_weights_sheet.dart`;
 * fixtures/gym-weight-edits.json). Kilograms.
 */

const PLATES: Record<WeightUnit, readonly number[]> = {
  kg: [50, 25, 20, 15, 10, 5, 2.5, 2, 1.25, 1, 0.5, 0.25],
  lb: [100, 55, 45, 35, 25, 10, 5, 2.5, 1.25].map((value) => fromDisplayedWeight(value, 'lb')),
};

const same = (a: number, b: number): boolean => Math.abs(a - b) < 0.001;
const heaviestFirst = (plates: readonly number[]): number[] => [...plates].sort((a, b) => b - a);

/** The sizes offered, with any odd one the gym already has. */
export const plateChoices = (unit: WeightUnit, plates: readonly number[]): number[] =>
  heaviestFirst([
    ...PLATES[unit],
    ...plates.filter((plate) => !PLATES[unit].some((offered) => same(offered, plate))),
  ]);

export const hasPlate = ({ plates }: PlatesConfig, kilograms: number): boolean =>
  plates.some((plate) => same(plate, kilograms));

/** With a plate ticked or unticked; the last one stays. */
export function toggledPlate(config: PlatesConfig, kilograms: number): PlatesConfig {
  if (!hasPlate(config, kilograms))
    return { ...config, plates: heaviestFirst([...config.plates, kilograms]) };
  const rest = config.plates.filter((plate) => !same(plate, kilograms));
  return rest.length === 0 ? config : { ...config, plates: rest };
}

/** The gym's own bars and plates; null goes back to those of the settings. */
export const withPlates = (
  weights: GymWeights | null,
  plates: PlatesConfig | null,
): GymWeights | null => withPart(weights, 'plates', plates && { ...plates });

export type Stack = NonNullable<GymWeights['stack']>;

/** The stack with one number changed; null when it would make no sense. */
export function changedStack(stack: Stack, change: Partial<Stack>): Stack | null {
  const next = { ...stack, ...change };
  const { min, max, step } = next;
  if (![min, max, step].every((value) => Number.isFinite(value) && value >= 0)) return null;
  return step <= 0 || max <= min
    ? null
    : { ...next, min: toGram(min), max: toGram(max), step: toGram(step) };
}
