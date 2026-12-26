import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, T } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date('2026-12-08T12:00:00Z') });
});
afterAll(() => api.close());

const workout = { started_at: '2026-12-08T10:00:00.000Z' };

describe('the order of a workout’s exercises', () => {
  it('travels to the lifter’s other devices', async () => {
    const user = await api.newUser();
    const order = ['d1.row', '/plank-hold', 'd1.bench'];
    const answer = await device(api, user).push({
      workouts: [{ id: 'w', updated_at: T(1), data: { ...workout, exercise_order: order } }],
    });
    expect(answer.rejected).toEqual([]);
    const rows = await device(api, user).pullAll();
    expect(rows.workouts?.[0]?.data?.['exercise_order']).toEqual(order);
  });

  it('is null for an old app that sends none', async () => {
    const user = await api.newUser();
    await device(api, user).push({ workouts: [{ id: 'w', updated_at: T(1), data: workout }] });
    const rows = await device(api, user).pullAll();
    expect(rows.workouts?.[0]?.data?.['exercise_order']).toBeNull();
  });

  it('refuses an order that is not a list of keys', async () => {
    const user = await api.newUser();
    const response = await api.call(user, 'POST', '/v1/sync/push', {
      rows: {
        workouts: [{ id: 'w', updated_at: T(1), data: { ...workout, exercise_order: [''] } }],
      },
    });
    expect(response.statusCode).toBe(400);
    expect(response.json().code).toBe('validation_failed');
  });
});
