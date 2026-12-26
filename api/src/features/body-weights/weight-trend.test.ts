import { describe, expect, it } from 'vitest';
import { compositionPoints, measureSeries } from '../../engine/stats/body-measures.js';
import { weightPoints, weightTrend } from '../../engine/stats/body-weight.js';
import { periodOf } from '../../engine/stats/period.js';

const calendar = { utcOffsetMinutes: 0, firstWeekday: 1 };
const weighIns = [
  { day: '2026-02-01', kilograms: 84 },
  { day: '2026-03-01', kilograms: 82 },
  { day: '2026-03-16', kilograms: 81 },
  { day: '2026-03-20', kilograms: 80 },
  { day: '2026-03-25', kilograms: 79 },
  { day: '2026-03-29', kilograms: 80 },
];
const today = '2026-03-29';

const trendOf = (goal: number | null, own = weighIns, weeks: number | null = 4) =>
  weightTrend({
    weighIns: own,
    goal,
    today,
    period: periodOf(weeks, today, own[0]?.day ?? null, calendar),
    calendar,
  });

describe('the body weight over a period', () => {
  it('averages the seven days up to each weigh-in', () => {
    expect(weightPoints(weighIns).map((point) => point.average)).toEqual([
      84, 82, 81, 80.5, 79.5, 79.5,
    ]);
  });

  it('compares averages a week and a month apart and tells the way to the goal', () => {
    const trend = trendOf(78);
    expect(trend.weekChange).toEqual({ change: -1, since: '2026-03-20', direction: 'toward' });
    expect(trend.monthChange).toEqual({ change: -2.5, since: '2026-03-01', direction: 'toward' });
    // Nothing four to six weeks before the latest one: no change to tell.
    expect(trendOf(78, weighIns.slice(2)).monthChange).toBeNull();
    expect(trend.goal).toMatchObject({ goal: 78, left: -2 });
    expect(trend.goal?.weeks).toBeGreaterThan(0);
    expect(trendOf(null)).toMatchObject({ goal: null, weekChange: { direction: 'neutral' } });
  });

  it('gives the range of the period and the averages of its weeks', () => {
    const { range, points, weeks, rangeEver } = trendOf(null);
    expect(points).toHaveLength(4);
    expect(range).toEqual({
      weighIns: 4,
      average: 80,
      lowest: { day: '2026-03-25', kilograms: 79 },
      highest: { day: '2026-03-16', kilograms: 81 },
      change: -1,
    });
    expect(rangeEver).toMatchObject({ highest: { kilograms: 84 } });
    expect(weeks.map(({ from, average, change }) => [from, average, change])).toEqual([
      ['2026-03-16', 80.5, null],
      ['2026-03-23', 79.5, -1],
    ]);
  });

  it('copes with one weigh-in and with none', () => {
    expect(trendOf(78, weighIns.slice(-1))).toMatchObject({
      weekChange: null,
      rate: null,
      range: { weighIns: 1, change: null },
      goal: { left: -2, weeks: null },
    });
    expect(trendOf(78, [])).toMatchObject({
      latest: null,
      goal: null,
      range: null,
      rangeEver: null,
    });
  });
});

describe('a body measurement over a period', () => {
  const waist = (day: string, value: number) => ({ id: day, day, kind: 'waist', value });
  const entries = [
    waist('2026-01-10', 92),
    waist('2026-02-20', 90),
    waist('2026-03-10', 91),
    waist('2026-03-28', 88),
  ];

  it('changes since the start, since the one before and over the period', () => {
    expect(measureSeries(entries, { from: '2026-03-02', to: today })).toMatchObject({
      latest: { value: 88 },
      sincePrevious: { change: -3, since: '2026-03-10' },
      sinceStart: { change: -4, since: '2026-01-10' },
      overPeriod: { change: -2, since: '2026-02-20' },
      lowest: { value: 88 },
      highest: { value: 92 },
    });
  });

  it('says nothing of a change it cannot know', () => {
    const [first = waist('2026-01-10', 92)] = entries;
    const one = measureSeries([first], { from: '2026-01-01', to: today });
    expect(one).toMatchObject({ sincePrevious: null, sinceStart: null, overPeriod: null });
    expect(measureSeries(entries, { from: '2026-03-29', to: today })?.overPeriod).toBeNull();
    expect(measureSeries([], { from: '2026-03-29', to: today })).toBeNull();
  });

  it('splits the weight into fat and the rest only on days that have both', () => {
    const fat = [
      { day: '2026-03-20', value: 20 },
      { day: '2026-03-21', value: 19 },
    ];
    expect(compositionPoints(weighIns, fat)).toEqual([
      { day: '2026-03-20', kilograms: 80, bodyFat: 20, fatMass: 16, leanMass: 64 },
    ]);
  });
});
