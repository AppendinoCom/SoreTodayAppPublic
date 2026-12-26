import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, T } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date('2026-12-12T12:00:00Z') });
});
afterAll(() => api.close());

const workout = { started_at: '2026-12-12T10:00:00.000Z' };

describe('changes to a program day made for one workout', () => {
  it('travel to the lifter’s other devices', async () => {
    const user = await api.newUser();
    const patches = { 'd1.bench': { rest: '2 min', sets: [{ reps: 8 }, { type: 'myoRep' }] } };
    const answer = await device(api, user).push({
      workouts: [{ id: 'w', updated_at: T(1), data: { ...workout, slot_patches: patches } }],
    });
    expect(answer.rejected).toEqual([]);
    const rows = await device(api, user).pullAll();
    expect(rows.workouts?.[0]?.data?.['slot_patches']).toEqual(patches);
  });

  it('are null for an old app that sends none', async () => {
    const user = await api.newUser();
    await device(api, user).push({ workouts: [{ id: 'w', updated_at: T(1), data: workout }] });
    const rows = await device(api, user).pullAll();
    expect(rows.workouts?.[0]?.data?.['slot_patches']).toBeNull();
  });

  it('are refused when they are not patches by slot', async () => {
    const user = await api.newUser();
    const response = await api.call(user, 'POST', '/v1/sync/push', {
      rows: {
        workouts: [{ id: 'w', updated_at: T(1), data: { ...workout, slot_patches: ['d1.bench'] } }],
      },
    });
    expect(response.statusCode).toBe(400);
    expect(response.json().code).toBe('validation_failed');
  });
});

const routine = {
  name: 'Upper',
  created_at: '2026-12-12T09:00:00.000Z',
  edited_at: '2026-12-12T09:00:00.000Z',
};

describe('a plan’s own choice about tracking effort', () => {
  it('travels with a routine', async () => {
    const user = await api.newUser();
    const document = { id: 'r', name: 'Upper', effort: 'off' };
    const answer = await device(api, user).push({
      routines: [{ id: 'r', updated_at: T(1), data: { ...routine, document } }],
    });
    expect(answer.rejected).toEqual([]);
    const rows = await device(api, user).pullAll();
    expect(rows.routines?.[0]?.data?.['document']).toMatchObject({ effort: 'off' });
  });

  it('is refused when it is neither on nor off', async () => {
    const user = await api.newUser();
    const document = { id: 'r', name: 'Upper', effort: 'sometimes' };
    const response = await api.call(user, 'POST', '/v1/sync/push', {
      rows: { routines: [{ id: 'r', updated_at: T(1), data: { ...routine, document } }] },
    });
    expect(response.statusCode).toBe(400);
  });
});
