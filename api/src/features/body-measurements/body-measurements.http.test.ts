import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { rowsToBackup } from '../../engine/backup/rows-to-backup.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

const path = '/v1/body-measurements';

describe('body measurements', () => {
  it('keeps one measurement a day per kind, lists them latest first and deletes them', async () => {
    const user = await api.newUser();
    const first = await api.call(user, 'POST', path, {
      day: '2026-12-01',
      kind: 'waist',
      value: 85,
    });
    expect(first.statusCode).toBe(201);
    const replaced = await api.call(user, 'POST', path, {
      day: '2026-12-01',
      kind: 'waist',
      value: 84.5,
    });
    expect(replaced.statusCode).toBe(200);
    expect(replaced.json()).toMatchObject({ id: first.json().id, kind: 'waist', value: 84.5 });
    const fat = await api.call(user, 'POST', path, {
      day: '2026-12-01',
      kind: 'body_fat',
      value: 18,
    });
    expect(fat.statusCode).toBe(201);
    await api.call(user, 'POST', path, { day: '2026-12-04', kind: 'waist', value: 84 });

    const list = (await api.call(user, 'GET', path)).json().measurements;
    expect(list.map((m: { day: string; kind: string }) => `${m.day} ${m.kind}`)).toEqual([
      '2026-12-04 waist',
      '2026-12-01 body_fat',
      '2026-12-01 waist',
    ]);
    const waist = (await api.call(user, 'GET', `${path}?kind=waist&from=2026-12-02`)).json();
    expect(waist.measurements).toEqual([expect.objectContaining({ day: '2026-12-04', value: 84 })]);
    expect((await api.call(user, 'GET', `${path}?limit=1`)).json().measurements).toHaveLength(1);

    expect((await api.call(user, 'DELETE', `${path}/${first.json().id}`)).statusCode).toBe(204);
    expect((await api.call(user, 'DELETE', `${path}/${first.json().id}`)).statusCode).toBe(404);
    const backup = rowsToBackup(await device(api, user).pullAll(), '2026-12-06T00:00:00Z');
    expect(backup.bodyMeasurements).toEqual([
      { id: fat.json().id, day: '2026-12-01', kind: 'body_fat', value: 18 },
      { id: expect.any(String), day: '2026-12-04', kind: 'waist', value: 84 },
    ]);
  });

  it('refuses an unknown kind, a value out of range and body fat of 100 % or more', async () => {
    const user = await api.newUser();
    const post = (body: object) => api.call(user, 'POST', path, { day: '2026-12-01', ...body });
    expect((await post({ kind: 'wrist_left', value: 17 })).statusCode).toBe(400);
    expect((await post({ kind: 'waist', value: 0 })).statusCode).toBe(400);
    expect((await post({ kind: 'waist', value: 1000 })).statusCode).toBe(400);
    expect((await post({ kind: 'body_fat', value: 100 })).statusCode).toBe(400);
    expect((await post({ kind: 'thigh_left', value: 150 })).statusCode).toBe(201);
    expect((await api.call(user, 'GET', `${path}?limit=1001`)).statusCode).toBe(400);
  });
});
