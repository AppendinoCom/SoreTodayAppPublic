import { describe, expect, it } from 'vitest';
import { bandTone, fromDayLine, hasData, isCheckInPending, latestSent } from './snapshot';
import { olderDay, sharedDay } from './sharedDay';
import { stripEnd } from './useShownDay';

const answered = (at: string) => ({
  ...sharedDay,
  check_in: { ...sharedDay.check_in!, answeredAt: at },
});

describe('the day the numbers are from', () => {
  const empty = { day: '2026-12-15', values: {}, scores: null, check_in: null, updated_at: '' };

  it('is the newest the phone sent; an answer alone is no number', () => {
    const only = { ...empty, day: '2026-12-16', check_in: sharedDay.check_in };
    expect(latestSent([only, empty, sharedDay])?.day).toBe('2026-12-14');
    expect(hasData(only)).toBe(true);
    expect(latestSent([empty])).toBeUndefined();
  });

  it('is named once it is not today', () => {
    expect(fromDayLine('2026-12-14', '2026-12-14')).toBeNull();
    expect(fromDayLine('2026-12-14', '2026-12-23')).toBe(
      'Your phone has not sent today yet. These numbers are from Monday, December 14.',
    );
  });

  it('lies in a strip counted back from today', () => {
    expect(stripEnd('2026-12-23', '2026-12-23')).toBe('2026-12-23');
    expect(stripEnd('2026-12-10', '2026-12-23')).toBe('2026-12-23');
    expect(stripEnd('2026-12-09', '2026-12-23')).toBe('2026-12-09');
  });
});

describe('a check-in the phone has not counted', () => {
  it('is one answered or changed after the numbers were worked out', () => {
    expect(isCheckInPending(sharedDay)).toBe(false);
    expect(isCheckInPending(answered('2026-12-14T09:00:00.000Z'))).toBe(true);
    expect(isCheckInPending({ ...sharedDay, scores: null })).toBe(true);
    expect(isCheckInPending({ ...sharedDay, check_in: null })).toBe(false);
  });

  it('is not claimed of an older app, which does not say what it counted', () => {
    expect(isCheckInPending(olderDay)).toBe(false);
  });
});

it('Readiness has the colour of its band, not one of its own thresholds', () => {
  expect([bandTone('high'), bandTone('moderate'), bandTone('low'), bandTone(null)]).toEqual([
    'ac',
    'am',
    'rd',
    'mu',
  ]);
});
