import { describe, expect, it } from 'vitest';
import type { WellnessDay } from '../api/types';
import { dayRange, sleepMinutesOf } from './wellnessMath';

const local = (h: number, m: number, dayOfMonth: number) =>
  new Date(2026, 11, dayOfMonth, h, m).toISOString();

const day: WellnessDay = {
  day: '2026-12-18',
  values: {
    sleep: {
      start: local(22, 50, 17),
      end: local(6, 40, 18),
      asleepMinutes: 432,
      asleepFrom: local(23, 10, 17),
      asleepTo: local(6, 22, 18),
    },
    hrv: 52,
  },
  scores: { algorithm: 1, readiness: 80, readinessBand: 'high', sleep: 75 },
  check_in: { soreness: 2, rested: 4, stress: 2, answeredAt: '2026-12-18T07:00:00.000Z' },
  updated_at: '2026-12-18T07:00:00.000Z',
};

describe('wellness math', () => {
  it('reads the minutes asleep of a measured night only', () => {
    expect(sleepMinutesOf(day)).toBe(432);
    expect(sleepMinutesOf({ ...day, values: {} })).toBeNull();
    // The app's rule: no night without its minutes asleep, never the asleep-to-awake span.
    const noMinutes = {
      start: local(22, 50, 17),
      end: local(6, 40, 18),
      asleepFrom: local(23, 10, 17),
      asleepTo: local(6, 22, 18),
    };
    expect(sleepMinutesOf({ ...day, values: { sleep: noMinutes } })).toBeNull();
    const noStart = {
      asleepMinutes: 432,
      asleepFrom: local(23, 10, 17),
      asleepTo: local(6, 22, 18),
    };
    expect(sleepMinutesOf({ ...day, values: { sleep: noStart } })).toBeNull();
  });

  it('fills missing days in a range', () => {
    const range = dayRange([day], 3, '2026-12-18');
    expect(range.map((entry) => entry.day)).toEqual(['2026-12-16', '2026-12-17', '2026-12-18']);
    expect(range[0]?.values).toEqual({});
    expect(range[2]?.day).toBe('2026-12-18');
  });
});
