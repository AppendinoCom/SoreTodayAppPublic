import { describe, expect, it } from 'vitest';
import type { StatsPeriod, TrainingTotals } from '../api/types';
import { comparison, METRIC, metricPoints } from './metrics';

const totals = (change: Partial<TrainingTotals> = {}): TrainingTotals => ({
  workouts: 12,
  training_days: 11,
  seconds: 43_200,
  median_seconds: 3600,
  sets: 180,
  volume: 60_000,
  records: 14,
  planned: 12,
  done: 9,
  skipped: 1,
  ...change,
});
const period = (is_partial: boolean): StatsPeriod => ({
  from: '2026-11-30',
  to: '2026-12-22',
  days: 23,
  weeks: 4,
  before: { from: '2026-11-02', to: '2026-11-24', weeks: 4, is_partial },
});

describe('a figure against the period before', () => {
  it('says the change and what it was', () => {
    const before = totals({ workouts: 10 });
    expect(comparison('workouts', totals(), before, period(false), 'kg')).toEqual({
      text: '+20% · before 10',
      change: expect.closeTo(0.2) as number,
    });
  });

  it('makes no percent of a shorter period', () => {
    const before = totals({ volume: 20_000 });
    expect(comparison('volume', totals(), before, period(true), 'kg')).toEqual({
      text: 'before 20,000 kg',
      change: null,
    });
    expect(comparison('volume', totals(), null, period(false), 'kg')).toBeNull();
  });

  it('tells the plan by its sessions, and nothing without one', () => {
    expect(comparison('adherence', totals(), totals(), period(false), 'kg')?.text).toBe(
      '9 of 12 sessions',
    );
    expect(METRIC.adherence.figure(totals({ planned: 0, done: 0 }), 'kg')).toBeNull();
  });
});

describe('the time of a period', () => {
  it('keeps the minutes only while they matter', () => {
    const time = (seconds: number) => METRIC.seconds.figure(totals({ seconds }), 'kg');
    expect(time(9 * 3600 + 27 * 60)).toBe('9 h 27 min');
    expect(time(65 * 3600 + 27 * 60)).toBe('65 h');
  });
});

describe('the bars of a figure', () => {
  it('split the plan into done, skipped and missed', () => {
    expect(METRIC.adherence.bars(totals(), 'kg')).toEqual([9, 1, 2]);
  });

  it('mark the running week', () => {
    const series = [
      { ...totals(), from: '2026-12-14', to: '2026-12-20' },
      { ...totals(), from: '2026-12-21', to: '2026-12-22' },
    ];
    const points = metricPoints('sets', series, 'kg', '2026-12-22');
    expect(points.map((point) => point.isOpen)).toEqual([false, true]);
    expect(points[0]?.title).toBe('Dec 14 – Dec 20');
  });
});
