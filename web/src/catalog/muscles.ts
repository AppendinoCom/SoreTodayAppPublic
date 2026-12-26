/** The muscles exercises are filed under (the app's `domain/library/muscles.dart`). */

/** Every muscle of the vocabulary under its region, head to toe, the general name first. */
export const MUSCLES_BY_REGION: readonly { region: string; muscles: readonly string[] }[] = [
  { region: 'Chest', muscles: ['Chest'] },
  { region: 'Back', muscles: ['Back', 'Lats', 'Mid Back', 'Lower Back', 'Traps', 'Neck'] },
  { region: 'Shoulders', muscles: ['Shoulders', 'Front Delts', 'Side Delts', 'Rear Delts'] },
  { region: 'Arms', muscles: ['Biceps', 'Triceps', 'Forearms'] },
  { region: 'Core', muscles: ['Abs', 'Obliques', 'Serratus'] },
  {
    region: 'Legs',
    muscles: [
      ...['Legs', 'Quads', 'Hamstrings', 'Glutes', 'Adductors', 'Abductors'],
      ...['Hip Flexors', 'Calves'],
    ],
  },
  { region: 'Cardio', muscles: ['Cardio'] },
  { region: 'Other', muscles: ['Full Body'] },
];

/** Names that stand for their whole region: an exercise for the lats is also one for the back. */
const WHOLE_REGION = new Set(['Back', 'Shoulders', 'Legs']);

/** `side-delts`, `Side Delts` and ` side delts` are one muscle. */
const keyOf = (muscle: string): string =>
  muscle
    .trim()
    .toLowerCase()
    .replace(/[-_\s]+/g, ' ');

const KNOWN = new Map(
  MUSCLES_BY_REGION.flatMap(({ region, muscles }) =>
    muscles.map((name) => [keyOf(name), { name, region }] as const),
  ),
);
const ORDER = new Map([...KNOWN.values()].map(({ name }, index) => [name, index]));

/** The vocabulary's spelling of a muscle, or the name itself when it is none of it. */
export const canonicalMuscle = (muscle: string): string =>
  KNOWN.get(keyOf(muscle))?.name ?? muscle.trim();

/**
 * Whether an exercise for `muscle` answers a search for `wanted`: the same muscle, or any of the
 * region when `wanted` names a whole one (`Back` finds lats, `Lats` only lats).
 */
export function muscleMatches(wanted: string, muscle: string): boolean {
  if (keyOf(wanted) === keyOf(muscle)) return true;
  const known = KNOWN.get(keyOf(wanted));
  return (
    known !== undefined &&
    WHOLE_REGION.has(known.name) &&
    KNOWN.get(keyOf(muscle))?.region === known.region
  );
}

/** Head to toe, then names the vocabulary does not know, then none at all. */
export function byBody(a: string, b: string): number {
  if ((a === '') !== (b === '')) return a === '' ? 1 : -1;
  const [aAt, bAt] = [ORDER.get(a), ORDER.get(b)];
  if (aAt !== undefined && bAt !== undefined) return aAt - bAt;
  if (aAt !== undefined || bAt !== undefined) return aAt === undefined ? 1 : -1;
  return a.localeCompare(b);
}
