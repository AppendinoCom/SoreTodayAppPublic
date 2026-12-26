/** How an exercise is loaded, told from its name and equipment, as the app tells it. */

/** What the plates of an exercise go on (the app's `BarKind`). */
export const BAR_KINDS = [
  'barbell',
  'dumbbell',
  'otherBar',
  'ezBar',
  'smithMachine',
  'trapBar',
  'none',
] as const;
export type BarKind = (typeof BAR_KINDS)[number];

const DUMBBELL_SHORT = /(^|\s)db(\s|$)/;

const DUMBBELL = [
  'dumbbell',
  'hammer curl',
  'concentration',
  'lateral raise',
  'front raise',
  'rear delt',
];

const NO_PLATES = [
  'cable',
  'machine',
  'pec deck',
  'leg press',
  'leg curl',
  'leg extension',
  'pulldown',
  'hip abduction',
  'hyperextension',
  'roman chair',
  'pull up',
  'pullup',
  'chin up',
  'chinup',
  'dip',
  'push up',
  'pushup',
  'bodyweight',
  'band',
  'kettlebell',
  'medicine ball',
  'stability ball',
  'swiss ball',
  'bosu',
  'foam roller',
  'ab wheel',
  'rope',
  'plank',
  'vacuum',
  'dead hang',
];

/**
 * The bar of an exercise (the app's `detectBarKind`); null where plates make no sense. An exercise
 * nothing is known about counts as a barbell one; one with equipment only when it names a barbell.
 */
export function detectBarKind(name: string, equipment: readonly string[] = []): BarKind | null {
  const text = [name, ...equipment].join(' ').toLowerCase().replaceAll('-', ' ');
  const has = (words: readonly string[]) => words.some((word) => text.includes(word));
  if (text.includes('smith')) return 'smithMachine';
  if (has(NO_PLATES)) return null;
  if (has(['ez bar', 'preacher curl'])) return 'ezBar';
  if (has(['trap bar', 'hex bar'])) return 'trapBar';
  if (has(DUMBBELL) || DUMBBELL_SHORT.test(text)) return 'dumbbell';
  return equipment.length === 0 || equipment.includes('barbell') ? 'barbell' : null;
}

const BODYWEIGHT = new Set(['bodyweight', 'pull-up-bar', 'dip-station', 'added-weight']);

/**
 * Whether what the lifter enters as weight is added to their own (the app's
 * `isBodyweightExercise`): the first equipment decides.
 */
export const isBodyweight = (equipment: readonly string[]): boolean =>
  equipment[0] !== undefined && BODYWEIGHT.has(equipment[0]);
