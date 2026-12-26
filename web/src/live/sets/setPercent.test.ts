import { describe, expect, it } from 'vitest';
import type { LiveExercise, LiveSet } from '../../api/types';
import { exercise, line, tipOf, values } from '../testWorkout';
import { carriedWeight, changedWeight, suggestedValues } from './setEntry';
import { hasPlannedLoad, maxOfOther, setPercentText } from './setPercent';
import { tipReason } from './tipText';

const KG = { weight: 'kg', distance: 'km', effort: 'rir', weightStep: 'usual' } as const;
const asked = (percent: string, more: object = {}) => ({
  planned: { reps: '5', percent } as LiveSet['planned'],
  ...more,
});
const load = (more: object = {}): NonNullable<LiveExercise['percent_load']> => ({
  ...{ exercise_id: 'bench', max_of: 'bench', max_of_name: 'Bench', one_rep_max_kg: 120 },
  loads: [
    { percent: '75', from_kg: 90, to_kg: 90 },
    { percent: '75-80', from_kg: 90, to_kg: 95 },
  ],
  ...more,
});
const bench = (percent_load: LiveExercise['percent_load'], lines: LiveSet[] = []) =>
  exercise('bench', lines, { percent_load });

describe('a set planned as a percentage', () => {
  const says = (percent: string, by = load(), unit: 'kg' | 'lb' = 'kg') =>
    setPercentText(bench(by), asked(percent), unit);

  it('says what it comes to, in the unit of the lifter', () => {
    expect(says('75')).toBe('75% · 90 kg');
    expect(says('75-80')).toBe('75–80% · 90–95 kg');
    expect(says('75', load(), 'lb')).toBe('75% · 198.4 lb');
  });

  it('says the percentage alone while no weight is known', () => {
    expect(says('75', load({ one_rep_max_kg: null, loads: [] }))).toBe('75% 1RM');
    expect(says('90')).toBe('90% 1RM');
    expect(setPercentText(bench(null), asked('75'), 'kg')).toBe('75% 1RM');
    expect(setPercentText(bench(load()), { planned: { reps: '5' } }, 'kg')).toBeNull();
  });

  it('names the exercise the maximum is of where that is another one', () => {
    const squat = load({ max_of: 'squat', max_of_name: 'Back Squat' });
    expect(says('75', squat)).toBe('75% of Back Squat · 90 kg');
    expect(says('75', { ...squat, loads: [] })).toBe('75% of Back Squat');
    expect([maxOfOther(bench(squat)), maxOfOther(bench(load()))]).toEqual(['Back Squat', null]);
  });

  it('says where a suggested weight comes from', () => {
    const tip = tipOf({ reason: 'percent', weight: 90, percent: '75-80', one_rep_max: 120 });
    expect(tipReason(tip, null, 'kg')).toBe('75–80% of your 120 kg max');
    expect(tipReason(tip, null, 'kg', 'Back Squat')).toBe('75–80% of your 120 kg Back Squat max');
    const estimate = { ...tip, one_rep_max: 163.33 };
    expect(tipReason(estimate, null, 'kg')).toBe('75–80% of your 163.3 kg max');
  });
});

describe('a drop set planned as a percentage', () => {
  const set = line('working', 0, { logged: { ...values({ weight: 90, reps: 5 }) } as never });
  const drop = line('drop', 0, asked('75', { suggested: values({ weight: 90, reps: 5 }) }));

  it('carries nothing over from the set before it', () => {
    const known = bench(load(), [set, drop]);
    expect(hasPlannedLoad(known, drop)).toBe(true);
    expect(carriedWeight(known, drop)).toBeNull();
    expect(suggestedValues(known, drop, KG)).toMatchObject({ weight: 90 });
    expect(carriedWeight(bench(null, [set, drop]), drop)).toBe(90);
  });

  it('reads a planned change in kilograms and in pounds', () => {
    expect(['-25%', '-5', '-5 kg', '- 5kg', 'lighter'].map((by) => changedWeight(100, by))).toEqual(
      [...[75, 95, 95, 95, 100]],
    );
    expect(changedWeight(100, '-10 lbs')).toBeCloseTo(95.46, 2);
  });
});
