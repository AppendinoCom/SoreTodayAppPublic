import { describe, expect, it } from 'vitest';
import { gymData } from './rows.js';

const gym = (extra: Record<string, unknown>) => gymData.safeParse({ name: 'Gym', ...extra });

describe('the weights of a gym', () => {
  it('are null when a gym does not say, as an old app sends it', () => {
    expect(gym({}).data?.weights).toBeNull();
    expect(gym({ weights: null }).data?.weights).toBeNull();
  });

  it('take every part, each one optional', () => {
    const weights = {
      dumbbells: [2.5, 5, 7.5],
      kettlebells: [8, 16],
      kettlebellCounts: [{ kg: 16, count: 2 }],
      plates: { bar: 20, dumbbell: 2.5, otherBar: 0, plates: [20, 10, 1.25] },
      stack: { min: 0, max: 100, step: 2.5 },
    };
    expect(gym({ weights }).data?.weights).toEqual(weights);
    expect(gym({ weights: {} }).data?.weights).toEqual({});
    expect(gym({ weights: { plates: { bar: 15 } } }).data?.weights).toEqual({
      plates: { bar: 15 },
    });
  });

  it('take bands lightest first, each with only a colour required', () => {
    const weights = {
      bands: [
        { color: '#D94141', name: 'Light', minKg: 7, maxKg: 16 },
        { color: '#2B2B2B', minKg: 20, maxKg: 20, count: 2 },
        { color: '#3E9B4F' },
      ],
    };
    expect(gym({ weights }).data?.weights).toEqual(weights);
  });

  it('keep keys a newer app adds', () => {
    const weights = { dumbbells: [10], chains: ['light'], plates: { bar: 20, collars: 2.5 } };
    expect(gym({ weights }).data?.weights).toEqual(weights);
  });

  it.each([
    ['a dumbbell of nothing', { dumbbells: [0] }],
    ['a negative kettlebell', { kettlebells: [-4] }],
    ['no kettlebells of a weight', { kettlebellCounts: [{ kg: 16, count: 0 }] }],
    ['half a kettlebell', { kettlebellCounts: [{ kg: 16, count: 1.5 }] }],
    ['a count without its weight', { kettlebellCounts: [{ count: 2 }] }],
    ['a weight as text', { dumbbells: ['10'] }],
    ['too many dumbbells', { dumbbells: Array.from({ length: 201 }, (_, i) => i + 1) }],
    ['a negative bar', { plates: { bar: -1 } }],
    ['a plate of nothing', { plates: { plates: [20, 0] } }],
    ['a stack that ends below its start', { stack: { min: 50, max: 50, step: 5 } }],
    ['a stack without a step', { stack: { min: 0, max: 100, step: 0 } }],
    ['a stack missing its top', { stack: { min: 0, step: 5 } }],
    ['a band without a colour', { bands: [{ name: 'Light' }] }],
    ['a band colour by name', { bands: [{ color: 'red' }] }],
    ['no bands of a colour', { bands: [{ color: '#D94141', count: 0 }] }],
    ['a band that pulls nothing', { bands: [{ color: '#D94141', minKg: 0 }] }],
    ['a list instead of an object', [10, 20]],
    ['a number', 20],
  ])('refuse %s', (_, weights) => {
    expect(gym({ weights }).success).toBe(false);
  });

  it('leave equipment open: catalogue ids and the coarse ids of old apps alike', () => {
    const equipment = ['dumbbell', 'rowing-machine', 'leg-press', 'machine', 'cardio-machine'];
    expect(gym({ equipment }).data?.equipment).toEqual(equipment);
    expect(gym({ equipment: ['x'.repeat(201)] }).success).toBe(false);
  });
});
