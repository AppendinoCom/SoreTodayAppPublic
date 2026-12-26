import { FIGURE_MUSCLES } from './outline';

/**
 * Which muscles of the figure an exercise works, and how much of a set each takes: the app's
 * `muscle_load.dart`, as the API counts it. `muscleShares.test.ts` holds it to the API's.
 */

const SECONDARY_SHARE = 0.5;

/** What a name of a whole region, or of the whole body, stands for. */
const SPREAD: Readonly<Record<string, Readonly<Record<string, number>>>> = {
  back: { Lats: 1, 'Mid Back': 1, Traps: 0.5, 'Lower Back': 0.5 },
  shoulders: { 'Front Delts': 1, 'Side Delts': 1, 'Rear Delts': 0.5 },
  legs: { Quads: 1, Hamstrings: 1, Glutes: 1, Calves: 0.5, Adductors: 0.5 },
  'full body': {
    Quads: 0.5,
    Hamstrings: 0.5,
    Glutes: 0.5,
    Chest: 0.5,
    Lats: 0.5,
    'Mid Back': 0.5,
    'Front Delts': 0.5,
    'Side Delts': 0.5,
    Abs: 0.5,
  },
};

/** `side-delts`, `Side Delts` and ` side delts` are one. */
const keyOf = (muscle: string) =>
  muscle
    .trim()
    .toLowerCase()
    .replace(/[-_\s]+/g, ' ');

const BY_KEY = new Map(FIGURE_MUSCLES.map((muscle) => [keyOf(muscle), muscle]));

function sharesOf(name: string): Readonly<Record<string, number>> {
  const muscle = BY_KEY.get(keyOf(name));
  return SPREAD[keyOf(name)] ?? (muscle === undefined ? {} : { [muscle]: 1 });
}

/** The share of a set each muscle takes, from 0 to 1; one reached twice keeps the larger. */
export function exerciseShares(
  primary: readonly string[],
  secondary: readonly string[],
): Map<string, number> {
  const shares = new Map<string, number>();
  const add = (names: readonly string[], factor: number) => {
    for (const name of names)
      for (const [muscle, share] of Object.entries(sharesOf(name)))
        shares.set(muscle, Math.max(share * factor, shares.get(muscle) ?? 0));
  };
  add(primary, 1);
  add(secondary, SECONDARY_SHARE);
  return shares;
}
