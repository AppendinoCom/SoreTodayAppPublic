import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/lifter-units.json';
import { displayedWeight, formatWeightOf, fromDisplayedWeight, type WeightUnit } from './appPrefs';
import { asksForEffort, effortText, showEffort, storeEffort, tracksEffort } from './effort';

type Scale = Parameters<typeof showEffort>[1];

/** The cases the app reads too (`fixtures/lifter-units.json`). */
describe('weights and effort as the lifter reads them', () => {
  it('shows a stored weight in their unit and stores what they type in kilograms', () => {
    for (const { unit, stored, shown } of shared.weights)
      expect(displayedWeight(stored, unit as WeightUnit)).toBe(shown);
    for (const { typed, stored } of shared.typedPounds)
      expect(fromDisplayedWeight(typed, 'lb')).toBeCloseTo(stored, 5);
    expect(fromDisplayedWeight(82.5, 'kg')).toBe(82.5);
    expect(formatWeightOf(60, 'lb')).toBe('132.3 lb');
  });

  it('shows and stores effort on their scale', () => {
    for (const { scale, stored, shown } of shared.effort)
      expect(showEffort(stored, scale as Scale)).toBe(shown);
    for (const { scale, typed, stored } of shared.typedEffort)
      if (typed !== null) expect(storeEffort(typed, scale as Scale)).toBe(stored);
    expect(effortText(2, 'rpe')).toBe('RPE 8');
    expect(effortText(2, 'rir')).toBe('RIR 2');
  });

  it('knows where effort is tracked and asked for', () => {
    for (const { setting, own, tracked } of shared.tracked)
      expect(tracksEffort(setting, own)).toBe(tracked);
    for (const { name, sets, asked } of shared.asked) expect(asksForEffort(sets), name).toBe(asked);
  });
});
