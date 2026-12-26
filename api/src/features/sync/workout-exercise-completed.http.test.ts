import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, T } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date('2026-12-09T12:00:00Z') });
});
afterAll(() => api.close());

const workout = { started_at: '2026-12-09T10:00:00.000Z' };
const exercise = { workout_id: 'w', position: 0, exercise_id: 'squat', slot_id: 's1' };

describe('an exercise completed early', () => {
  it('keeps when it was completed, on every device and in the API', async () => {
    const user = await api.newUser();
    const answer = await device(api, user).push({
      workouts: [{ id: 'w', updated_at: T(1), data: workout }],
      workout_exercises: [
        {
          id: 'we',
          updated_at: T(1),
          data: { ...exercise, completed_at: '2026-12-09T10:20:00.000Z' },
        },
      ],
    });
    expect(answer.rejected).toEqual([]);
    const rows = await device(api, user).pullAll();
    expect(rows.workout_exercises?.[0]?.data?.['completed_at']).toBe('2026-12-09T10:20:00.000000Z');
    const read = await api.call(user, 'GET', '/v1/workouts/w');
    expect(read.statusCode).toBe(200);
    expect(read.json().exercises[0].completed_at).toBe('2026-12-09T10:20:00.000000Z');
  });

  it('is null for an old app that sends none', async () => {
    const user = await api.newUser();
    await device(api, user).push({
      workouts: [{ id: 'w', updated_at: T(1), data: workout }],
      workout_exercises: [{ id: 'we', updated_at: T(1), data: exercise }],
    });
    const rows = await device(api, user).pullAll();
    expect(rows.workout_exercises?.[0]?.data?.['completed_at']).toBeNull();
  });
});
