import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, T } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date('2026-12-15T12:00:00Z') });
});
afterAll(() => api.close());

const workout = { started_at: '2026-12-15T10:00:00.000Z' };
// Made-up values only.
const mark = {
  level: 'lighter',
  band: 'low',
  score: 28,
  removed: { 'd1.bench': [3] },
  patched: ['d1.bench'],
};

describe('the Readiness mark of a workout', () => {
  it('travels to the lifter’s other devices', async () => {
    const user = await api.newUser();
    const answer = await device(api, user).push({
      workouts: [{ id: 'w', updated_at: T(1), data: { ...workout, readiness: mark } }],
    });
    expect(answer.rejected).toEqual([]);
    const rows = await device(api, user).pullAll();
    expect(rows.workouts?.[0]?.data?.['readiness']).toEqual(mark);
  });

  it('carries the cardio it made easier, so Undo on another device puts it back', async () => {
    const user = await api.newUser();
    const eased = {
      level: 'lighter',
      cardio: {
        'd1.run': {
          warmups: [{ type: 'warmup', seconds: 480, cardio: { kind: 'warmup', effort: 3 } }],
          sets: [{ seconds: 1680, cardio: { kind: 'work', effort: 7 } }],
          extensions: null,
        },
      },
    };
    const answer = await device(api, user).push({
      workouts: [{ id: 'w', updated_at: T(1), data: { ...workout, readiness: eased } }],
    });
    expect(answer.rejected).toEqual([]);
    const rows = await device(api, user).pullAll();
    expect(rows.workouts?.[0]?.data?.['readiness']).toEqual(eased);
  });

  it('is null for an old app that sends none', async () => {
    const user = await api.newUser();
    await device(api, user).push({ workouts: [{ id: 'w', updated_at: T(1), data: workout }] });
    const rows = await device(api, user).pullAll();
    expect(rows.workouts?.[0]?.data?.['readiness']).toBeNull();
  });

  it('is refused with a level the app does not know', async () => {
    const user = await api.newUser();
    const response = await api.call(user, 'POST', '/v1/sync/push', {
      rows: {
        workouts: [
          { id: 'w', updated_at: T(1), data: { ...workout, readiness: { level: 'heavier' } } },
        ],
      },
    });
    expect(response.statusCode).toBe(400);
    expect(response.json().code).toBe('validation_failed');
  });
});
