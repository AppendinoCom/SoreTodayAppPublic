import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, T } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date('2026-12-09T12:00:00Z') });
});
afterAll(() => api.close());

const workout = {
  started_at: '2026-12-09T07:00:00.000Z',
  completed_at: '2026-12-09T07:31:00.000Z',
};

describe('a workout imported from a health store', () => {
  it('says where it came from on the lifter’s other devices and in the API', async () => {
    const user = await api.newUser();
    const answer = await device(api, user).push({
      workouts: [
        { id: 'w', updated_at: T(1), data: { ...workout, imported_from: 'apple_health' } },
      ],
    });
    expect(answer.rejected).toEqual([]);
    const rows = await device(api, user).pullAll();
    expect(rows.workouts?.[0]?.data?.['imported_from']).toBe('apple_health');
    const read = (await api.call(user, 'GET', '/v1/workouts/w')).json();
    expect(read.imported_from).toBe('apple_health');
  });

  it('is null for a workout logged in the app and for an old app that sends none', async () => {
    const user = await api.newUser();
    await device(api, user).push({ workouts: [{ id: 'w', updated_at: T(1), data: workout }] });
    const rows = await device(api, user).pullAll();
    expect(rows.workouts?.[0]?.data?.['imported_from']).toBeNull();
  });

  it('refuses a store it does not know', async () => {
    const user = await api.newUser();
    const response = await api.call(user, 'POST', '/v1/sync/push', {
      rows: {
        workouts: [{ id: 'w', updated_at: T(1), data: { ...workout, imported_from: 'garmin' } }],
      },
    });
    expect(response.statusCode).toBe(400);
    expect(response.json().code).toBe('validation_failed');
  });
});
