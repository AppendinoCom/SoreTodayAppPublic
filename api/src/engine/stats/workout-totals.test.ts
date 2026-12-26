import { describe, expect, it } from 'vitest';
import type { SetFacts } from './sets.js';
import { workoutTotals } from './workout-totals.js';

const set = (fields: Partial<SetFacts & { loggedAt: string }>) => ({
  type: 'working',
  weight: null,
  weightText: null,
  reps: null,
  seconds: null,
  meters: null,
  loggedAt: '2026-12-18T16:40:00Z',
  ...fields,
});

describe('workout totals', () => {
  it('counts work sets and their volume, not warm-ups', () => {
    const totals = workoutTotals('2026-12-18T16:30:00Z', '2026-12-18T17:12:59Z', [
      { sets: [set({ type: 'warmup', weight: 16, reps: 10 }), set({ weight: 28, reps: 10 })] },
      { sets: [set({ weight: 28, reps: 9 }), set({ type: 'working' })] },
      { sets: [] },
    ]);
    expect(totals).toEqual({ workSets: 2, volume: 532, exercises: 2, durationSeconds: 2579 });
  });

  it('ends an unfinished workout at its last set', () => {
    const totals = workoutTotals('2026-12-18T16:30:00Z', null, [
      { sets: [set({ reps: 5, loggedAt: '2026-12-18T16:50:00Z' })] },
    ]);
    expect(totals.durationSeconds).toBe(20 * 60);
  });

  it('has no duration without sets, or over six hours', () => {
    expect(workoutTotals('2026-12-18T16:30:00Z', null, []).durationSeconds).toBeNull();
    expect(
      workoutTotals('2026-12-18T16:30:00Z', '2026-12-19T16:30:00Z', []).durationSeconds,
    ).toBeNull();
  });
});
