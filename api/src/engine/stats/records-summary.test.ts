import { describe, expect, it } from 'vitest';
import { recordsSummary, type LogEntry } from './records-summary.js';

const set = (weight: number | null, reps: number | null, type = 'working') => ({
  type,
  weight,
  weightText: null,
  reps,
  seconds: null,
  meters: null,
});

const entry = (exerciseId: string, workoutId: string, day: number, sets: LogEntry['sets']) => ({
  workoutId,
  exerciseId,
  startedAt: `2026-12-${String(day).padStart(2, '0')}T08:00:00.000Z`,
  sets,
});

describe('records of every exercise', () => {
  it('lists each exercise with a best, the newest record first', () => {
    const summary = recordsSummary([
      entry('squat', 'w1', 1, [set(100, 5)]),
      entry('bench', 'w1', 1, [set(80, 5)]),
      entry('squat', 'w2', 3, [set(95, 5)]),
      entry('bench', 'w2', 3, [set(85, 3)]),
      entry('curl', 'w2', 3, []),
      entry('plank', 'w2', 3, [set(null, null, 'warmup')]),
    ]);
    expect(summary.map((s) => s.exerciseId)).toEqual(['bench', 'squat']);
    expect(summary[0]).toMatchObject({
      sessionCount: 2,
      lastAt: '2026-12-03T08:00:00.000Z',
      records: { heaviestWeight: { value: 85, workoutId: 'w2' } },
    });
    // Every squat best is from the first workout.
    expect(summary[1]?.records.heaviestWeight).toMatchObject({ value: 100, workoutId: 'w1' });
    expect(summary[1]?.latestRecordAt).toBe('2026-12-01T08:00:00.000Z');
  });

  it('counts an exercise done twice in one workout as one session', () => {
    const summary = recordsSummary([
      entry('row', 'w1', 1, [set(60, 10)]),
      entry('row', 'w1', 1, [set(70, 8)]),
    ]);
    expect(summary[0]).toMatchObject({
      sessionCount: 1,
      records: { heaviestWeight: { value: 70 } },
    });
  });
});
