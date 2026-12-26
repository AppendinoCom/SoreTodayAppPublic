import { describe, expect, it } from 'vitest';
import type { GymWeights } from '../../api/types';
import shared from '../../../../fixtures/gym-weight-edits.json';
import type { WeightKind } from '../equipment';
import { weightKindSummary, weightsPreview } from './weightText';

const usual = { ...shared.usual, stack: { min: 5, max: 100, step: 5 } };
const said = (weights: GymWeights | null, kind: WeightKind, unit: 'kg' | 'lb' = 'kg') =>
  weightKindSummary(weights, kind, usual, unit);

describe('what a gym says about its weights', () => {
  it('names the usual set while the gym has no list of its own', () => {
    expect(said(null, 'dumbbells')).toBe('Usual set · 26 weights · 1–50 kg');
    expect(said(null, 'stack')).toBe('Usual set · 5–100 kg, steps of 5 kg');
    expect(said(null, 'plates')).toBe('As in Settings');
    expect(said(null, 'bands')).toBe('Not listed · any colour');
  });

  it('gives the ends of its own list, in the unit of the lifter', () => {
    expect(said({ dumbbells: [30, 10, 20] }, 'dumbbells')).toBe('3 weights · 10–30 kg');
    expect(said({ dumbbells: [10] }, 'dumbbells', 'lb')).toBe('1 weight · 22 lb');
    expect(said({ dumbbells: [] }, 'dumbbells')).toBe('None');
    expect(said({ stack: { min: 5, max: 120, step: 5 } }, 'stack')).toBe('5–120 kg, steps of 5 kg');
  });

  it('counts the kettlebells once there is more than one of a weight', () => {
    const kettlebells = [16, 24];
    expect(said({ kettlebells, kettlebellCounts: [] }, 'kettlebells')).toBe('2 weights · 16–24 kg');
    const counts = [{ kg: 16, count: 2 }];
    expect(said({ kettlebells, kettlebellCounts: counts }, 'kettlebells')).toBe(
      '2 weights · 16–24 kg · 3 kettlebells',
    );
  });

  it('lists its own plates and names the ladder of its bands', () => {
    const plates = { bar: 15, dumbbell: 2, otherBar: 10, plates: [20, 10, 2.5] };
    expect(said({ plates }, 'plates')).toBe('15 kg bar · 20 · 10 · 2.5');
    const bands = [{ color: '#F9D648' }, { color: '#D94141', count: 2 }, { color: '#2B2B2B' }];
    expect(said({ bands }, 'bands')).toBe('4 bands · Yellow to Black');
    expect(said({ bands: bands.slice(0, 1) }, 'bands')).toBe('1 band · Yellow');
  });

  it('leaves the middle out of a long line', () => {
    expect(weightsPreview([], 'kg')).toBe('');
    expect(weightsPreview([2, 4, 6.25], 'kg')).toBe('2, 4, 6.25 kg');
    const long = Array.from({ length: 20 }, (_, index) => 2 + index * 2);
    expect(weightsPreview(long, 'kg')).toBe('2, 4, 6, 8, 10, 12, 14 … 36, 38, 40 kg');
  });
});
