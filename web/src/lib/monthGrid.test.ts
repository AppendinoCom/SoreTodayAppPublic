import { describe, expect, it } from 'vitest';
import { monthOf, monthWeeks, shiftMonth } from './monthGrid';

describe('month calendar', () => {
  it('runs Monday to Sunday from the week of the 1st to the week of the last day', () => {
    const weeks = monthWeeks('2026-12-01');
    expect(weeks[0]?.[0]).toBe('2026-11-30');
    expect(weeks.at(-1)?.at(-1)).toBe('2027-01-03');
    expect(weeks).toHaveLength(5);
    expect(weeks.every((week) => week.length === 7)).toBe(true);
  });

  it('starts on the 1st when the month starts on a Monday', () => {
    expect(monthWeeks('2027-02-01')[0]?.[0]).toBe('2027-02-01');
    expect(monthWeeks('2027-02-01')).toHaveLength(4);
  });

  it('moves between months across the year', () => {
    expect(shiftMonth('2026-12-01', 1)).toBe('2027-01-01');
    expect(shiftMonth('2027-01-01', -1)).toBe('2026-12-01');
    expect(monthOf('2026-12-21')).toBe('2026-12-01');
  });
});
