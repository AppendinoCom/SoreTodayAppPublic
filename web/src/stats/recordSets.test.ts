import { describe, expect, it } from 'vitest';
import { recordSetsOf } from './recordSets';

const set = (weight: number | null, reps: number | null, type = 'working') => ({
  ...{ type, weight, reps },
});

describe('the sets that are records', () => {
  const warmup = set(110, 1, 'warmup');
  const heavy = set(100, 3);
  const heavier = set(100, 5);
  const many = set(95, 10);

  it('are the heaviest set and the one of the best estimated 1RM', () => {
    const sets = [warmup, heavy, heavier, many];
    expect([...recordSetsOf(sets, ['weight'])]).toEqual([heavier]);
    expect([...recordSetsOf(sets, ['oneRepMax'])]).toEqual([many]);
    expect([...recordSetsOf(sets, ['weight', 'oneRepMax'])]).toEqual([heavier, many]);
  });

  it('are one set, the first, where more are the same', () => {
    const sets = [set(80, 5), set(80, 5)];
    const [found, ...others] = recordSetsOf(sets, ['weight', 'oneRepMax']);
    expect(found).toBe(sets[0]);
    expect(others).toEqual([]);
  });

  it('are none of the records of the whole exercise, nor of sets without a weight', () => {
    expect(recordSetsOf([heavy], ['volume', 'reps']).size).toBe(0);
    expect(recordSetsOf([set(null, 12)], ['weight', 'oneRepMax']).size).toBe(0);
  });
});
