import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device, exerciseRow, setRow, workoutRow } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

describe('sync overview', () => {
  it('lists live rows and the latest write of every collection', async () => {
    const user = await api.newUser();
    const empty = await api.call(user, 'GET', '/v1/sync/overview');
    expect(empty.statusCode).toBe(200);
    expect(empty.json().cursor).toBe(0);
    expect(empty.json().collections).toHaveLength(21);
    expect(empty.json().collections.every((entry: { rows: number }) => entry.rows === 0)).toBe(
      true,
    );

    await api.call(user, 'POST', '/v1/routines', { name: 'Pull' });
    await api.call(user, 'POST', '/v1/body-weights', { day: '2026-12-06', kilograms: 80 });
    const filled = await api.call(user, 'GET', '/v1/sync/overview');
    expect(filled.json().cursor).toBeGreaterThan(0);
    const byCollection = Object.fromEntries(
      filled.json().collections.map((entry: { collection: string }) => [entry.collection, entry]),
    );
    expect(byCollection.routines).toMatchObject({ rows: 1 });
    expect(byCollection.routines.last_updated_at).toMatch(/^\d{4}-\d{2}-\d{2}T/);
    expect(byCollection.body_weights).toMatchObject({ rows: 1 });
    expect(byCollection.workouts).toEqual({
      collection: 'workouts',
      rows: 0,
      last_updated_at: null,
    });
  });

  it('leaves out the sets of a deleted workout, which stay under it', async () => {
    const user = await api.newUser();
    await device(api, user).push({
      workouts: [workoutRow('w1', 1), workoutRow('w2', 2)],
      workout_exercises: [exerciseRow('e1', 'w1', 1), exerciseRow('e2', 'w2', 2)],
      logged_sets: [setRow('s1', 'e1', 1), setRow('s2', 'e2', 2), setRow('s3', 'e2', 3, 1)],
    });
    await api.call(user, 'DELETE', '/v1/workouts/w2');
    const { collections } = (await api.call(user, 'GET', '/v1/sync/overview')).json<{
      collections: { collection: string; rows: number }[];
    }>();
    expect(collections.filter(({ rows }) => rows > 0)).toMatchObject([
      { collection: 'workouts', rows: 1 },
      { collection: 'workout_exercises', rows: 1 },
      { collection: 'logged_sets', rows: 1 },
    ]);
  });

  it('needs a token', async () => {
    const response = await api.anonymous('GET', '/v1/sync/overview');
    expect(response.statusCode).toBe(401);
  });
});
