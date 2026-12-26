import { describe, expect, it } from 'vitest';
import { exerciseRecords, summarizeSession } from './exercise-history.js';
import { estimateOneRepMax } from './one-rep-max.js';
import { isMuscleSet, isWorkSet, type SetFacts } from './sets.js';
import { weeklyVolume } from './weekly-volume.js';

const set = (fields: Partial<SetFacts>): SetFacts => ({
  type: 'working',
  weight: null,
  weightText: null,
  reps: null,
  seconds: null,
  meters: null,
  ...fields,
});

describe('exercise history', () => {
  it('estimates a one-rep max by Epley up to twelve reps', () => {
    expect(estimateOneRepMax(100, 1)).toBe(100);
    expect(estimateOneRepMax(100, 3)).toBeCloseTo(110);
    expect(estimateOneRepMax(100, 13)).toBeNull();
    expect(estimateOneRepMax(null, 5)).toBeNull();
  });

  it('sums up a session from its work sets only', () => {
    const summary = summarizeSession({
      workoutId: 'w',
      startedAt: '2026-12-01T10:00:00Z',
      sets: [
        set({ type: 'warmup', weight: 200, reps: 1 }),
        set({ weight: 100, reps: 3 }),
        set({ weight: 90, reps: 5 }),
      ],
    });
    expect(summary).toEqual({
      workoutId: 'w',
      startedAt: '2026-12-01T10:00:00Z',
      workSets: 2,
      topWeight: 100,
      topReps: 3,
      bestOneRepMax: 110,
      volume: 750,
      meters: null,
      seconds: null,
      pace: null,
    });
  });

  it('sums up a cardio session by distance, time and pace', () => {
    const summary = summarizeSession({
      workoutId: 'run',
      startedAt: '2026-12-01T17:00:00Z',
      sets: [
        set({ type: 'warmup', seconds: 300, meters: 600 }),
        set({ seconds: 1500, meters: 5000 }),
        set({ seconds: 120 }),
      ],
    });
    expect(summary).toMatchObject({ workSets: 2, meters: 5000, seconds: 1620, pace: 300 });
    expect(summary.topWeight).toBeNull();
  });

  it('keeps the first session that reached a best', () => {
    const records = exerciseRecords([
      { workoutId: 'b', startedAt: '2026-12-02', sets: [set({ weight: 100, reps: 3 })] },
      {
        workoutId: 'a',
        startedAt: '2026-12-01',
        sets: [set({ weight: 100, reps: 5 }), set({ type: 'hold', seconds: 30 })],
      },
      { workoutId: 'c', startedAt: '2026-12-03', sets: [set({ seconds: 300, meters: 1000 })] },
    ]);
    expect(records.heaviestWeight).toEqual({ value: 100, workoutId: 'a', startedAt: '2026-12-01' });
    expect(records.bestOneRepMax?.workoutId).toBe('a');
    expect(records.mostReps?.value).toBe(5);
    expect(records.longestSeconds).toMatchObject({ value: 300, workoutId: 'c' });
    expect(records.longestMeters?.value).toBe(1000);
    expect(records.fastestPace).toMatchObject({ value: 300, workoutId: 'c' });
  });

  it('takes the fastest pace as the lowest seconds per kilometre, the first one keeping it', () => {
    const records = exerciseRecords([
      { workoutId: 'a', startedAt: '2026-12-01', sets: [set({ seconds: 600, meters: 2000 })] },
      { workoutId: 'b', startedAt: '2026-12-02', sets: [set({ seconds: 560, meters: 2000 })] },
      { workoutId: 'c', startedAt: '2026-12-03', sets: [set({ seconds: 280, meters: 1000 })] },
      { workoutId: 'd', startedAt: '2026-12-04', sets: [set({ seconds: 900 })] },
    ]);
    expect(records.fastestPace).toEqual({ value: 280, workoutId: 'b', startedAt: '2026-12-02' });
  });
});

describe('work sets', () => {
  it('counts a distance, or a time that is not a hold, as the app does', () => {
    expect(isWorkSet(set({ meters: 5000 }))).toBe(true);
    expect(isWorkSet(set({ seconds: 1500 }))).toBe(true);
    expect(isWorkSet(set({ type: 'hold', seconds: 30 }))).toBe(false);
    expect(isWorkSet(set({ type: 'warmup', meters: 1000 }))).toBe(false);
    expect(isWorkSet(set({}))).toBe(false);
  });

  it('credits no muscle for a set that covers a distance', () => {
    expect(isMuscleSet(set({ seconds: 1500, meters: 5000 }))).toBe(false);
    expect(isMuscleSet(set({ seconds: 60 }))).toBe(true);
    expect(isMuscleSet(set({ reps: 8 }))).toBe(true);
  });

  it('summarizes a run as work sets that move no weight', () => {
    const summary = summarizeSession({
      workoutId: 'r',
      startedAt: '2026-12-01T07:00:00Z',
      sets: [set({ type: 'warmup', seconds: 300 }), set({ seconds: 1530, meters: 5200 })],
    });
    expect(summary).toMatchObject({ workSets: 1, topWeight: null, volume: 0 });
  });
});

describe('weekly volume', () => {
  it('leaves distance sets out of muscle volume', () => {
    const weeks = weeklyVolume([
      {
        startedAt: '2026-12-01T07:00:00Z',
        primaryMuscles: ['Quads'],
        secondaryMuscles: ['Calves'],
        sets: [set({ seconds: 1530, meters: 5200 })],
      },
      {
        startedAt: '2026-12-02T07:00:00Z',
        primaryMuscles: ['Abs'],
        secondaryMuscles: [],
        sets: [set({ seconds: 60 }), set({ type: 'hold', seconds: 20 })],
      },
    ]);
    expect(weeks).toEqual([
      {
        weekStart: '2026-11-30',
        workSets: 2,
        muscles: [{ muscle: 'Abs', sets: 1, directSets: 1, indirectSets: 0 }],
      },
    ]);
  });

  it('credits sets per muscle and week, secondary muscles half', () => {
    const weeks = weeklyVolume([
      {
        startedAt: '2026-12-01T10:00:00Z',
        primaryMuscles: ['Chest'],
        secondaryMuscles: ['Triceps'],
        sets: [set({ reps: 5 }), set({ reps: 5 }), set({ type: 'warmup', reps: 5 })],
      },
      {
        startedAt: '2026-12-06T10:00:00Z',
        primaryMuscles: ['Triceps', 'Triceps'],
        secondaryMuscles: [],
        sets: [set({ reps: 10 })],
      },
      {
        startedAt: '2026-12-07T10:00:00Z',
        primaryMuscles: ['Quads'],
        secondaryMuscles: [],
        sets: [set({ weightText: 'band' })],
      },
      {
        startedAt: '2026-12-07T10:00:00Z',
        primaryMuscles: ['Abs'],
        secondaryMuscles: [],
        sets: [],
      },
    ]);
    expect(weeks).toEqual([
      {
        weekStart: '2026-11-30',
        workSets: 3,
        muscles: [
          { muscle: 'Chest', sets: 2, directSets: 2, indirectSets: 0 },
          { muscle: 'Triceps', sets: 2, directSets: 1, indirectSets: 2 },
        ],
      },
      {
        weekStart: '2026-12-07',
        workSets: 1,
        muscles: [{ muscle: 'Quads', sets: 1, directSets: 1, indirectSets: 0 }],
      },
    ]);
  });
});
