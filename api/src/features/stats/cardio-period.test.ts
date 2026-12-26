import { describe, expect, it } from 'vitest';
import { UTC_CALENDAR } from '../../engine/calendar/lifter-calendar.js';
import type { CardioActivity } from '../../engine/cardio/log.js';
import { cardioPeriod } from '../../engine/stats/cardio-period.js';
import type { StatsPeriod } from '../../engine/stats/period.js';

const activity = (modality: 'run' | 'bike', day: string, change: Partial<CardioActivity> = {}) =>
  ({
    workoutId: `${modality}-${day}`,
    exerciseId: modality,
    at: `${day}T07:00:00.000Z`,
    modality,
    seconds: 1800,
    meters: 5000,
    isHard: false,
    efforts: [],
    heartRate: 140,
    zoneSeconds: null,
    targetZone: null,
    ...change,
  }) as CardioActivity;

const period: StatsPeriod = {
  from: '2026-12-07',
  to: '2026-12-20',
  days: 14,
  weeks: 2,
  isPartial: false,
  before: null,
} as StatsPeriod;
const weeks = [
  { from: '2026-12-07', to: '2026-12-13' },
  { from: '2026-12-14', to: '2026-12-20' },
];

describe('cardio of a period', () => {
  it('gives each activity its own time in zones and in the planned one', () => {
    const log = [
      activity('run', '2026-12-08', { zoneSeconds: [0, 1200, 600, 0, 0], targetZone: 2 }),
      activity('bike', '2026-12-09', { zoneSeconds: [900, 900, 0, 0, 0] }),
      activity('run', '2026-12-15'),
    ];
    const { now, series, modalities } = cardioPeriod(log, period, weeks, UTC_CALENDAR);
    expect(now.zoneSeconds).toEqual([900, 2100, 600, 0, 0]);
    expect(modalities.map((m) => [m.modality, m.zoneSeconds, m.onTarget])).toEqual([
      ['run', [0, 1200, 600, 0, 0], 1200 / 1800],
      ['bike', [900, 900, 0, 0, 0], null],
    ]);
    expect(series[0]?.modalities.map((m) => m.zoneSeconds)).toEqual([
      [0, 1200, 600, 0, 0],
      [900, 900, 0, 0, 0],
    ]);
    expect(series[1]?.modalities.map((m) => m.zoneSeconds)).toEqual([[0, 0, 0, 0, 0]]);
  });
});
