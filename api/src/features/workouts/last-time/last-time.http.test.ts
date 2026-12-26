import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-24T09:00:00Z') });
});
afterAll(() => api.close());

const BENCH = 'lib.0025';
const SQUAT = 'lib.0043';

interface Answer {
  exercises: { exercise_id: string; workout_id: string; sets: { type: string; reps: number }[] }[];
}

/** A finished workout of the day with these reps of the exercise, a warm-up before them. */
async function trained(user: string, id: string, day: string, exercise: string, reps: number[]) {
  const start = { id, started_at: `${day}T10:00:00Z`, completed_at: `${day}T11:00:00Z` };
  expect((await api.call(user, 'POST', '/v1/workouts', start)).statusCode).toBe(201);
  const sets = [
    ...reps.map((count, set_index) => ({ type: 'working', set_index, reps: count, weight: 60 })),
    { type: 'warmup', set_index: 0, reps: 12, weight: 20 },
  ];
  for (const set of sets) {
    const body = { exercise_id: exercise, ...set };
    const logged = await api.call(user, 'POST', `/v1/workouts/${id}/sets`, body);
    expect(logged.statusCode, logged.body).toBeLessThan(300);
  }
}

const lastTime = async (user: string, query: string): Promise<Answer['exercises']> =>
  ((await api.call(user, 'GET', `/v1/exercises/last-time?${query}`)).json() as Answer).exercises;

describe('the last time of exercises', () => {
  it('is the newest workout of each before the moment asked for', async () => {
    const user = await api.newUser();
    await trained(user, 'w1', '2026-12-08', BENCH, [8, 7]);
    await trained(user, 'w2', '2026-12-15', BENCH, [9]);
    await trained(user, 'w3', '2026-12-16', SQUAT, [5]);
    const now = await lastTime(user, `ids=${BENCH},${SQUAT},lib.0001`);
    expect(now.map((each) => [each.exercise_id, each.workout_id])).toEqual([
      [BENCH, 'w2'],
      [SQUAT, 'w3'],
    ]);
    // Its own workout does not count for a day trained already.
    const before = await lastTime(user, `ids=${BENCH}&before=2026-12-15T10:00:00Z`);
    expect(before[0]?.workout_id).toBe('w1');
    expect(before[0]?.sets.map(({ type, reps }) => [type, reps])).toEqual([
      ['warmup', 12],
      ['working', 8],
      ['working', 7],
    ]);
  });

  it('passes over a workout whose sets were all taken back, and other lifters', async () => {
    const [user, other] = [await api.newUser(), await api.newUser()];
    await trained(user, 'w1', '2026-12-08', BENCH, [8]);
    await trained(other, 'o1', '2026-12-20', BENCH, [3]);
    const start = { id: 'w2', started_at: '2026-12-15T10:00:00Z', name: 'Empty' };
    await api.call(user, 'POST', '/v1/workouts', start);
    const change = { kind: 'add_exercise', exercise_id: BENCH, slot_id: 's' };
    const url = '/v1/workouts/w2/sheet/changes';
    await api.call(user, 'POST', url, {
      changes: [change, { kind: 'skip_exercise', exercise_id: BENCH, slot_id: 's', skipped: true }],
    });
    expect((await lastTime(user, `ids=${BENCH}`)).map((each) => each.workout_id)).toEqual(['w1']);
  });

  it('asks for at least one exercise', async () => {
    const user = await api.newUser();
    expect((await api.call(user, 'GET', '/v1/exercises/last-time?ids=,')).statusCode).toBe(400);
  });
});
