import { describe, expect, it } from 'vitest';
import { recentTraining } from './recent-training.js';
import type { RecordSession } from './records.js';

const set = (weight: number | null, reps: number | null, type = 'working') => ({
  type,
  weight,
  weightText: null,
  reps,
  seconds: null,
  meters: null,
});

const entry = (
  exerciseId: string,
  workoutId: string,
  day: number,
  sets: RecordSession['sets'],
) => ({
  workoutId,
  exerciseId,
  startedAt: `2026-12-${String(day).padStart(2, '0')}T08:00:00.000Z`,
  sets,
});

const FROM = '2026-12-16T00:00:00.000Z';
const TO = '2026-12-23T00:00:00.000Z';

describe('recent training', () => {
  it('counts workouts and work sets of the span only, without warm-ups', () => {
    const summary = recentTraining(
      [
        entry('squat', 'w0', 10, [set(100, 5), set(100, 5)]),
        entry('squat', 'w1', 17, [set(60, 5, 'warmup'), set(100, 5), set(100, 5)]),
        entry('bench', 'w1', 17, [set(80, 5)]),
        entry('bench', 'w2', 20, [set(null, null)]),
        entry('curl', 'w3', 23, [set(30, 10)]),
      ],
      FROM,
      TO,
    );
    expect(summary.workouts).toBe(1);
    expect(summary.workSets).toBe(3);
  });

  it('counts records as the history does: per exercise and kind, never a first time', () => {
    const summary = recentTraining(
      [
        entry('squat', 'w0', 10, [set(100, 5)]),
        entry('bench', 'w0', 10, [set(80, 5)]),
        entry('squat', 'w1', 18, [set(105, 5)]),
        entry('bench', 'w1', 18, [set(75, 5)]),
        entry('row', 'w1', 18, [set(70, 8)]),
      ],
      FROM,
      TO,
    );
    // Squat: weight, est. 1RM, volume and the same reps at more weight. Bench and row: none.
    expect(summary.records).toBe(4);
    expect(summary.latestRecords).toMatchObject([
      { exerciseId: 'squat', workoutId: 'w1', topWeight: 105, topReps: 5 },
    ]);
  });

  it('lists the newest records first, older than the span too, and none after it', () => {
    const summary = recentTraining(
      [
        entry('squat', 'w0', 1, [set(100, 5)]),
        entry('squat', 'w1', 8, [set(105, 5)]),
        entry('squat', 'w2', 18, [set(110, 5)]),
        entry('squat', 'w3', 24, [set(115, 5)]),
      ],
      FROM,
      TO,
    );
    expect(summary.latestRecords.map((r) => r.workoutId)).toEqual(['w2', 'w1']);
    expect(summary.records).toBe(4);
  });

  it('keeps records of one moment in the same order, however the log comes', () => {
    const log = [
      entry('squat', 'w0', 1, [set(100, 5)]),
      entry('bench', 'w0', 1, [set(80, 5)]),
      entry('squat', 'w2', 18, [set(105, 5)]),
      entry('bench', 'w1', 18, [set(85, 5)]),
      entry('squat', 'w1', 18, [set(110, 5)]),
    ];
    const order = (entries: typeof log) =>
      recentTraining(entries, FROM, TO).latestRecords.map((r) => `${r.workoutId} ${r.exerciseId}`);
    expect(order(log).slice(0, 2)).toEqual(['w1 bench', 'w1 squat']);
    expect(order([log[0]!, log[1]!, log[4]!, log[3]!, log[2]!]).slice(0, 2)).toEqual(
      order(log).slice(0, 2),
    );
  });
});
