import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import type { WellnessDayResource } from '../../model/wellness.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, T } from '../../testing/sync-client.js';

/** The morning check-in answered away from the phone. Made-up values throughout. */

const lines: string[] = [];
let api: TestApi;
let at = Date.parse('2026-12-14T12:00:00Z');
beforeAll(async () => {
  api = await startTestApi({
    now: () => new Date(at++),
    config: { logLevel: 'trace' },
    dependencies: { logStream: { write: (line) => lines.push(line) } },
  });
});
afterAll(() => api.close());

const DAY = '2026-12-14';
const answers = { soreness: 2, rested: 4, stress: 1 };
const night = { bedtime: '23:05', wakeTime: '06:50', sleepQuality: 4 };

async function put(user: string, body: object, day = DAY, status = 200) {
  const response = await api.call(user, 'PUT', `/v1/wellness/check-ins/${day}`, body);
  expect(response.statusCode, response.body).toBe(status);
  return response.json() as WellnessDayResource & { code: string };
}

const stored = async (user: string, day = DAY) =>
  (await device(api, user).pullAll()).wellness_check_ins?.find(({ id }) => id === day);

describe('the check-in', () => {
  it('is kept as the phone keeps it and answered with the day', async () => {
    const user = await api.newUser();
    const day = await put(user, { ...answers, ...night, restingHr: 47, hrv: 61.237 });
    expect(day).toMatchObject({ day: DAY, check_in: { ...answers, ...night, restingHr: 47 } });
    expect((await stored(user))?.data).toEqual({
      day: DAY,
      document: {
        ...{ ...answers, ...night, restingHr: 47, hrv: 61.2 },
        answeredAt: expect.stringMatching(/^2026-12-14T12:/) as string,
      },
    });
  });

  it('changes the one of the phone, its unknown keys kept and its dropped answers gone', async () => {
    const user = await api.newUser();
    const document = { ...answers, ...night, answeredAt: '2026-12-14T06:58:00.000Z', mood: 'ok' };
    const row = { id: DAY, updated_at: T(1), data: { day: DAY, document } };
    await device(api, user).push({ wellness_check_ins: [row] });
    await put(user, { ...answers, soreness: 4 });
    const kept = await stored(user);
    expect(kept?.data).toMatchObject({ document: { soreness: 4, rested: 4, mood: 'ok' } });
    expect(kept?.data).not.toHaveProperty('document.bedtime');
    expect(kept?.data).not.toMatchObject({ document: { answeredAt: document.answeredAt } });
  });

  it('comes back after it was deleted, over a clock that ran ahead', async () => {
    const user = await api.newUser();
    const updated_at = '2026-12-14T12:30:00.000Z';
    const gone = { id: DAY, updated_at, deleted: true, data: null };
    await device(api, user).push({ wellness_check_ins: [gone] });
    await put(user, answers);
    expect(await stored(user)).toMatchObject({ deleted: false, data: { document: answers } });
  });

  it('refuses what the app would, and a morning still to come', async () => {
    const user = await api.newUser();
    expect((await put(user, { ...answers, bedtime: '23:00' }, DAY, 400)).code).toBe(
      'invalid_check_in',
    );
    await put(user, { ...answers, soreness: 6 }, DAY, 400);
    await put(user, { ...answers, ...night, bedtime: '24:10' }, DAY, 400);
    await put(user, { ...answers, restingHr: 12 }, DAY, 400);
    expect((await put(user, answers, '2026-12-16', 400)).code).toBe('day_to_come');
    // Somewhere it is the next day already.
    await put(user, answers, '2026-12-15');
    expect(await stored(user, '2026-12-16')).toBeUndefined();
  });

  it('takes a key that may write, and never reaches the log', async () => {
    const user = await api.newUser();
    const made = await api.call(user, 'POST', '/v1/api-keys', { name: 'r', scopes: ['read'] });
    const { key } = made.json() as { key: string };
    const refused = await api.app.inject({
      method: 'PUT',
      url: `/v1/wellness/check-ins/${DAY}`,
      headers: { authorization: `Bearer ${key}` },
      payload: answers,
    });
    expect(refused.statusCode).toBe(403);
    await put(user, { ...answers, hrv: 87.654 });
    expect(lines.join('\n')).not.toMatch(/87\.65|87\.7|soreness/);
  });
});
