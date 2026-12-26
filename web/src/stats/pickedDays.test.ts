import { describe, expect, it } from 'vitest';
import { parsePickedDays, pickedDaysQuery, pickedDaysText, withPickedDays } from './pickedDays';

describe('the days the muscles are looked at over', () => {
  it('are read from the address and written back', () => {
    for (const text of ['this', 'last', '2026-12-01..2026-12-14'])
      expect(pickedDaysText(parsePickedDays(text)!)).toBe(text);
    expect(parsePickedDays('2026-12-14..2026-12-01')).toBeNull();
    expect(parsePickedDays('week')).toBeNull();
    expect(parsePickedDays(null)).toBeNull();
  });

  it('go along between the pages of the muscles only', () => {
    expect(withPickedDays('/progress/muscles/Chest?in=2026-12-14', 'last')).toBe(
      '/progress/muscles/Chest?in=2026-12-14&days=last',
    );
    expect(withPickedDays('/progress/exercises/a', 'last')).toBe('/progress/exercises/a');
    expect(withPickedDays('/progress/muscles', null)).toBe('/progress/muscles');
  });

  it('are asked for day by day while they are few', () => {
    expect(pickedDaysQuery('last')).toEqual({ weeks: 1, past: true, by: 'day' });
    const span = { from: '2026-12-01', to: '2026-12-14' };
    expect(pickedDaysQuery(span)).toEqual({ ...span, by: 'day' });
    expect(pickedDaysQuery({ ...span, to: '2026-12-15' })).toMatchObject({ by: 'week' });
    expect(pickedDaysQuery({ ...span, from: '2025-01-01' })).toMatchObject({ by: 'month' });
  });
});
