import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, T } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date('2026-12-08T12:00:00Z') });
});
afterAll(() => api.close());

const weights = {
  dumbbells: [5, 7.5, 10],
  kettlebells: [12, 16],
  kettlebellCounts: [{ kg: 16, count: 2 }],
  plates: { bar: 20, plates: [20, 10, 5] },
  stack: { min: 5, max: 90, step: 5 },
};

describe('gyms with equipment and weights', () => {
  it('keep their weights and catalogue equipment through the server', async () => {
    const user = await api.newUser();
    const equipment = ['dumbbell', 'treadmill', 'leg-press', 'cable'];
    const answer = await device(api, user).push({
      gyms: [{ id: 'g', updated_at: T(1), data: { name: 'City', equipment, weights } }],
    });
    expect(answer.rejected).toEqual([]);
    const rows = await device(api, user).pullAll();
    expect(rows.gyms?.[0]?.data).toEqual({
      name: 'City',
      equipment,
      position: 0,
      note: null,
      weights,
    });
  });

  it('stores no weights for an old app that sends none', async () => {
    const user = await api.newUser();
    await device(api, user).push({ gyms: [{ id: 'g', updated_at: T(1), data: { name: 'Old' } }] });
    const rows = await device(api, user).pullAll();
    expect(rows.gyms?.[0]?.data?.['weights']).toBeNull();
  });

  it('refuses weights that make no sense', async () => {
    const user = await api.newUser();
    const response = await api.call(user, 'POST', '/v1/sync/push', {
      rows: {
        gyms: [{ id: 'g', updated_at: T(1), data: { name: 'x', weights: { dumbbells: [-5] } } }],
      },
    });
    expect(response.statusCode).toBe(400);
    expect(response.json().code).toBe('validation_failed');
  });
});
