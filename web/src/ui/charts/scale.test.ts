import { describe, expect, it } from 'vitest';
import {
  axisNumber,
  fittingTicks,
  nearestIndex,
  niceTicks,
  stepPoint,
  timePositions,
} from './scale';

describe('ticks of an axis', () => {
  it('are round and hold the values', () => {
    expect(niceTicks([3, 17], { fromZero: true }).values).toEqual([0, 5, 10, 15, 20]);
    expect(niceTicks([81.2, 82.9]).values).toEqual([81, 81.5, 82, 82.5, 83]);
  });

  it('show a small change as small', () => {
    const { low, high } = niceTicks([66.9, 67.1], { minSpan: 1 });
    expect(low).toBeLessThanOrEqual(66.5);
    expect(high).toBeGreaterThanOrEqual(67.5);
    expect(niceTicks([81.2, 82.9], { minSpan: 1 }).values).toEqual([81, 81.5, 82, 82.5, 83]);
  });

  it('keep a count whole', () => {
    expect(niceTicks([1, 2], { fromZero: true, whole: true }).values).toEqual([0, 1, 2]);
  });

  it('leave room around one value and none at all', () => {
    const one = niceTicks([80]);
    expect(one.low).toBeLessThan(80);
    expect(one.high).toBeGreaterThan(80);
    expect(niceTicks([], { fromZero: true }).values.length).toBeGreaterThan(1);
    expect(niceTicks([0, 0], { fromZero: true, whole: true }).high).toBeGreaterThan(0);
  });

  it('shorten only large numbers', () => {
    expect(axisNumber(2500)).toBe('2,500');
    expect(axisNumber(27085)).toBe('27.1k');
  });
});

describe('labels under a chart', () => {
  const weeks = Array.from({ length: 12 }, (_, i) => ({ at: (i + 0.5) / 12, label: `Dec ${i}` }));

  it('all show where they fit and thin out where they do not, keeping the last', () => {
    expect(fittingTicks(weeks, 1000)).toHaveLength(12);
    const few = fittingTicks(weeks, 260);
    expect(few.length).toBeLessThan(6);
    expect(few.at(-1)?.label).toBe('Dec 11');
  });
});

describe('moving over the points', () => {
  it('finds the nearest one', () => {
    expect(nearestIndex([0, 0.4, 1], 0.6)).toBe(1);
    expect(timePositions([10, 20, 60])).toEqual([0, 0.2, 1]);
    expect(timePositions([10])).toEqual([0.5]);
  });

  it('goes with the arrows and stops at the ends', () => {
    expect(stepPoint('ArrowLeft', null, 5)).toBe(4);
    expect(stepPoint('ArrowLeft', 0, 5)).toBe(0);
    expect(stepPoint('ArrowRight', 4, 5)).toBe(4);
    expect(stepPoint('Home', 3, 5)).toBe(0);
    expect(stepPoint('Tab', 3, 5)).toBeUndefined();
  });
});
