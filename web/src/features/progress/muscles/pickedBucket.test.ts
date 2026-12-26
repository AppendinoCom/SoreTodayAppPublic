import { describe, expect, it } from 'vitest';
import { isIn, pickedBucket } from './pickedBucket';

const weeks = [
  { from: '2026-11-30', to: '2026-12-06' },
  { from: '2026-12-07', to: '2026-12-13' },
];

describe('pickedBucket', () => {
  it('is the week that begins on the asked day, with its name', () => {
    expect(pickedBucket(weeks, '2026-12-07')).toEqual({
      from: '2026-12-07',
      to: '2026-12-13',
      index: 1,
      title: 'Dec 7 – Dec 13',
    });
  });

  it('is none without a day, and for one of another split', () => {
    expect(pickedBucket(weeks, null)).toBeNull();
    expect(pickedBucket(weeks, '2026-12-01')).toBeNull();
  });

  it('holds its first and its last day', () => {
    const [week] = weeks;
    expect(week && isIn(week, '2026-11-30')).toBe(true);
    expect(week && isIn(week, '2026-12-06')).toBe(true);
    expect(week && isIn(week, '2026-12-07')).toBe(false);
  });
});
