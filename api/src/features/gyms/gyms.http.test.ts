import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

describe('gyms', () => {
  it('lists the lifter’s live gyms in their order', async () => {
    const user = await api.newUser();
    expect((await api.call(user, 'GET', '/v1/gyms')).json().gyms).toEqual([]);
    const pushed = await device(api, user).push({
      gyms: [
        {
          id: 'gym-b',
          updated_at: '2026-12-05T10:00:00.000000Z',
          data: { name: 'Home', equipment: ['dumbbell'], position: 1, note: null, weights: null },
        },
        {
          id: 'gym-a',
          updated_at: '2026-12-05T10:00:00.000000Z',
          data: {
            name: 'Fitko',
            equipment: ['barbell'],
            position: 0,
            note: 'Downstairs',
            weights: null,
          },
        },
      ],
    });
    expect(pushed.rejected).toEqual([]);
    const gyms = (await api.call(user, 'GET', '/v1/gyms')).json().gyms;
    expect(gyms.map((gym: { id: string }) => gym.id)).toEqual(['gym-a', 'gym-b']);
    expect(gyms[0]).toMatchObject({ name: 'Fitko', note: 'Downstairs' });
  });
});
