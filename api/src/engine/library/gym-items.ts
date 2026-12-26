/**
 * The app's equipment catalogue (`app/lib/domain/gym/equipment_items.dart`, `coarse_equipment.dart`,
 * `gym_presets.dart`): the ids of what a gym can have, and what the coarse words of exercises and
 * of older gyms stand for.
 */

export const CATALOGUE = {
  freeWeights: [
    'dumbbell',
    'adjustable-dumbbells',
    'dumbbell-handles',
    'barbell',
    'ez-bar',
    'trap-bar',
    'safety-squat-bar',
    'fixed-barbells',
    'weight-plates',
    'kettlebell',
    'medicine-ball',
    'slam-ball',
    'sandbag',
    'weight-vest',
    'dip-belt',
    'ankle-weights',
  ],
  benchesRacks: [
    'flat-bench',
    'adjustable-bench',
    'incline-bench',
    'decline-bench',
    'bench-press-station',
    'preacher-bench',
    'squat-rack',
    'power-rack',
    'smith-machine',
    'pull-up-bar',
    'dip-station',
    'captains-chair',
    'roman-chair',
    'glute-ham-developer',
    'landmine',
    'plyo-box',
    'step-platform',
  ],
  cable: [
    'dual-cable',
    'cable-crossover',
    'single-cable',
    'lat-pulldown',
    'seated-cable-row',
    'rope-attachment',
    'straight-bar-attachment',
    'v-bar-attachment',
    'lat-bar-attachment',
    'd-handles',
    'ankle-strap',
  ],
  machines: [
    'leg-press',
    'hack-squat',
    'pendulum-squat',
    'belt-squat',
    'leg-extension',
    'seated-leg-curl',
    'lying-leg-curl',
    'standing-leg-curl',
    'hip-abductor',
    'hip-adductor',
    'hip-thrust-machine',
    'glute-kickback-machine',
    'standing-calf-raise',
    'seated-calf-raise',
    'chest-press',
    'incline-chest-press',
    'pec-deck',
    'shoulder-press',
    'lateral-raise-machine',
    'row-machine',
    't-bar-row',
    'pulldown-machine',
    'pullover-machine',
    'assisted-pull-up',
    'bicep-curl-machine',
    'triceps-machine',
    'back-extension-machine',
    'reverse-hyper',
    'ab-crunch-machine',
    'rotary-torso',
  ],
  bandsSuspension: [
    'resistance-bands',
    'loop-bands',
    'pull-up-bands',
    'suspension-trainer',
    'gymnastic-rings',
  ],
  cardio: [
    'treadmill',
    'rowing-machine',
    'stationary-bike',
    'recumbent-bike',
    'spin-bike',
    'air-bike',
    'elliptical',
    'stair-climber',
    'ski-erg',
    'arm-ergometer',
    'jump-rope',
    'pool',
  ],
  accessories: [
    'ab-wheel',
    'stability-ball',
    'bosu',
    'foam-roller',
    'exercise-mat',
    'sled',
    'battle-ropes',
    'climbing-rope',
    'stretching-strap',
    'parallettes',
    'hand-gripper',
    'wrist-roller',
    'tire',
    'sledgehammer',
  ],
} as const;

/** The machines and cable parts loaded with plates, and the ones that carry no load themselves. */
const PLATE_LOADED = [
  ...['leg-press', 'hack-squat', 'pendulum-squat', 'belt-squat', 'hip-thrust-machine'],
  ...['seated-calf-raise', 'incline-chest-press', 't-bar-row', 'pulldown-machine', 'reverse-hyper'],
];
const NO_LOAD = [
  ...['rope-attachment', 'straight-bar-attachment', 'v-bar-attachment', 'lat-bar-attachment'],
  ...['d-handles', 'ankle-strap'],
];

/** What a machine or a cable is loaded with; null for anything else (the app's `WeightKind`). */
export function loadOfMachine(id: string): 'stack' | 'plates' | null {
  const machines: readonly string[] = [...CATALOGUE.machines, ...CATALOGUE.cable];
  if (!machines.includes(id) || NO_LOAD.includes(id)) return null;
  return PLATE_LOADED.includes(id) ? 'plates' : 'stack';
}

