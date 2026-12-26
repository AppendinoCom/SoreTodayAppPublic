import { describe, expect, it } from 'vitest';
import type { ExerciseSession } from '../../../api/types';
import { measuresOf } from './measures';

const session = (values: Partial<ExerciseSession>) =>
  ({
    top_weight: null,
    best_one_rep_max: null,
    most_reps: null,
    total_reps: 0,
    volume: 0,
    meters: null,
    seconds: null,
    pace: null,
    ...values,
  }) as ExerciseSession;
const units = { weight: 'kg', distance: 'mi' } as const;

describe('what the chart of an exercise follows', () => {
  it('is only what its sessions have', () => {
    const keys = (sessions: ExerciseSession[], isCardio = false) =>
      measuresOf(sessions, isCardio, units).map(({ key }) => key);
    expect(
      keys([
        session({
          top_weight: 80,
          best_one_rep_max: 95,
          most_reps: 5,
          total_reps: 15,
          volume: 1200,
        }),
      ]),
    ).toEqual(['max', 'top', 'volume', 'most', 'reps']);
    expect(keys([session({ most_reps: 12, total_reps: 30 })])).toEqual(['most', 'reps']);
    expect(keys([session({ seconds: 45 })])).toEqual(['time']);
    expect(keys([session({ meters: 5000 }), session({ seconds: 900 })], true)).toEqual([
      'distance',
      'minutes',
    ]);
  });

  it('counts in the lifter’s units', () => {
    const run = session({ meters: 1609.344, seconds: 600, pace: 372.8 });
    const [distance, , pace] = measuresOf([run], true, units);
    expect(distance?.value(run, units)).toBeCloseTo(1);
    expect(distance?.format(1, units)).toBe('1 mi');
    expect(pace?.value(run, units)).toBeCloseTo(600, 0);
    expect(pace?.format(600, units)).toBe('10:00 /mi');
  });
});
