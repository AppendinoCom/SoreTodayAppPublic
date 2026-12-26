import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/history-import.json' with { type: 'json' };
import type { SyncedRows } from '../../engine/backup/rows-to-backup.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device, exerciseRow, setRow, T, workoutRow } from '../../testing/sync-client.js';

let api: TestApi;
let user: string;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
beforeEach(async () => {
  user = await api.newUser();
});
afterAll(() => api.close());

const remove = (what: string) => api.call(user, 'DELETE', `/v1/${what}`);
const liveIds = async (collection: keyof SyncedRows) =>
  ((await device(api, user).pullAll())[collection] ?? [])
    .filter((row) => !row.deleted)
    .map(({ id }) => id);
const at = T(1);
const note = {
  ...{ exercise_id: 'lib.squat', body: 'Knees out', created_at: at },
};

describe('deleting the training history', () => {
  const log = {
    workouts: [workoutRow('w1', 1), workoutRow('w2', 2)],
    workout_exercises: [exerciseRow('e1', 'w1', 1), exerciseRow('e2', 'w2', 2)],
    logged_sets: [setRow('s1', 'e1', 1), setRow('s2', 'e2', 2)],
    exercise_notes: [{ id: 'n1', updated_at: at, data: note }],
    progress_resets: [{ id: 'lib.squat', updated_at: at, data: { reset_at: at } }],
    settings: [{ id: 'weightUnit', updated_at: at, data: { value: 'lb' } }],
    body_weights: [{ id: 'b1', updated_at: at, data: { day: '2026-12-05', kilograms: 80 } }],
  };

  it('takes every workout off every device and leaves the rest', async () => {
    const phone = device(api, user);
    await phone.push(log);
    await phone.pullAll();
    const response = await remove('training-history');
    expect(response.json()).toEqual({ deleted_workouts: 2, deleted_baselines: 1 });

    const { workouts = [], progress_resets: baselines = [], ...others } = await phone.pullAll();
    expect(workouts.map(({ id, deleted }) => [id, deleted]).sort()).toEqual([
      ['w1', true],
      ['w2', true],
    ]);
    expect(baselines.map(({ id, deleted }) => [id, deleted])).toEqual([['lib.squat', true]]);
    expect(others).toEqual({});
    expect(await liveIds('exercise_notes')).toEqual(['n1']);
    expect(await liveIds('settings')).toEqual(['weightUnit']);
    expect(await liveIds('body_weights')).toEqual(['b1']);
    expect((await api.call(user, 'GET', '/v1/workouts')).json().workouts).toEqual([]);
    expect((await remove('training-history')).json()).toEqual({
      ...{ deleted_workouts: 0, deleted_baselines: 0 },
    });
  });

  it('gives a workout back when its file is imported again, with the sets a phone dropped', async () => {
    const { csv } = shared.cases.find(({ name }) => name.startsWith('Hevy in kilograms'))!;
    const hevy = { format: 'hevy', text: csv, time_zone: 'Europe/Bratislava' };
    const phone = device(api, user);
    await api.call(user, 'POST', '/v1/history-import', hevy);
    const first = await phone.pullAll();
    await remove('training-history');
    await phone.pullAll();
    await api.call(user, 'POST', '/v1/history-import', hevy);
    const again = await phone.pullAll();
    for (const collection of ['workouts', 'workout_exercises', 'logged_sets'] as const)
      expect(again[collection]?.map(({ id }) => id).sort()).toEqual(
        first[collection]?.map(({ id }) => id).sort(),
      );
  });

  it('is another lifter’s no more than their own', async () => {
    const other = await api.newUser();
    await device(api, other).push(log);
    expect((await remove('training-history')).json()).toMatchObject({ deleted_workouts: 0 });
    expect((await device(api, other).pullAll()).workouts?.map(({ deleted }) => deleted)).toEqual([
      false,
      false,
    ]);
  });
});

describe('deleting the wellness data', () => {
  it('takes the days, the check-ins and the answers, and nothing else', async () => {
    const phone = device(api, user);
    await phone.push({
      wellness_days: [
        { id: '2026-12-04', updated_at: at, data: { day: '2026-12-04', document: {} } },
        { id: '2026-12-05', updated_at: at, data: { day: '2026-12-05', document: {} } },
      ],
      wellness_check_ins: [
        {
          ...{ id: '2026-12-05', updated_at: at },
          data: {
            day: '2026-12-05',
            document: { soreness: 2, rested: 4, stress: 1, answeredAt: '2026-12-05T07:03:00.000Z' },
          },
        },
      ],
      settings: [
        { id: 'readinessPlan.2026-12-05', updated_at: at, data: { value: { choice: 'hold' } } },
        { id: 'wellnessEnabled', updated_at: at, data: { value: true } },
      ],
      workouts: [workoutRow('w1', 1)],
      body_weights: [{ id: 'b1', updated_at: at, data: { day: '2026-12-05', kilograms: 80 } }],
    });
    expect((await remove('wellness-data')).json()).toEqual({
      ...{ deleted_days: 2, deleted_check_ins: 1 },
    });
    expect(await liveIds('wellness_days')).toEqual([]);
    expect(await liveIds('wellness_check_ins')).toEqual([]);
    expect(await liveIds('settings')).toEqual(['wellnessEnabled']);
    expect(await liveIds('workouts')).toEqual(['w1']);
    expect(await liveIds('body_weights')).toEqual(['b1']);
  });
});

describe('an API key', () => {
  it('deletes neither', async () => {
    const created = await api.call(user, 'POST', '/v1/api-keys', {
      ...{ name: 'k', scopes: ['read', 'write'] },
    });
    const { key } = created.json<{ key: string }>();
    for (const what of ['training-history', 'wellness-data'])
      expect((await api.withKey(key, 'DELETE', `/v1/${what}`)).json().code).toBe(
        'session_required',
      );
  });
});
