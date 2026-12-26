import { describe, expect, it } from 'vitest';
import { insights, type EstimatePoint, type InsightInput } from '../../engine/stats/insights.js';
import type { MuscleOverTime, MuscleSpan } from '../../engine/stats/muscle-period.js';
import { periodOf } from '../../engine/stats/period.js';
import type { RecordEvent } from '../../engine/stats/records.js';
import type { ExerciseTrend } from '../../engine/stats/strength-trend.js';
import type { WorkoutFacts } from '../../engine/stats/training-series.js';
import { calendar } from '../../testing/training-log.js';

const period = periodOf(4, '2026-03-29', '2026-01-01', calendar);

const input = (over: Partial<InsightInput>): InsightInput => ({
  period,
  trends: [],
  estimates: new Map(),
  events: [],
  muscles: [],
  workouts: [],
  calendar,
  dayOf: (moment) => moment.slice(0, 10),
  ...over,
});
const kinds = (over: Partial<InsightInput>) => insights(input(over)).map((insight) => insight.kind);

const trend = (exerciseId: string, change: number): ExerciseTrend => {
  const best = { weight: 100, reps: 5, rir: null, estimate: 116, at: '2026-03-20T12:00:00Z' };
  return {
    exerciseId,
    measure: 'oneRepMax',
    earlier: best,
    recent: best,
    sessions: 6,
    countsRir: false,
    change,
    direction: change > 0 ? 'up' : 'down',
  };
};

const points = (...days: [string, number][]): EstimatePoint[] =>
  days.map(([day, value]) => ({ at: `${day}T12:00:00Z`, value }));

const span = (setsPerWeek: number): MuscleSpan => ({
  sets: setsPerWeek * 4,
  setsPerWeek,
  share: 0.1,
  daysPerWeek: 1,
});
const muscle = (over: Partial<MuscleOverTime>): MuscleOverTime => ({
  muscle: 'Chest',
  region: 'chest',
  now: span(8),
  before: span(8),
  series: [],
  lastTrainedOn: '2026-03-27',
  daysSince: 2,
  ...over,
});

const facts = (day: string, volume: number): WorkoutFacts => ({
  id: day,
  day,
  hour: 12,
  weekday: 1,
  seconds: 3600,
  sets: 10,
  volume,
  records: 0,
});

describe('what stands out in the log', () => {
  it('says nothing of a log that says nothing', () => {
    expect(insights(input({}))).toEqual([]);
    expect(kinds({ trends: [trend('a', 0.02), trend('b', -0.02)], muscles: [muscle({})] })).toEqual(
      [],
    );
  });

  it('names the biggest gain and the biggest loss', () => {
    const found = insights(
      input({ trends: [trend('a', 0.04), trend('b', 0.09), trend('c', -0.05)] }),
    );
    expect(found).toMatchObject([
      { kind: 'biggest_gain', trend: { exerciseId: 'b' } },
      { kind: 'biggest_loss', trend: { exerciseId: 'c' } },
    ]);
  });

  it('finds lifts still trained whose best is weeks old', () => {
    const old = points(
      ['2026-02-10', 120],
      ['2026-02-20', 118],
      ['2026-03-01', 119],
      ['2026-03-10', 118],
    );
    const stuck = [...old, ...points(['2026-03-25', 119])];
    expect(insights(input({ estimates: new Map([['a', stuck]]) }))).toMatchObject([
      { kind: 'stalled', exerciseId: 'a', best: 120, weeks: 6, sessionsSince: 4 },
    ]);
    // Too few sessions since, no longer trained, or a best reached again only by tying it.
    expect(
      kinds({ estimates: new Map([['a', stuck.slice(0, 1).concat(stuck.slice(3))]]) }),
    ).toEqual([]);
    expect(kinds({ estimates: new Map([['a', old.concat(points(['2026-03-14', 118]))]]) })).toEqual(
      [],
    );
    expect(
      kinds({ estimates: new Map([['a', stuck.concat(points(['2026-03-27', 121]))]]) }),
    ).toEqual([]);
  });

  it('counts the new records and shows the most telling one', () => {
    const event = (kind: RecordEvent['kind'], day: string, value: number): RecordEvent => ({
      workoutId: day,
      startedAt: `${day}T12:00:00Z`,
      exerciseId: kind,
      kind,
      value,
      previous: 100,
      previousWeight: null,
      weight: null,
      reps: null,
      seconds: null,
      meters: null,
    });
    const events = [
      event('oneRepMax', '2026-02-01', 150),
      event('volume', '2026-03-10', 200),
      event('oneRepMax', '2026-03-11', 104),
      event('oneRepMax', '2026-03-12', 108),
    ];
    expect(insights(input({ events }))).toMatchObject([
      { kind: 'new_records', records: 3, exercises: 2, top: { value: 108 } },
    ]);
  });

  it('tells a muscle that fell off and one left alone', () => {
    const muscles = [
      muscle({ muscle: 'Chest', now: span(6), before: span(10) }),
      muscle({ muscle: 'Lats', now: span(3), before: span(12) }),
      muscle({
        muscle: 'Quads',
        now: span(0),
        before: null,
        daysSince: 20,
        lastTrainedOn: '2026-03-09',
      }),
      muscle({ muscle: 'Calves', daysSince: 200, lastTrainedOn: '2025-09-10' }),
      muscle({ muscle: 'Traps', daysSince: 30, lastTrainedOn: '2026-02-27' }),
    ];
    expect(insights(input({ muscles }))).toEqual([
      { kind: 'muscle_drop', muscle: 'Lats', setsPerWeek: 3, before: 12 },
      { kind: 'muscle_idle', muscle: 'Quads', days: 20, lastTrainedOn: '2026-03-09' },
    ]);
  });

  it('tells the longest run of weeks and a week heavier than any before', () => {
    const workouts = [
      facts('2026-02-24', 9000),
      facts('2026-03-03', 8000),
      facts('2026-03-10', 9500),
      facts('2026-03-17', 12000),
      facts('2026-03-18', 1000),
    ];
    expect(insights(input({ workouts }))).toEqual([
      { kind: 'record_week', weekStart: '2026-03-16', volume: 13000, previous: 9500 },
      { kind: 'longest_run', weeks: 4, endsWith: '2026-03-16', isRunning: true },
    ]);
    expect(kinds({ workouts: workouts.slice(1) })).toEqual([]);
  });
});
