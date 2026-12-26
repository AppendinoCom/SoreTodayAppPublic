import { describe, expect, it } from 'vitest';
import { bestSetText, trendText } from './lifts';

const set = (weight: number, reps: number, rir: number | null) => ({
  ...{ weight, reps, rir, estimate: 0 },
  at: '2026-12-10T10:00:00Z',
});
const units = { weight: 'kg', distance: 'km' } as const;

describe('the best sets of a trend', () => {
  it('tells the effort on the scale of the lifter and breaks a line only between the sets', () => {
    const [earlier, recent] = [set(80, 8, null), set(85, 8, 1)];
    const text = trendText({ earlier, recent }, units);
    expect(text.split(' ')).toEqual(['80 kg × 8', '→', '85 kg × 8 · RIR 1'].map(unbroken));
    expect(bestSetText(recent, { ...units, effort: 'rpe' })).toBe(unbroken('85 kg × 8 · RPE 9'));
  });
});

const unbroken = (text: string) => text.replaceAll(' ', '\u00a0');
