/**
 * The app's muscle vocabulary and how a set of an exercise is shared among the muscles
 * (`app/lib/domain/library/muscles.dart`, `app/lib/domain/recovery/muscle_load.dart`). The app
 * is the reference: the weekly muscle volume of the API must equal the app's, pinned by the shared
 * cases in `fixtures/weekly-muscle-volume.json`.
 */

/** Every muscle of the vocabulary, head to toe, the general name of a region first. */
export const MUSCLE_VOCABULARY = [
  'Chest',
  'Back',
  'Lats',
  'Mid Back',
  'Lower Back',
  'Traps',
  'Neck',
  'Shoulders',
  'Front Delts',
  'Side Delts',
  'Rear Delts',
  'Biceps',
  'Triceps',
  'Forearms',
  'Abs',
  'Obliques',
  'Serratus',
  'Legs',
  'Quads',
  'Hamstrings',
  'Glutes',
  'Adductors',
  'Abductors',
  'Hip Flexors',
  'Calves',
  'Cardio',
  'Full Body',
] as const;

/** How much of a set a secondary muscle of an exercise takes (the app's `secondaryShare`). */
export const SECONDARY_SHARE = 0.5;

/** What an exercise filed under a whole region, or the whole body, works, and how much. */
const SPREAD: Readonly<Record<string, Readonly<Record<string, number>>>> = {
  Back: { Lats: 1, 'Mid Back': 1, Traps: 0.5, 'Lower Back': 0.5 },
  Shoulders: { 'Front Delts': 1, 'Side Delts': 1, 'Rear Delts': 0.5 },
  Legs: { Quads: 1, Hamstrings: 1, Glutes: 1, Calves: 0.5, Adductors: 0.5 },
  'Full Body': {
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

/**
 * The muscles the figure shows, head to toe: one muscle group each; regions and cardio are spread
 * or left out (the app's `recoveryMuscles`).
 */
export const FIGURE_MUSCLES: readonly string[] = MUSCLE_VOCABULARY.filter(
  (muscle) => !(muscle in SPREAD) && muscle !== 'Cardio',
);

const FOLLOWED = new Set<string>(FIGURE_MUSCLES);

/** The parts of the body the figure's muscles belong to, head to toe (the app's `MuscleRegion`). */
export const REGIONS = ['chest', 'back', 'shoulders', 'arms', 'core', 'legs'] as const;
export type Region = (typeof REGIONS)[number];

const REGION_OF: Readonly<Record<string, Region>> = {
  Chest: 'chest',
  Lats: 'back',
  'Mid Back': 'back',
  'Lower Back': 'back',
  Traps: 'back',
  Neck: 'back',
  'Front Delts': 'shoulders',
  'Side Delts': 'shoulders',
  'Rear Delts': 'shoulders',
  Biceps: 'arms',
  Triceps: 'arms',
  Forearms: 'arms',
  Abs: 'core',
  Obliques: 'core',
  Serratus: 'core',
};

/** The part of the body a muscle of the figure belongs to; what is not above belongs to the legs. */
export const regionOf = (muscle: string): Region => REGION_OF[muscle] ?? 'legs';

/** The part of the body of any muscle of the vocabulary, whole regions and cardio among them. */
export function muscleRegionOf(muscle: string): Region | 'cardio' | 'other' {
  const name = canonicalMuscle(muscle);
  if (name === 'Cardio') return 'cardio';
  if (!NAME_BY_KEY.has(muscleKey(name)) || name === 'Full Body') return 'other';
  return name === 'Back' || name === 'Shoulders' ? (name.toLowerCase() as Region) : regionOf(name);
}

const WHOLE_REGIONS: ReadonlySet<string> = new Set(['Back', 'Shoulders', 'Legs']);

/** The same muscle, or any muscle of the region when `wanted` names a whole one. */
export function muscleMatches(wanted: string, muscle: string): boolean {
  if (muscleKey(wanted) === muscleKey(muscle)) return true;
  const name = canonicalMuscle(wanted);
  return WHOLE_REGIONS.has(name) && muscleRegionOf(muscle) === muscleRegionOf(name);
}

/** A muscle name as it is compared: `side-delts`, `Side Delts` and ` side delts` are one. */
export function muscleKey(muscle: string): string {
  return muscle
    .trim()
    .toLowerCase()
    .replace(/[-_\s]+/g, ' ');
}

const NAME_BY_KEY = new Map<string, string>(MUSCLE_VOCABULARY.map((m) => [muscleKey(m), m]));

/** The vocabulary's spelling of `muscle`, or the name trimmed when the vocabulary does not know it. */
export function canonicalMuscle(muscle: string): string {
  return NAME_BY_KEY.get(muscleKey(muscle)) ?? muscle.trim();
}

/**
 * The followed muscles a name stands for, each with its share of a set: itself for a single
 * muscle, the muscles of a region for a region's name, nothing for cardio and unknown names.
 */
export function muscleShares(muscle: string): Readonly<Record<string, number>> {
  const name = canonicalMuscle(muscle);
  const spread = SPREAD[name];
  if (spread !== undefined) return spread;
  return FOLLOWED.has(name) ? { [name]: 1 } : {};
}

/**
 * How much of each set of an exercise every followed muscle takes: its primary muscles fully, its
 * secondary ones {@link SECONDARY_SHARE} of it; a muscle reached twice keeps the larger share.
 */
export function exerciseShares(
  primaryMuscles: readonly string[],
  secondaryMuscles: readonly string[],
): Map<string, number> {
  const shares = new Map<string, number>();
  const add = (muscles: readonly string[], factor: number) => {
    for (const muscle of muscles) {
      for (const [name, share] of Object.entries(muscleShares(muscle))) {
        const taken = share * factor;
        if (taken > (shares.get(name) ?? 0)) shares.set(name, taken);
      }
    }
  };
  add(primaryMuscles, 1);
  add(secondaryMuscles, SECONDARY_SHARE);
  return shares;
}

/** The followed muscles reached through the primary muscles of an exercise. */
export function primaryReach(primaryMuscles: readonly string[]): Set<string> {
  return new Set(primaryMuscles.flatMap((muscle) => Object.keys(muscleShares(muscle))));
}
