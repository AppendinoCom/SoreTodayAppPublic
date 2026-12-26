import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

describe('settings', () => {
  it('lists, changes and forgets synced settings through the sync rules', async () => {
    const user = await api.newUser();
    expect((await api.call(user, 'GET', '/v1/settings')).json().settings).toEqual([]);

    const changed = await api.call(user, 'PATCH', '/v1/settings', {
      changes: {
        appFocus: 'wellness',
        wellnessEnabled: true,
        sleepGoalMinutes: 480,
        plates: { bar: 20, dumbbell: 2.5, otherBar: 15, plates: [25, 20, 15] },
      },
    });
    expect(changed.statusCode).toBe(200);
    const values = Object.fromEntries(
      changed.json().settings.map((row: { key: string; value: unknown }) => [row.key, row.value]),
    );
    expect(values).toMatchObject({
      appFocus: 'wellness',
      wellnessEnabled: true,
      sleepGoalMinutes: 480,
      plates: { bar: 20, plates: [25, 20, 15] },
    });

    const updated = (
      await api.call(user, 'PATCH', '/v1/settings', {
        changes: { appFocus: 'workouts', sleepGoalMinutes: null },
      })
    ).json().settings as Array<{ key: string; value: unknown }>;
    expect(updated.find((row) => row.key === 'appFocus')?.value).toBe('workouts');
    expect(updated.some((row) => row.key === 'sleepGoalMinutes')).toBe(false);

    const pulled = await device(api, user).pullAll();
    const liveSettings = (pulled.settings ?? []).filter((row) => !row.deleted);
    expect(liveSettings.map((row) => row.id).sort()).toEqual([
      'appFocus',
      'plates',
      'wellnessEnabled',
    ]);

    const pushed = await device(api, user).push({
      settings: [
        { id: 'weightUnit', updated_at: '2099-01-01T00:00:00.000000Z', data: { value: 'lb' } },
      ],
    });
    expect(pushed.rejected).toEqual([]);
    const list = (await api.call(user, 'GET', '/v1/settings')).json().settings;
    expect(list.find((row: { key: string }) => row.key === 'weightUnit')?.value).toBe('lb');
  });

  it('needs a bearer token and write scope for changes', async () => {
    const user = await api.newUser();
    expect((await api.anonymous('GET', '/v1/settings')).statusCode).toBe(401);
    const key = (
      await api.call(user, 'POST', '/v1/api-keys', { name: 'Read key', scopes: ['read'] })
    ).json().key as string;
    expect((await api.withKey(key, 'GET', '/v1/settings')).statusCode).toBe(200);
    const blocked = await api.withKey(key, 'PATCH', '/v1/settings', {
      changes: { trackEffort: false },
    });
    expect(blocked.statusCode).toBe(403);
    expect(blocked.json().code).toBe('insufficient_scope');
  });
});
