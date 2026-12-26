import { POUNDS_PER_KILOGRAM, type WeightUnit } from '../loads/lifter-unit.js';
import type { Focus } from '../week-planner/item.js';
import type { SmartLift } from './smart.js';

/** What a started Smart workout is called and says, in the app's words. */

const FOCUS_NAMES: Readonly<Record<Focus, string>> = {
  fullBody: 'Full body',
  upper: 'Upper',
  lower: 'Lower',
  push: 'Push',
  pull: 'Pull',
  legs: 'Legs',
};

/** `Side Delts` as the app writes it: `Side delts`. */
const muscleName = (muscle: string): string =>
  `${muscle.slice(0, 1)}${muscle.slice(1).toLowerCase()}`;

/** The day of the split, or up to three of the muscles it trains. */
export const sessionTitle = (focus: Focus | null, muscles: readonly string[]): string =>
  focus === null ? muscles.slice(0, 3).map(muscleName).join(', ') : FOCUS_NAMES[focus];

const weightText = (kilograms: number, unit: WeightUnit): string => {
  const shown = unit === 'kg' ? kilograms : kilograms * POUNDS_PER_KILOGRAM;
  return `${Number(shown.toFixed(2))} ${unit}`;
};

/**
 * The note an exercise takes into the workout when its weight is a first guess no tip can make:
 * never done, or worked out from another rep range or lift.
 */
export function firstTimeNote({ load }: SmartLift, unit: WeightUnit): string | null {
  if (load === null || load.source === 'progression') return null;
  return `First time: start around ${weightText(load.kilograms, unit)} and find a weight that leaves two reps in reserve.`;
}