const ITEMS: ReadonlySet<string> = new Set(Object.values(CATALOGUE).flat());

const BENCHES = [
  'flat-bench',
  'adjustable-bench',
  'incline-bench',
  'decline-bench',
  'bench-press-station',
];

/** The cable columns any single-handle cable exercise can be done on. */
export const CABLE_COLUMNS = ['dual-cable', 'cable-crossover', 'single-cable'];
const CARDIO = CATALOGUE.cardio.filter((id) => id !== 'jump-rope');

/** The items an exercise that lists a coarse word can be done with, any one of them. */
export const COARSE_ITEMS: Readonly<Record<string, readonly string[]>> = {
  barbell: ['barbell'],
  dumbbell: ['dumbbell', 'adjustable-dumbbells', 'dumbbell-handles'],
  kettlebell: ['kettlebell'],
  'ez-bar': ['ez-bar'],
  'trap-bar': ['trap-bar'],
  cable: [...CABLE_COLUMNS, 'lat-pulldown', 'seated-cable-row'],
  machine: CATALOGUE.machines,
  'smith-machine': ['smith-machine'],
  'sled-machine': ['leg-press', 'hack-squat', 'pendulum-squat'],
  band: ['resistance-bands', 'loop-bands', 'pull-up-bands'],
  'pull-up-bar': ['pull-up-bar'],
  'dip-station': ['dip-station', 'captains-chair'],
  bench: BENCHES,
  'added-weight': [
    'weight-plates',
    'dumbbell',
    'adjustable-dumbbells',
    'kettlebell',
    'weight-vest',
    'dip-belt',
  ],
  'stability-ball': ['stability-ball'],
  'medicine-ball': ['medicine-ball', 'slam-ball'],
  bosu: ['bosu'],
  'foam-roller': ['foam-roller'],
  'ab-wheel': ['ab-wheel'],
  rope: ['jump-rope', 'battle-ropes', 'climbing-rope', 'stretching-strap'],
  'cardio-machine': CARDIO,
};

/** What a gym stored with a coarse word is read as having. */
const OLDER_GYM: Readonly<Record<string, readonly string[]>> = {
  cable: [...CABLE_COLUMNS, 'lat-pulldown', 'seated-cable-row'],
  machine: CATALOGUE.machines,
  'sled-machine': ['leg-press', 'hack-squat'],
  band: ['resistance-bands', 'loop-bands'],
  bench: ['flat-bench', 'adjustable-bench'],
  'added-weight': ['weight-plates', 'dip-belt'],
  rope: ['jump-rope'],
  'cardio-machine': ['treadmill', 'stationary-bike', 'elliptical', 'rowing-machine'],
};

/** What a gym has, as items of the catalogue; ids nobody knows are dropped. */
export const gymItemsOf = (stored: readonly string[]): Set<string> =>
  new Set(
    stored.flatMap((id) =>
      Object.hasOwn(OLDER_GYM, id) ? OLDER_GYM[id]! : ITEMS.has(id) ? [id] : [],
    ),
  );

/** The ready-made gyms a lifter on the road can say they train at. */
const PRESETS: Readonly<Record<string, readonly string[]>> = {
  commercial: [...ITEMS],
  home: [
    'adjustable-dumbbells',
    'adjustable-bench',
    'pull-up-bar',
    'resistance-bands',
    'loop-bands',
    'exercise-mat',
    'foam-roller',
    'jump-rope',
  ],
  hotel: [
    'dumbbell',
    'adjustable-bench',
    'stability-ball',
    'exercise-mat',
    'treadmill',
    'stationary-bike',
    'elliptical',
  ],
  bodyweight: ['exercise-mat'],
  outdoors: ['pull-up-bar', 'dip-station', 'parallettes', 'flat-bench', 'step-platform'],
};

export const presetItems = (preset: string): readonly string[] | undefined => PRESETS[preset];
