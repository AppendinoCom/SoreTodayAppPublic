import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device, T } from '../../testing/sync-client.js';

let api: TestApi;

beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

const unset = {
  goal: null,
  level: null,
  days_per_week: null,
  session_minutes: null,
  split: null,
  prescribe_rir: null,
  variety: null,
  updated_at: null,
};

describe('training profile', () => {
  it('reads as not set before the lifter set anything', async () => {
    const user = await api.newUser();
    const response = await api.call(user, 'GET', '/v1/training-profile');
    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual(unset);
  });

  it('reads what the app synced, with unknown values as not set', async () => {
    const user = await api.newUser();
    await device(api, user).push({
      settings: [
        {
          id: 'trainingProfile',
          updated_at: T(1),
          data: { value: { goal: 'getStronger', level: 'advanced', daysPerWeek: 4, split: 'x' } },
        },
      ],
    });
    const profile = (await api.call(user, 'GET', '/v1/training-profile')).json();
    expect(profile).toMatchObject({
      goal: 'getStronger',
      level: 'advanced',
      days_per_week: 4,
      split: null,
      session_minutes: null,
    });
    expect(profile.updated_at).toBe(T(1));
  });

  it('changes the goal for every device and keeps the other stored keys', async () => {
    const user = await api.newUser();
    const phone = device(api, user);
    await phone.push({
      settings: [
        {
          id: 'trainingProfile',
          updated_at: T(1),
          data: { value: { goal: 'buildMuscle', sessionMinutes: 45, futureKey: [1] } },
        },
      ],
    });
    await phone.pull();
    const changed = await api.call(user, 'PATCH', '/v1/training-profile', {
      goal: 'loseFat',
      days_per_week: 3,
    });
    expect(changed.statusCode).toBe(200);
    expect(changed.json()).toMatchObject({
      goal: 'loseFat',
      days_per_week: 3,
      session_minutes: 45,
    });

    const pulled = await phone.pull();
    expect(pulled.rows['settings']).toMatchObject([
      {
        id: 'trainingProfile',
        data: { value: { goal: 'loseFat', daysPerWeek: 3, sessionMinutes: 45, futureKey: [1] } },
      },
    ]);
  });

  it('clears the goal with null and creates the setting when there was none', async () => {
    const user = await api.newUser();
    await api.call(user, 'PATCH', '/v1/training-profile', { goal: 'generalFitness' });
    const cleared = await api.call(user, 'PATCH', '/v1/training-profile', { goal: null });
    expect(cleared.json()).toMatchObject({ goal: null });
    expect(cleared.json().updated_at).not.toBeNull();
  });

  it('refuses unknown goals, out-of-range numbers and unknown fields', async () => {
    const user = await api.newUser();
    for (const body of [
      { goal: 'getHuge' },
      { days_per_week: 8 },
      { session_minutes: 5 },
      { mood: 'ok' },
    ]) {
      const response = await api.call(user, 'PATCH', '/v1/training-profile', body);
      expect(response.statusCode).toBe(400);
    }
    expect((await api.call(user, 'GET', '/v1/training-profile')).json()).toEqual(unset);
  });
});
