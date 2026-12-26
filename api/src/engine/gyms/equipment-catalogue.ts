import { CATALOGUE, gymItemsOf, loadOfMachine, presetItems } from '../library/gym-items.js';
import { ITEM_NAMES } from './equipment-names.js';

/**
 * The equipment catalogue as a form shows it: names, categories and which weights an item carries
 * (the app's `equipment_catalogue.dart`, `gym_presets.dart`; fixtures/equipment-catalogue.json).
 */

/** Which weights of an item a gym can say it has. */
export type WeightKind = 'dumbbells' | 'kettlebells' | 'plates' | 'stack' | 'bands';

export interface CatalogueItem {
  id: string;
  name: string;
  /** Null when there is nothing to choose: a bench, a treadmill. */
  weights: WeightKind | null;
  /** Other words a search finds it by, in lower case. */
  words: string[];
}

export interface CatalogueCategory {
  id: string;
  name: string;
  items: CatalogueItem[];
}

export interface GymPreset {
  id: string;
  name: string;
  hint: string;
  equipment: string[];
}

const CATEGORY_NAMES: Record<keyof typeof CATALOGUE, string> = {
  freeWeights: 'Free weights',
  benchesRacks: 'Benches and racks',
  cable: 'Cables',
  machines: 'Machines',
  bandsSuspension: 'Bands and suspension',
  cardio: 'Cardio',
  accessories: 'Accessories',
};

const ON_PLATES = [
  ...['dumbbell-handles', 'barbell', 'ez-bar', 'trap-bar', 'safety-squat-bar', 'weight-plates'],
  'smith-machine',
];
const FREE_KINDS: Readonly<Record<string, WeightKind>> = {
  dumbbell: 'dumbbells',
  'adjustable-dumbbells': 'dumbbells',
  kettlebell: 'kettlebells',
  'resistance-bands': 'bands',
  'loop-bands': 'bands',
  'pull-up-bands': 'bands',
};

/** Names an item had before, or that lifters use for it. */
const OTHER_NAMES: Readonly<Record<string, string>> = {
  'rowing-machine': 'rower erg',
  'row-machine': 'seated row',
  'arm-ergometer': 'arm bike hand bike',
  'stationary-bike': 'exercise bike',
};

const weightKindOf = (id: string): WeightKind | null =>
  FREE_KINDS[id] ?? (ON_PLATES.includes(id) ? 'plates' : loadOfMachine(id));

const itemOf = (id: string, category: string): CatalogueItem => ({
  id,
  name: ITEM_NAMES[id] ?? id,
  weights: weightKindOf(id),
  words: [
    ...new Set(
      [id.replaceAll('-', ' '), category.toLowerCase(), OTHER_NAMES[id] ?? '']
        .join(' ')
        .split(' ')
        .filter((word) => word !== ''),
    ),
  ],
});

export const EQUIPMENT_CATEGORIES: readonly CatalogueCategory[] = Object.entries(CATALOGUE).map(
  ([id, ids]) => ({
    id,
    name: CATEGORY_NAMES[id as keyof typeof CATALOGUE],
    items: ids.map((item) => itemOf(item, id)),
  }),
);

const ORDER = new Map(
  EQUIPMENT_CATEGORIES.flatMap(({ items }) => items).map(({ id }, index) => [id, index]),
);

/**
 * What a gym stored, as items in the order of the catalogue. A word of an older gym stands for its
 * items; an id this server does not know is no item.
 */
export const itemsInOrder = (stored: readonly string[]): string[] =>
  [...gymItemsOf(stored)].sort((a, b) => ORDER.get(a)! - ORDER.get(b)!);

/**
 * Equipment to store: the items in the order of the catalogue, as the app writes them, then the
 * ids a newer app may have put there.
 */
export const equipmentToStore = (chosen: readonly string[]): string[] => [
  ...itemsInOrder(chosen),
  ...new Set(chosen.filter((id) => gymItemsOf([id]).size === 0)),
];

const preset = (id: string, name: string, hint: string): GymPreset => ({
  id,
  name,
  hint,
  equipment: itemsInOrder(presetItems(id) ?? []),
});

/** What a new gym can start from, in the order the app offers it. */
export const GYM_PRESETS: readonly GymPreset[] = [
  preset('commercial', 'Large gym', 'Everything'),
  preset('home', 'Home gym', 'Dumbbells and a bench'),
  preset('hotel', 'Hotel', 'Light dumbbells and cardio'),
  preset('bodyweight', 'Bodyweight', 'No equipment'),
  preset('outdoors', 'Outdoors', 'Bars in a park'),
];

/** What a gym for a day away is called. */
export const TRAVEL_NAMES: Readonly<Record<string, string>> = {
  hotel: 'Hotel gym',
  bodyweight: 'No equipment',
  outdoors: 'Park or outdoors',
};
