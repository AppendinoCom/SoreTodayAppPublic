import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/equipment-catalogue.json';
import {
  draftOf,
  EMPTY_DRAFT,
  equipmentCount,
  inputOf,
  sameDraft,
  searchEquipment,
  toggledItem,
  weightKindsOf,
  withCategory,
  withPreset,
  type EquipmentCategory,
  type WeightKind,
} from './equipment';

/** Other words the server finds an item by, beside its id and category. */
const WORDS: Record<string, string> = {
  'rowing-machine': 'rower erg',
  'row-machine': 'seated row',
  'arm-ergometer': 'arm bike hand bike',
  'stationary-bike': 'exercise bike',
};

/** The catalogue as the server gives it, built from the shared fixture. */
const categories: EquipmentCategory[] = shared.categories.map(({ id, name }) => ({
  id,
  name,
  items: shared.items
    .filter((item) => item.category === id)
    .map((item) => ({
      id: item.id,
      name: item.name,
      weights: item.weights as WeightKind | null,
      words: `${item.id.replaceAll('-', ' ')} ${id.toLowerCase()} ${WORDS[item.id] ?? ''}`.split(
        ' ',
      ),
    })),
}));
const idsOf = (found: readonly EquipmentCategory[]) =>
  found.flatMap(({ items }) => items.map(({ id }) => id));

describe('searchEquipment', () => {
  it.each(shared.searches)('finds what the app finds for "$query"', ({ query, ids, count }) => {
    const found = idsOf(searchEquipment(categories, query));
    if (ids) expect(found).toEqual(ids);
    else expect(found).toHaveLength(count!);
  });

  it('leaves out a category with nothing in it', () => {
    expect(searchEquipment(categories, 'ROWER')).toHaveLength(1);
  });
});

describe('a gym being edited', () => {
  const presets = ['Commercial gym', 'Home gym'].map((name, index) => ({
    ...{ id: name, name, hint: '' },
    equipment: Object.values(shared.presets)[index]!,
  }));
  const [first, second] = presets;

  it('takes the equipment of a ready-made gym and its name while none was typed', () => {
    const started = withPreset(EMPTY_DRAFT, first!, presets);
    expect(started.name).toBe(first!.name);
    expect([...started.items]).toEqual(first!.equipment);
    expect(withPreset(started, second!, presets).name).toBe(second!.name);
    expect(withPreset({ ...started, name: 'Cellar' }, second!, presets).name).toBe('Cellar');
  });

  it('keeps the weights when it starts from a ready-made gym', () => {
    const weights = { dumbbells: [10, 20] };
    expect(withPreset({ ...EMPTY_DRAFT, weights }, first!, presets).weights).toBe(weights);
  });

  it('ticks one item, all of a category and none of it', () => {
    const category = categories[0]!;
    const all = withCategory(new Set(['treadmill']), category, true);
    expect(all.size).toBe(category.items.length + 1);
    expect([...withCategory(all, category, false)]).toEqual(['treadmill']);
    expect([...toggledItem(new Set(['treadmill']), 'treadmill')]).toEqual([]);
  });

  it('asks for the weights of what is ticked, in one order', () => {
    expect(weightKindsOf(categories, new Set())).toEqual([]);
    expect(weightKindsOf(categories, new Set(['barbell', 'dumbbell', 'treadmill']))).toEqual([
      'dumbbells',
      'plates',
    ]);
  });

  it('is unchanged once a change is undone', () => {
    const gym = {
      ...{ id: 'gym-1', name: 'City Gym', note: null, position: 0, updated_at: '' },
      ...{ equipment: ['barbell'], items: ['barbell', 'dumbbell'], weights: null },
    };
    const draft = draftOf(gym);
    expect(sameDraft(draft, { ...draft, name: ' City Gym ', note: ' ' })).toBe(true);
    const without = { ...draft, items: toggledItem(draft.items, 'barbell') };
    expect(sameDraft(draft, without)).toBe(false);
    const back = { ...without, items: toggledItem(without.items, 'barbell') };
    expect(sameDraft(draft, back)).toBe(true);
    expect(sameDraft(draft, { ...draft, weights: { dumbbells: [10] } })).toBe(false);
  });

  it('is unchanged when its weights are said in another order', () => {
    const stack = { min: 5, max: 100, step: 5 };
    const one = { ...EMPTY_DRAFT, weights: { dumbbells: [10], stack } };
    expect(sameDraft(one, { ...EMPTY_DRAFT, weights: { stack, dumbbells: [10] } })).toBe(true);
  });

  it('is stored without blank ends, and never without a name', () => {
    const draft = { ...EMPTY_DRAFT, name: '  ', note: ' Open late ', items: new Set(['barbell']) };
    expect(inputOf(draft)).toEqual({
      ...{ name: 'My gym', equipment: ['barbell'], note: 'Open late', weights: null },
    });
    expect(inputOf({ ...draft, name: ' Cellar ', note: ' ' })).toMatchObject({
      name: 'Cellar',
      note: null,
    });
  });

  it('says how much it has', () => {
    expect([0, 1, 24].map(equipmentCount)).toEqual([
      'Bodyweight only',
      '1 piece of equipment',
      '24 pieces of equipment',
    ]);
  });
});
