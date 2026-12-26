import { describe, expect, it } from 'vitest';
import {
  bucketNames,
  isComparable,
  parsePeriod,
  periodQuery,
  periodText,
  spanText,
  withPeriod,
} from './period';

const period = {
  from: '2026-11-30',
  to: '2026-12-22',
  days: 23,
  weeks: 4,
  before: { from: '2026-11-02', to: '2026-11-24', weeks: 4, is_partial: false },
};

describe('the period of a page', () => {
  it('comes from the address and falls back to twelve weeks', () => {
    expect(parsePeriod('1y')).toBe('1y');
    expect(parsePeriod('nonsense')).toBe('12w');
    expect(parsePeriod(null)).toBe('12w');
  });

  it('asks for weeks, or for the whole log', () => {
    expect(periodQuery('6m')).toEqual({ weeks: 26 });
    expect(periodQuery('all')).toEqual({});
  });

  it('goes along with links, unless it is the usual one', () => {
    expect(withPeriod('/progress/muscles', '4w')).toBe('/progress/muscles?period=4w');
    expect(withPeriod('/progress?view=exercises', 'all')).toBe(
      '/progress?view=exercises&period=all',
    );
    expect(withPeriod('/progress', '12w')).toBe('/progress');
  });

  it('says its dates and what it is compared with', () => {
    expect(periodText(period)).toBe('Nov 30 – Dec 22 · before: Nov 2 – Nov 24');
    expect(periodText({ ...period, before: null })).toBe('Nov 30 – Dec 22');
    expect(spanText({ from: '2025-12-29', to: '2026-01-04' })).toBe('Dec 29, 2025 – Jan 4, 2026');
  });

  it('is not measured against a shorter one', () => {
    expect(isComparable(period)).toBe(true);
    expect(isComparable({ ...period, before: { ...period.before, is_partial: true } })).toBe(false);
    expect(isComparable({ ...period, before: null })).toBe(false);
  });
});

describe('names of weeks and months', () => {
  it('tell weeks by their first day and months by their name', () => {
    expect(
      bucketNames([
        { from: '2026-12-14', to: '2026-12-20' },
        { from: '2026-12-21', to: '2026-12-22' },
      ])[0],
    ).toEqual({ label: 'Dec 14', title: 'Dec 14 – Dec 20' });
    const months = bucketNames([
      { from: '2025-12-01', to: '2025-12-31' },
      { from: '2026-01-01', to: '2026-01-31' },
    ]);
    expect(months.map((month) => month.label)).toEqual(['Dec', 'Jan 2026']);
  });
});
