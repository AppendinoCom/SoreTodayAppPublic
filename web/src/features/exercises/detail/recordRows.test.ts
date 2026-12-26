import { describe, expect, it } from 'vitest';
import { recordRows } from './recordRows';

const best = (value: number) => ({
  value,
  workout_id: 'w',
  started_at: '2026-04-20T17:00:00.000Z',
});
const none = {
  heaviest_weight: null,
  best_one_rep_max: null,
  most_reps: null,
  best_session_volume: null,
  longest_seconds: null,
  longest_meters: null,
  fastest_pace: null,
};

describe('the bests of an exercise', () => {
  it('are the ones it has, in the app’s order and the lifter’s units', () => {
    const rows = recordRows(
      { ...none, most_reps: best(12), heaviest_weight: best(80), best_session_volume: best(1200) },
      { weight: 'kg', distance: 'km' },
    );
    expect(rows.map(({ label, value }) => [label, value])).toEqual([
      ['Heaviest', '80 kg'],
      ['Most reps', '12 reps'],
      ['Best volume', '1,200 kg'],
    ]);
    expect(rows[0]).toMatchObject({ day: '2026-04-20', workoutId: 'w' });
    expect(recordRows(none, { weight: 'kg', distance: 'km' })).toEqual([]);
  });
});
