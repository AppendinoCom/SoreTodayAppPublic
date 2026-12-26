import { describe, expect, it } from 'vitest';
import { sharedDay } from './sharedDay';
import {
  barPoints,
  clockMinute,
  linePoints,
  missingLine,
  nightsOf,
  normalText,
} from './trendPoints';
import { trendOf } from './trends';

const on = '2026-12-14';

describe('the marks of a trend', () => {
  it('open their day, or the last day of their week', () => {
    const values = [
      { day: '2026-12-12', value: 60 },
      { day: on, value: 70 },
    ];
    const [first, last] = linePoints(trendOf(values, on, 30), 30);
    expect(first).toMatchObject({ label: 'Dec 12', values: [60] });
    expect(last?.opens).toEqual({ to: `/wellness?day=${on}`, text: 'Opens the day' });
    const [week] = linePoints(trendOf(values, on, 182), 182);
    expect(week).toMatchObject({
      title: 'Dec 8 – Dec 14',
      values: [65],
      note: 'average of 2 days',
      opens: { text: 'Opens Dec 14' },
    });
  });

  it('keep an empty column for a day without training', () => {
    const trend = trendOf([{ day: '2026-12-13', value: 40 }], on, 7);
    const bars = barPoints(trend, on, 7, () => 'No training this day');
    expect(bars.map(({ values }) => values[0])).toEqual([0, 0, 0, 0, 0, 40, 0]);
    expect(bars[6]).toMatchObject({ note: 'No training this day', opens: undefined });
  });

  it('say why there is no line', () => {
    const none = 'No values in this range';
    expect(missingLine(trendOf([], on, 7), none)).toBe(none);
    expect(missingLine(trendOf([{ day: on, value: 1 }], on, 7), none)).toBe(
      'The line starts with a second day',
    );
  });
});

it('a night runs from the evening to the morning, whatever midnight says', () => {
  const [night] = nightsOf([sharedDay], '2026-12-01');
  expect(night).toMatchObject({ day: on, bed: 674, wake: 1091 });
  expect(clockMinute(674)).toBe(1394);
  expect(nightsOf([sharedDay], '2026-12-15')).toEqual([]);
});

it('a night the phone has not scored is drawn as the health store recorded it', () => {
  // Local times, as the phone reads them.
  const at = (day: number, hour: number, minute: number) =>
    new Date(2026, 11, day, hour, minute).toISOString();
  const sleep = {
    ...sharedDay.values.sleep!,
    ...{ start: at(13, 22, 50), asleepFrom: at(13, 23, 14) },
    ...{ asleepTo: at(14, 6, 11), end: at(14, 6, 20) },
  };
  const night = { ...sharedDay, values: { sleep }, scores: null };
  expect(nightsOf([night], '2026-12-01')).toEqual([
    { day: on, bed: 674, wake: 1091, asleep: 402, needed: null, isLogged: false },
  ]);
  const older = { ...sleep, asleepFrom: undefined, asleepTo: undefined };
  expect(nightsOf([{ ...night, values: { sleep: older } }], on)).toMatchObject([
    { bed: 650, wake: 1100 },
  ]);
  expect(nightsOf([{ ...night, values: {} }], on)).toEqual([]);
});

it('a normal range is written whole', () => {
  expect(normalText({ low: 57.9, high: 74.2 })).toBe('normal 58–74');
  expect(normalText(null)).toBeNull();
});
