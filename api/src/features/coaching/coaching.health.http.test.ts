import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, T } from '../../testing/sync-client.js';

let api: TestApi;
let clock = Date.parse('2026-12-18T09:00:00Z');
const nextClock = () => new Date(clock++);
const { as, linkedPair } = coachingClient(() => api);

beforeAll(async () => {
  api = await startTestApi({ now: nextClock });
});
afterAll(() => api.close());

// Made-up values only.
const mark = { level: 'lighter', band: 'low', score: 28, patched: ['d1.bench'] };
const answer = { level: 'lighter', choice: 'lighter', band: 'low', score: 23, auto: false };
const day = '2026-12-18';

/** A client with health rows next to their training: a workout with a Readiness mark and sets. */
async function clientWithHealth() {
  const pair = await linkedPair();
  const pushed = await device(api, pair.client).push({
    workouts: [
      {
        id: 'w-ready',
        updated_at: T(1),
        data: { started_at: `${day}T08:00:00.000Z`, readiness: mark },
      },
    ],
    workout_exercises: [
      {
        id: 'we-1',
        updated_at: T(1),
        data: { workout_id: 'w-ready', exercise_id: 'lib.bench-press', position: 0 },
      },
    ],
    logged_sets: [
      {
        id: 's-1',
        updated_at: T(1),
        data: {
          workout_exercise_id: 'we-1',
          set_index: 0,
          type: 'working',
          weight: 80,
          reps: 8,
          logged_at: `${day}T08:10:00.000Z`,
        },
      },
    ],
    settings: [
      { id: `readinessPlan.${day}`, updated_at: T(1), data: { value: answer } },
      { id: 'weightUnit', updated_at: T(1), data: { value: 'kg' } },
    ],
    wellness_days: [{ id: day, updated_at: T(1), data: { day, document: { hrv: 61 } } }],
    wellness_check_ins: [
      {
        id: day,
        updated_at: T(1),
        data: {
          day,
          document: { soreness: 2, rested: 4, stress: 1, answeredAt: `${day}T07:00:00.000Z` },
        },
      },
    ],
    body_measurements: [{ id: 'm-1', updated_at: T(1), data: { day, kind: 'waist', value: 80 } }],
  });
  expect(pushed.rejected).toEqual([]);
  return pair;
}

const readinessOf = (body: { workouts: { readiness: unknown }[] }) =>
  body.workouts.map((workout) => workout.readiness);
const keysOf = (body: { settings: { key: string }[] }) => body.settings.map((s) => s.key).sort();

describe('a coach acting for a client gets no health data', () => {
  it('reads workouts without the Readiness mark, while the client still sees it', async () => {
    const { coach, client } = await clientWithHealth();
    const list = await as(coach, 'GET', '/v1/workouts', undefined, client);
    expect(list.statusCode, list.body).toBe(200);
    expect(readinessOf(list.json())).toEqual([null]);
    const one = await as(coach, 'GET', '/v1/workouts/w-ready', undefined, client);
    expect(one.json().readiness).toBeNull();
    expect(readinessOf((await api.call(client, 'GET', '/v1/workouts')).json())).toEqual([mark]);
  });

  it('changes a workout without seeing or losing its Readiness mark', async () => {
    const { coach, client } = await clientWithHealth();
    const changed = await as(coach, 'PATCH', '/v1/workouts/w-ready', { name: 'Upper' }, client);
    expect(changed.statusCode, changed.body).toBe(200);
    expect(changed.json()).toMatchObject({ name: 'Upper', readiness: null });
    const finished = await as(coach, 'POST', '/v1/workouts/w-ready/finish', {}, client);
    expect(finished.statusCode, finished.body).toBe(200);
    expect(finished.json().readiness).toBeNull();
    const own = await api.call(client, 'GET', '/v1/workouts/w-ready');
    expect(own.json()).toMatchObject({ name: 'Upper', readiness: mark });
  });

  it('reads the settings without the Readiness answers', async () => {
    const { coach, client } = await clientWithHealth();
    const settings = await as(coach, 'GET', '/v1/settings', undefined, client);
    expect(settings.statusCode, settings.body).toBe(200);
    expect(keysOf(settings.json())).toEqual(['weightUnit']);
    expect(keysOf((await api.call(client, 'GET', '/v1/settings')).json())).toEqual([
      `readinessPlan.${day}`,
      'weightUnit',
    ]);
  });

  it('still gets the plan of the day and the statistics', async () => {
    const { coach, client } = await clientWithHealth();
    const calls = [
      `/v1/plan/today?day=${day}`,
      `/v1/stats/weekly-volume?weeks=1&day=${day}`,
      `/v1/stats/weekly-cardio?weeks=1&day=${day}`,
      '/v1/exercises/lib.bench-press/history',
    ];
    for (const url of calls) {
      const response = await as(coach, 'GET', url, undefined, client);
      expect(response.statusCode, `${url}: ${response.body}`).toBe(200);
      expect(response.body).not.toContain('"band"');
      expect(response.body).not.toContain('"score"');
    }
  });
});
