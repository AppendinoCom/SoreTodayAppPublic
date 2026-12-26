import { describe, expect, it } from 'vitest';
import type { CardioModality, CardioOverTime } from '../../../api/types';
import { onlyActivity, pickedActivity } from './oneActivity';

const sum = (seconds: number) => ({
  seconds,
  meters: seconds * 3,
  sessions: 1,
  zone_seconds: [0, seconds, 0, 0, 0],
});
const run = {
  modality: 'run',
  name: 'Run outside',
  ...sum(600),
  before: { seconds: 300, meters: 900, sessions: 1 },
  on_target: 0.8,
} as CardioModality;
const bike = { modality: 'bike', name: 'Bike', ...sum(1200), before: null } as CardioModality;
const data = {
  now: sum(1800),
  before: sum(300),
  on_target: 0.5,
  modalities: [bike, run],
  series: [
    {
      from: '2026-12-07',
      to: '2026-12-13',
      ...sum(1800),
      modalities: [
        { modality: 'bike', ...sum(1200) },
        { modality: 'run', ...sum(600) },
      ],
    },
    {
      from: '2026-12-14',
      to: '2026-12-20',
      ...sum(1200),
      modalities: [{ modality: 'bike', ...sum(1200) }],
    },
  ],
} as CardioOverTime;

describe('one activity of the period', () => {
  it('is the one of the address, if it was done', () => {
    expect(pickedActivity(data, 'run')).toBe(run);
    expect(pickedActivity(data, 'swim')).toBeNull();
    expect(pickedActivity(data, null)).toBeNull();
  });

  it('has its own sums, zones and weeks, and empty weeks without it', () => {
    const own = onlyActivity(data, run);
    expect(own.now).toEqual(sum(600));
    expect(own.before).toMatchObject({ seconds: 300 });
    expect(own.on_target).toBe(0.8);
    expect(own.modalities).toEqual([run]);
    expect(own.series.map(({ seconds, sessions }) => [seconds, sessions])).toEqual([
      [600, 1],
      [0, 0],
    ]);
    expect(own.series[0]?.zone_seconds).toEqual([0, 600, 0, 0, 0]);
  });
});
