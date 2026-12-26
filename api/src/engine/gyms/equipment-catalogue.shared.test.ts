import { describe, expect, it } from 'vitest';
import fixture from '../../../../fixtures/equipment-catalogue.json' with { type: 'json' };
import {
  EQUIPMENT_CATEGORIES,
  equipmentToStore,
  GYM_PRESETS,
  itemsInOrder,
} from './equipment-catalogue.js';

interface Shared {
  categories: { id: string; name: string }[];
  items: { id: string; name: string; category: string; weights: string | null }[];
  presets: Record<string, string[]>;
  reads: { name: string; stored: string[]; items: string[] }[];
}

const shared = fixture as Shared;

/** The app holds its own catalogue to the same file. */
describe('the equipment catalogue', () => {
  it('has the items of the app, by the same names and with the same weights', () => {
    expect(EQUIPMENT_CATEGORIES.map(({ id, name }) => ({ id, name }))).toEqual(shared.categories);
    expect(
      EQUIPMENT_CATEGORIES.flatMap(({ id: category, items }) =>
        items.map(({ id, name, weights }) => ({ id, name, category, weights })),
      ),
    ).toEqual(shared.items);
  });

  it('starts a gym from the same ready-made lists', () => {
    expect(Object.fromEntries(GYM_PRESETS.map((each) => [each.id, each.equipment]))).toEqual(
      shared.presets,
    );
  });

  it.each(shared.reads)('$name', ({ stored, items }) => {
    expect(itemsInOrder(stored)).toEqual(items);
  });

  it('keeps an id of a newer app behind the items it stores', () => {
    expect(equipmentToStore(['hoverboard', 'treadmill', 'hoverboard', 'dumbbell'])).toEqual([
      'dumbbell',
      'treadmill',
      'hoverboard',
    ]);
  });
});
