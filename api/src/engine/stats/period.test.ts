import { describe, expect, it } from 'vitest';
import { bucketsOf, inBuckets, pastWeeks, periodOf, periodOfDays, wholeWeeksOf } from './period.js';

const calendar = { utcOffsetMinutes: 0, firstWeekday: 1 };

describe('the period of the statistics', () => {
  it('is whole weeks up to today and is compared with as many days', () => {
    // Wednesday 22 April 2026.
    expect(periodOf(4, '2026-04-22', '2025-01-01', calendar)).toEqual({
      from: '2026-03-30',
      to: '2026-04-22',
      days: 24,
      weeks: 4,
      before: { from: '2026-03-02', to: '2026-03-25', weeks: 4, isPartial: false },
    });
  });

  it('has nothing to compare with when the log covers less than half of the span before', () => {
    const before = (first: string) => periodOf(4, '2026-04-22', first, calendar).before;
    expect(before('2026-03-05')).toMatchObject({ from: '2026-03-02', isPartial: false });
    expect(before('2026-03-13')).toMatchObject({ from: '2026-03-09', weeks: 3, isPartial: true });
    expect(before('2026-03-15')).toBeNull();
    expect(periodOf(4, '2026-04-22', null, calendar).before).toBeNull();
  });

  it('begins no sooner than the log', () => {
    const since = { from: '2026-04-06', days: 17, weeks: 3, before: null };
    expect(periodOf(null, '2026-04-22', '2026-04-10', calendar)).toMatchObject(since);
    expect(periodOf(12, '2026-04-22', '2026-04-10', calendar)).toMatchObject(since);
    expect(periodOf(12, '2026-04-22', null, calendar)).toMatchObject({
      from: '2026-04-20',
      weeks: 1,
    });
  });
});

describe('days picked by hand', () => {
  const today = '2026-04-22';

  it('are compared with as many days before them, by the weeks they come to', () => {
    const lastWeek = pastWeeks(1, today, calendar);
    expect(lastWeek).toEqual({ from: '2026-04-13', to: '2026-04-19' });
    expect(periodOfDays(lastWeek, today, '2026-01-01')).toEqual({
      ...{ ...lastWeek, days: 7, weeks: 1 },
      before: { from: '2026-04-06', to: '2026-04-12', weeks: 1, isPartial: false },
    });
    expect(periodOfDays({ from: '2026-04-01', to: '2026-04-14' }, today, null)).toMatchObject({
      ...{ days: 14, weeks: 2, before: null },
    });
    expect(periodOfDays({ from: '2026-04-21', to: '2026-05-01' }, today, '2026-04-20')).toEqual({
      ...{ from: '2026-04-21', to: today, days: 2, weeks: 1 },
      before: { from: '2026-04-19', to: '2026-04-20', weeks: 1, isPartial: true },
    });
  });

  it('hold the weeks that are whole in them', () => {
    const whole = (from: string, to: string) => wholeWeeksOf({ from, to }, calendar, today);
    expect(whole('2026-04-13', '2026-04-19')).toEqual({
      ...{ from: '2026-04-13', to: '2026-04-19', weeks: 1 },
    });
    expect(whole('2026-04-01', '2026-04-22')).toMatchObject({
      ...{ from: '2026-04-06', to: '2026-04-19', weeks: 2 },
    });
    expect(whole('2026-04-14', '2026-04-19')).toBeNull();
  });
});

describe('the buckets of a period', () => {
  const span = { from: '2026-01-28', to: '2026-03-02' };

  it('are weeks or months cut to the span', () => {
    expect(bucketsOf(span, 'month', calendar)).toEqual([
      { from: '2026-01-28', to: '2026-01-31' },
      { from: '2026-02-01', to: '2026-02-28' },
      { from: '2026-03-01', to: '2026-03-02' },
    ]);
    const weeks = bucketsOf(span, 'week', calendar);
    expect(weeks).toHaveLength(6);
    expect(weeks[0]).toEqual({ from: '2026-01-28', to: '2026-02-01' });
    expect(weeks.at(-1)).toEqual({ from: '2026-03-02', to: '2026-03-02' });
    const days = bucketsOf({ from: '2026-01-31', to: '2026-02-01' }, 'day', calendar);
    expect(days.map(({ from, to }) => [from, to])).toEqual([
      ['2026-01-31', '2026-01-31'],
      ['2026-02-01', '2026-02-01'],
    ]);
  });

  it('take the items of their days and leave out the rest', () => {
    const days = ['2026-01-27', '2026-01-31', '2026-02-01', '2026-02-28', '2026-03-03'];
    expect(inBuckets(days, (day) => day, bucketsOf(span, 'month', calendar))).toEqual([
      ['2026-01-31'],
      ['2026-02-01', '2026-02-28'],
      [],
    ]);
    expect(inBuckets(days, (day) => day, [])).toEqual([]);
  });
});
