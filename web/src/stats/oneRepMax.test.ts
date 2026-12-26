import { describe, expect, it } from 'vitest';
import cases from '../../../fixtures/load-table.json';
import { oneRepMaxOf } from './oneRepMax';

describe('the 1RM calculator, by the cases it shares with the app', () => {
  it.each(cases.cases)('$name', ({ weight, reps, oneRepMax }) => {
    const max = oneRepMaxOf(weight, reps);
    if (oneRepMax === null || max === null) {
      expect(max).toBe(oneRepMax);
      return;
    }
    expect(max).toBeCloseTo(oneRepMax, 2);
  });

  it('knows no part of a rep', () => {
    expect(oneRepMaxOf(100, 2.5)).toBeNull();
    expect(oneRepMaxOf(NaN, 5)).toBeNull();
  });
});
