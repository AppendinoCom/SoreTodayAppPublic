/** The unit a lifter sees weights in and the step they want suggestions to go by. */

export const WEIGHT_UNITS = ['kg', 'lb'] as const;
export type WeightUnit = (typeof WEIGHT_UNITS)[number];

/** How finely suggested weights go; `usual` leaves it to the gym, the plates and the unit. */
export const WEIGHT_STEPS = ['usual', 'fine', 'whole', 'coarse'] as const;
export type SuggestedWeightStep = (typeof WEIGHT_STEPS)[number];

export const POUNDS_PER_KILOGRAM = 2.20462;

/** The usual smallest jump on a bar, in the unit itself. */
const USUAL: Readonly<Record<WeightUnit, number>> = { kg: 2.5, lb: 5 };

const PICKED: Readonly<
  Record<Exclude<SuggestedWeightStep, 'usual'>, Readonly<Record<WeightUnit, number>>>
> = {
  fine: { kg: 0.5, lb: 1 },
  whole: { kg: 1, lb: 2.5 },
  coarse: { kg: 2.5, lb: 5 },
};

const toKilograms = (shown: number, unit: WeightUnit): number =>
  unit === 'kg' ? shown : shown / POUNDS_PER_KILOGRAM;

/** The unit's usual step, in kilograms. */
export const usualStep = (unit: WeightUnit): number => toKilograms(USUAL[unit], unit);

/** The step the lifter picked, in kilograms; null when they left it to the app. */
export const pickedStep = (choice: SuggestedWeightStep, unit: WeightUnit): number | null =>
  choice === 'usual' ? null : toKilograms(PICKED[choice][unit], unit);
