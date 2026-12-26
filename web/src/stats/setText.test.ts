import { describe, expect, it } from 'vitest';
import { setRuns, setsLine, setText } from './setText';

const units = { weight: 'kg', distance: 'km' } as const;
const set = (values: object) => ({
  type: 'normal',
  weight: null,
  weight_text: null,
  reps: null,
  seconds: null,
  meters: null,
  rir: null,
  heart_rate: null,
  ...values,
});

describe('a set in a list', () => {
  it('names the load, the reps and what was left', () => {
    expect(setText(set({ weight: 82.5, reps: 8, rir: 2 }), units)).toBe('82.5 kg × 8 · RIR 2');
    expect(setText(set({ weight_text: 'Red band', reps: 12 }), units)).toBe('Red band × 12');
    expect(setText(set({ reps: 12 }), units)).toBe('12 reps');
    expect(setText(set({ weight: 20, reps: 5 }), { ...units, weight: 'lb' })).toBe('44.1 lb × 5');
  });

  it('tells the effort on the scale of the lifter', () => {
    const hard = set({ weight: 60, reps: 6, rir: 1.5 });
    expect(setText(hard, { ...units, effort: 'rir' })).toBe('60 kg × 6 · RIR 1.5');
    expect(setText(hard, { ...units, effort: 'rpe' })).toBe('60 kg × 6 · RPE 8.5');
  });

  it('tells time and distance', () => {
    expect(setText(set({ seconds: 45 }), units)).toBe('0:45');
    expect(setText(set({ weight: 20, seconds: 45 }), units)).toBe('20 kg · 0:45');
    expect(setText(set({ meters: 5000, seconds: 1680 }), units)).toBe('5 km · 28:00');
    expect(setText(set({}), units)).toBe('–');
  });

  it('says sets in a row that read the same once', () => {
    const bench = set({ weight: 42.5, reps: 8, rir: 1 });
    const runs = [bench, bench, set({ weight: 42.5, reps: 7, rir: 0 })];
    expect(setsLine(runs, units)).toBe('2 × 8 · 42.5 kg · RIR 1, 42.5 kg × 7 · RIR 0');
    const again = [bench, set({ weight: 40, reps: 8 }), bench];
    expect(setsLine(again, units)).toBe('42.5 kg × 8 · RIR 1, 40 kg × 8, 42.5 kg × 8 · RIR 1');
  });

  it('keeps apart sets of another kind and repeats those without a load', () => {
    const [work, drop] = [
      set({ weight: 20, reps: 10 }),
      set({ type: 'drop', weight: 20, reps: 10 }),
    ];
    expect(setRuns([work, drop, drop], units)).toEqual([
      { type: 'normal', count: 1, text: '20 kg × 10', isRecord: false },
      { type: 'drop', count: 2, text: '2 × 10 · 20 kg', isRecord: false },
    ]);
    const marked = setRuns([work, drop, drop], units, new Set([drop]));
    expect(marked.map(({ isRecord }) => isRecord)).toEqual([false, true]);
    expect(setsLine([set({ reps: 12 }), set({ reps: 12 })], units)).toBe('2 × 12 reps');
    expect(setsLine([set({ seconds: 45 }), set({ seconds: 45 })], units)).toBe('2 × 0:45');
  });
});
