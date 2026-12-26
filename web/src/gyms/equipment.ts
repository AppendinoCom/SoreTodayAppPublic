import type { EquipmentCatalogue, Gym, GymWeights } from '../api/types';
import { t } from '../text/text';

/**
 * What a gym can have, as the catalogue of the server lists it (the app's `equipment_catalogue`;
 * fixtures/equipment-catalogue.json).
 */
export type EquipmentCategory = EquipmentCatalogue['categories'][number];
export type EquipmentItem = EquipmentCategory['items'][number];
export type WeightKind = NonNullable<EquipmentItem['weights']>;
export type GymPreset = EquipmentCatalogue['presets'][number];

const haystack = (item: EquipmentItem): string =>
  [item.name, ...item.words].join(' ').toLowerCase();

/**
 * The items every word of `query` is found in, by category, with those that have none left out;
 * the whole catalogue for a blank one.
 */
export function searchEquipment(
  categories: readonly EquipmentCategory[],
  query: string,
): EquipmentCategory[] {
  const words = query.toLowerCase().split(/\s+/).filter(Boolean);
  return categories
    .map((category) => ({
      ...category,
      items: category.items.filter((item) => {
        const text = haystack(item);
        return words.every((word) => text.includes(word));
      }),
    }))
    .filter(({ items }) => items.length > 0);
}

/** What a gym editor holds while the gym is being changed. */
export interface GymDraft {
  name: string;
  note: string;
  /** The ticked items. */
  items: ReadonlySet<string>;
  weights: GymWeights | null;
}

export const EMPTY_DRAFT: GymDraft = { name: '', note: '', items: new Set(), weights: null };

export const draftOf = (gym: Gym): GymDraft => ({
  name: gym.name,
  note: gym.note ?? '',
  items: new Set(gym.items),
  weights: gym.weights,
});

export function toggledItem(items: ReadonlySet<string>, id: string): Set<string> {
  const next = new Set(items);
  if (!next.delete(id)) next.add(id);
  return next;
}

/** With every item of a category ticked, or none. */
export function withCategory(
  items: ReadonlySet<string>,
  category: EquipmentCategory,
  on: boolean,
): Set<string> {
  const next = new Set(items);
  for (const { id } of category.items) {
    if (on) next.add(id);
    else next.delete(id);
  }
  return next;
}

/**
 * With the equipment of a ready-made gym. Weights already set stay, and so does a name unless it
 * is still the one of another ready-made gym.
 */
export function withPreset(
  draft: GymDraft,
  preset: GymPreset,
  presets: readonly GymPreset[],
): GymDraft {
  const name = draft.name.trim();
  const untouched = name === '' || presets.some((each) => each.name === name);
  return {
    ...draft,
    name: untouched ? preset.name : draft.name,
    items: new Set(preset.equipment),
  };
}

const WEIGHT_KINDS: readonly WeightKind[] = [
  'dumbbells',
  'kettlebells',
  'plates',
  'stack',
  'bands',
];

/** The kinds of weights the ticked items are loaded with, in the order the editor shows them. */
export function weightKindsOf(
  categories: readonly EquipmentCategory[],
  items: ReadonlySet<string>,
): WeightKind[] {
  const kinds = new Set(
    categories.flatMap((category) =>
      category.items.filter(({ id }) => items.has(id)).map(({ weights }) => weights),
    ),
  );
  return WEIGHT_KINDS.filter((kind) => kinds.has(kind));
}

export const sameItems = (a: ReadonlySet<string>, b: readonly string[]): boolean =>
  a.size === b.length && b.every((id) => a.has(id));

/** The weights as text, whatever order their parts were said in. */
const weightsKey = (weights: GymWeights | null): string =>
  JSON.stringify(Object.entries(weights ?? {}).sort(([a], [b]) => a.localeCompare(b)));

/** Whether two drafts say the same; spaces around a name or a note aside. */
export function sameDraft(a: GymDraft, b: GymDraft): boolean {
  return (
    a.name.trim() === b.name.trim() &&
    a.note.trim() === b.note.trim() &&
    sameItems(a.items, [...b.items]) &&
    weightsKey(a.weights) === weightsKey(b.weights)
  );
}

/** "Bodyweight only", "1 piece of equipment", "24 pieces of equipment". */
export function equipmentCount(count: number): string {
  if (count === 0) return t('Bodyweight only');
  return t('{count, plural, one{{count} piece of equipment} other{{count} pieces of equipment}}', {
    count,
  });
}

export interface GymInput {
  name: string;
  equipment: string[];
  note: string | null;
  weights: GymWeights | null;
}

/** What a gym left without a name is called. */
const USUAL_NAME = t('My gym');

/** The draft as it is stored. */
export const inputOf = ({ name, note, items, weights }: GymDraft): GymInput => ({
  name: name.trim() || USUAL_NAME,
  equipment: [...items],
  note: note.trim() || null,
  weights,
});
