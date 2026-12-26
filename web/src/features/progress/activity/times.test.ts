import { describe, expect, it } from 'vitest';
import { shownHours } from './times';

const day = (...trained: number[]) =>
  Array.from({ length: 24 }, (_, hour) => ({ hour, workouts: trained.includes(hour) ? 1 : 0 }));

describe('the hours of the day chart', () => {
  it('leave the night out unless something was trained in it', () => {
    expect(shownHours(day(17)).map((entry) => entry.hour)).toEqual(
      Array.from({ length: 16 }, (_, i) => i + 6),
    );
    expect(shownHours(day(4, 23))[0]?.hour).toBe(4);
    expect(shownHours(day(4, 23)).at(-1)?.hour).toBe(23);
  });
});
