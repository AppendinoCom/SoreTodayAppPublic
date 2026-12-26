import { describe, expect, it } from 'vitest';
import { correctMetrics } from './metrics.js';
import { cardioTotals } from './totals.js';

const set = (seconds: number | null, meters: number | null, heartRate: number | null = null) => ({
  ...{ seconds, meters, heartRate },
});

describe('the cardio of a workout', () => {
  it('sums the distance and weighs the heart rate by time', () => {
    const run = [set(300, 800, 120), set(1500, 5000, 150), set(60, null)];
    expect(cardioTotals([run, [set(null, null)]])).toEqual({ meters: 5800, heartRate: 145 });
  });

  it('is nothing for lifting, and has no average without a time', () => {
    expect(cardioTotals([[set(30, null)]])).toEqual({ meters: 0, heartRate: null });
    expect(cardioTotals([[set(null, 400, 150)]])).toEqual({ meters: 400, heartRate: null });
  });
});

describe('correcting the details of a set', () => {
  it('changes what is given, takes off a null and keeps what a watch measured', () => {
    const zones = [0, 60, 0, 0, 0];
    expect(correctMetrics({ hr: 150, level: 8, zones }, { hr: 148, level: null })).toEqual({
      ...{ hr: 148, zones },
    });
    expect(correctMetrics({ level: 8 }, { level: null })).toBeNull();
  });
});
