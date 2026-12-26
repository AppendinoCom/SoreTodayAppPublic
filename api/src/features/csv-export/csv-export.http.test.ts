import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/history-import.json' with { type: 'json' };
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
let user: string;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
beforeEach(async () => {
  user = await api.newUser();
});
afterAll(() => api.close());

const ZONE = 'Europe/Bratislava';
const hevy = shared.cases.find(({ name }) => name.startsWith('Hevy in kilograms'))!.csv;
const file = (id: string, name: string, zone = ZONE) =>
  api.call(id, 'GET', `/v1/csv-export/${name}?time_zone=${encodeURIComponent(zone)}`);
const send = (id: string, format: string, text: string, step = '') =>
  api.call(id, 'POST', `/v1/history-import${step}`, { format, text, time_zone: ZONE });
const sets = async (id: string) =>
  ((await device(api, id).pullAll()).logged_sets ?? [])
    .map(({ data }) => {
      const { type, set_index, weight, reps, seconds, meters, rir } = data as Record<
        string,
        unknown
      >;
      return JSON.stringify([type, set_index, weight, reps, seconds, meters, rir]);
    })
    .sort();

describe('the CSV export', () => {
  it('gives the workouts on the lifter’s clock, and another account reads them back', async () => {
    await send(user, 'hevy', hevy);
    const response = await file(user, 'workouts');
    expect(response.headers['content-type']).toBe('text/csv; charset=utf-8');
    expect(response.headers['content-disposition']).toBe('attachment; filename="workouts.csv"');
    const text = response.body;
    const starts = shared.cases[0]!.expected.workouts.map(({ startedAt }) =>
      startedAt.replace('T', ' '),
    );
    for (const start of starts) expect(text).toContain(`,${start},`);

    const other = await api.newUser();
    expect((await send(other, 'soretoday', text)).json()).toMatchObject({ added_workouts: 2 });
    expect(await sets(other)).toEqual(await sets(user));
    expect((await send(other, 'soretoday', text)).json()).toMatchObject({ added_workouts: 0 });
  });

  it('is no import into the log it came from', async () => {
    await send(user, 'hevy', hevy);
    const text = (await file(user, 'workouts')).body;
    expect((await send(user, 'soretoday', text, '/preview')).json()).toMatchObject({
      ...{ new_workouts: 0, known_workouts: 0, own_workouts: 2, set_count: 0 },
    });
  });

  it('writes a row for every wellness day, with the numbers the phone wrote', async () => {
    const row = (id: string, document: Record<string, unknown>) => ({
      ...{ id, updated_at: '2026-12-14T08:00:00.000000Z' },
      data: { day: id, document },
    });
    const scores = { algorithm: 3, sleep: 71, strain: { value: 12, lifting: 9, cardio: 0 } };
    await device(api, user).push({
      wellness_days: [row('2026-12-13', { steps: 6100, scores }), row('2026-12-14', { scores })],
    });
    const [head, ...rows] = (await file(user, 'wellness')).body.trimEnd().split('\r\n');
    expect(head).toMatch(/^\uFEFFdate,bedtime,.*,strain,readiness_answer$/);
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatch(/^2026-12-13,.*,6100,.*,71,,12,$/);
  });

  it('writes the body in the lifter’s units', async () => {
    await api.call(user, 'PATCH', '/v1/settings', { changes: { weightUnit: 'lb' } });
    await api.call(user, 'POST', '/v1/body-weights', { day: '2026-12-02', kilograms: 80 });
    await api.call(user, 'POST', '/v1/body-measurements', {
      ...{ day: '2026-12-02', kind: 'waist', value: 84 },
    });
    expect((await file(user, 'body-weight')).body).toBe(
      '\uFEFFdate,weight,unit\r\n2026-12-02,176.4,lb\r\n',
    );
    expect((await file(user, 'measurements')).body).toBe(
      '\uFEFFdate,kind,value,unit\r\n2026-12-02,waist,33.1,in\r\n',
    );
  });

  it('answers nothing to write with no content, and a zone it does not know with 400', async () => {
    for (const name of ['workouts', 'body-weight', 'measurements', 'wellness'])
      expect((await file(user, name)).statusCode).toBe(204);
    expect((await file(user, 'workouts', 'Mars/Olympus')).statusCode).toBe(400);
    expect((await file(user, 'photos')).statusCode).toBe(400);
  });
});
