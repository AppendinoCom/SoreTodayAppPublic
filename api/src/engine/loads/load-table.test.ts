import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/load-table.json' with { type: 'json' };
import { POUNDS_PER_KILOGRAM, type SuggestedWeightStep, type WeightUnit } from './lifter-unit.js';
import { loadTable } from './load-table.js';
import { WeightGrid } from './weight-grid.js';

describe('the loads of a one-rep max, by the cases shared with the app', () => {
  it.each(shared.cases)('$name', ({ unit, step, weight, reps, oneRepMax, loads }) => {
    if (oneRepMax === null || loads === null || weight === null) {
      expect(loads).toBeNull();
      return;
    }
    const perKilogram = unit === 'lb' ? POUNDS_PER_KILOGRAM : 1;
    const grid = new WeightGrid({
      unit: unit as WeightUnit,
      choice: step as SuggestedWeightStep,
    });
    const max = (reps === 1 ? weight : weight * (1 + reps / 30)) / perKilogram;
    const table = loadTable(max, grid);
    expect(table.map((row) => row.reps)).toEqual([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);
    table.forEach((row, at) => expect(row.weight * perKilogram).toBeCloseTo(loads[at]!, 2));
  });
});
