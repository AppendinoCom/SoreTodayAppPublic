import { describe, expect, it } from 'vitest';
import type { SetFacts } from './sets.js';
import { isCardio, weeklyCardio } from './weekly-cardio.js';

const set = (facts: Partial<SetFacts>): SetFacts => ({
  type: 'working',
  weight: null,
  weightText: null,
  reps: null,
  seconds: null,
  meters: null,
  ...facts,
});

describe('weeklyCardio', () => {
  it('adds up time and distance per week and exercise, warm-ups left out', () => {
    const weeks = weeklyCardio([
      {
        startedAt: '2026-12-01T18:00:00Z',
        exerciseId: 'lib.0685',
        sets: [
          set({ type: 'warmup', seconds: 600, meters: 1500 }),
          set({ seconds: 120, meters: 400 }),
          set({ seconds: 125, meters: 400 }),
        ],
      },
      {
        startedAt: '2026-12-03T18:00:00Z',
        exerciseId: 'lib.0685',
        sets: [set({ seconds: 1800, meters: 5000 })],
      },
      {
        startedAt: '2026-12-04T18:00:00Z',
        exerciseId: 'lib.cardio-rowing',
        sets: [set({ seconds: 1200, meters: 4800 })],
      },
      {
        startedAt: '2026-12-08T18:00:00Z',
        exerciseId: 'lib.cardio-bike',
        sets: [set({ seconds: 900, meters: 0 })],
      },
    ]);
    expect(weeks).toEqual([
      {
        weekStart: '2026-11-30',
        seconds: 3245,
        meters: 10600,
        exercises: [
          { exerciseId: 'lib.0685', sessions: 2, seconds: 2045, meters: 5800 },
          { exerciseId: 'lib.cardio-rowing', sessions: 1, seconds: 1200, meters: 4800 },
        ],
      },
      {
        weekStart: '2026-12-07',
        seconds: 900,
        meters: 0,
        exercises: [{ exerciseId: 'lib.cardio-bike', sessions: 1, seconds: 900, meters: 0 }],
      },
    ]);
  });

  it('leaves strength and timed holds out', () => {
    const strength = [set({ weight: 100, reps: 5 }), set({ seconds: 60 })];
    expect(isCardio(strength)).toBe(false);
    expect(
      weeklyCardio([
        { startedAt: '2026-12-01T18:00:00Z', exerciseId: 'lib.squat', sets: strength },
      ]),
    ).toEqual([]);
  });
});
