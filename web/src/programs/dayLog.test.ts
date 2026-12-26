import { describe, expect, it } from 'vitest';
import type { LastTime, Workout } from '../api/types';
import { formatDay } from '../lib/format';
import { doneIn, lastTimeText, loggedIn, workoutOfDay } from './dayLog';

const set = (change: object = {}) => ({
  ...{ type: 'working', weight: 60, weight_text: null, reps: 8 },
  ...{ seconds: null, meters: null, rir: null },
  ...change,
});
const warmup = set({ type: 'warmup', weight: 20 });

const workout = (change: Partial<Workout> = {}) =>
  ({
    started_at: '2026-12-22T17:00:00.000000Z',
    completed_at: '2026-12-22T17:52:00.000000Z',
    totals: { duration_seconds: 3120 },
    exercises: [
      { slot_id: 'a', exercise_id: 'bench', sets: [warmup, set(), set({ reps: 7 })] },
      // Another exercise done in the same slot counts for it too.
      { slot_id: 'a', exercise_id: 'fly', sets: [set({ type: 'drop' })] },
      { slot_id: 'b', exercise_id: 'row', sets: [warmup] },
    ],
    ...change,
  }) as unknown as Workout;

const units = { weight: 'kg', distance: 'km' } as const;
const last = (sets: object[], week: number | null = 2) =>
  ({ started_at: '2026-12-15T17:00:00.000000Z', week_number: week, sets }) as unknown as LastTime;

describe('the log of a program day', () => {
  it('counts the sets of a slot without the warm-ups', () => {
    expect(['a', 'b', 'c'].map((slot) => loggedIn(workout(), slot))).toEqual([3, 0, 0]);
  });

  it('gives the working sets of a slot by the exercise they were done of', () => {
    const done = doneIn(workout(), 'a').map(({ exercise_id, sets }) => [exercise_id, sets.length]);
    expect(done).toEqual([
      ['bench', 2],
      ['fly', 1],
    ]);
    expect(doneIn(workout(), 'b')).toEqual([]);
  });

  it('says when the workout ended and how much is in it, or only that it began', () => {
    expect(workoutOfDay(workout())).toEqual({
      title: `Finished ${formatDay('2026-12-22')}`,
      facts: '3 sets logged · 52 min',
    });
    expect(workoutOfDay(workout({ completed_at: null }))).toEqual({
      title: `Started ${formatDay('2026-12-22')}`,
      facts: '3 sets logged',
    });
  });

  it('says what was done of an exercise the last time, with its week', () => {
    expect(lastTimeText(last([warmup, set({ rir: 2 }), set({ reps: 7 })]), units)).toEqual({
      when: `Last time · ${formatDay('2026-12-15')} · week 2`,
      sets: '60 kg × 8 · RIR 2, 60 kg × 7',
    });
    expect(lastTimeText(last([set({ weight: null })], null), units)).toEqual({
      when: `Last time · ${formatDay('2026-12-15')}`,
      sets: '8 reps',
    });
    expect(lastTimeText(last([warmup]), units)).toBeNull();
  });
});
