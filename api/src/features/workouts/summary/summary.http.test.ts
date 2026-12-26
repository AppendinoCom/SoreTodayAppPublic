import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import { device } from '../../../testing/sync-client.js';
import type { LiveWorkout } from '../live/live.schemas.js';
import type { WorkoutSummary } from './summary.schemas.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-22T09:00:00Z') });
});
afterAll(() => api.close());

const BENCH = 'lib.0025';
const SQUAT = 'lib.0043';
const routine = {
  id: 'r',
  name: 'Push',
  slots: [{ id: 'a', exercise: BENCH, note: 'Pause', sets: [{ x: 2, reps: '5' }] }],
};

const post = async (user: string, url: string, body: unknown = {}) => {
  const response = await api.call(user, 'POST', url, body);
  expect(response.statusCode, `${url} ${response.body}`).toBeLessThan(300);
  return response.json();
};
const get = async <T>(user: string, url: string): Promise<T> =>
  (await api.call(user, 'GET', url)).json() as T;
const change = (user: string, id: string, ...changes: object[]): Promise<LiveWorkout> =>
  post(user, `/v1/workouts/${id}/sheet/changes`, { changes });
const summaryOf = (user: string, id: string) =>
  get<WorkoutSummary>(user, `/v1/workouts/${id}/summary`);

const bench = (index: number, weight: number, reps: number, more: object = {}) => ({
  ...{ kind: 'log_set', exercise_id: BENCH, slot_id: 'a', type: 'working', set_index: index },
  values: { weight, reps },
  ...more,
});

/** A workout of the routine with the bench press logged at `weights`, finished. */
async function trained(user: string, weights: number[]): Promise<string> {
  const { id } = await post(user, '/v1/workouts', { routine_id: 'r' });
  await change(user, id, ...weights.map((weight, index) => bench(index, weight, 5)));
  await post(user, `/v1/workouts/${id}/finish`);
  return id;
}

async function lifter(): Promise<string> {
  const user = await api.newUser();
  await post(user, '/v1/routines', routine);
  return user;
}

describe('what a workout came to', () => {
  it('names the records, the muscles and the time before', async () => {
    const user = await lifter();
    const first = await trained(user, [80, 80]);
    expect(await summaryOf(user, first)).toMatchObject({
      ...{ records: [], previous: null, routine_offer: null, guided: null },
      totals: { work_sets: 2, volume: 800, exercises: 1 },
    });

    const second = await trained(user, [80, 85]);
    const summary = await summaryOf(user, second);
    expect(summary.records.map(({ kind, value, previous }) => [kind, value, previous])).toEqual(
      expect.arrayContaining([
        ['weight', 85, 80],
        ['volume', 825, 800],
      ]),
    );
    expect(summary.records[0]).toMatchObject({ exercise_id: BENCH, name: 'Barbell Bench Press' });
    expect(summary.muscles[0]).toMatchObject({ muscle: 'Chest', direct_sets: 2 });
    expect(summary.previous).toMatchObject({ id: first, totals: { volume: 800 } });
  });

  it('tells what to beat while training: earlier workouts, warm-ups aside', async () => {
    const user = await lifter();
    await trained(user, [80, 82.5]);
    const { id } = await post(user, '/v1/workouts', { routine_id: 'r' });
    const now = await change(user, id, bench(0, 100, 5), bench(0, 120, 5, { type: 'warmup' }));
    expect(now.exercises[0]!.best_weight).toBe(82.5);
    const added = await change(user, id, {
      ...{ kind: 'add_exercise', exercise_id: SQUAT, slot_id: 'new' },
    });
    expect(added.exercises[1]!.best_weight).toBeNull();
  });

  it('says how long a guided session of cardio stayed in range', async () => {
    const user = await api.newUser();
    const part = (kind: string, seconds: number, effort: number) => ({
      ...{ seconds, cardio: { kind, effort, guide: 'fatBurn' } },
    });
    const run = { id: 'run', exercise: 'lib.0685', input: 'distance' };
    const sets = [part('steady', 600, 4), part('cooldown', 120, 2)];
    await post(user, '/v1/routines', { id: 'g', name: 'Fat burn', slots: [{ ...run, sets }] });
    const { id } = await post(user, '/v1/workouts', { routine_id: 'g' });
    const logged = (index: number, seconds: number, zones: number[]) => ({
      ...{ kind: 'log_set', exercise_id: 'lib.0685', slot_id: 'run', set_index: index },
      values: { seconds, cardio: { hr: 128, zones } },
    });
    await change(user, id, logged(0, 600, [0, 540, 60, 0, 0]), logged(1, 120, [120, 0, 0, 0, 0]));
    await post(user, `/v1/workouts/${id}/finish`);
    expect((await summaryOf(user, id)).guided).toEqual({
      ...{ intent: 'fatBurn', in_range_seconds: 540, measured_seconds: 600 },
    });
  });

  it('is only for a workout that is there', async () => {
    const user = await api.newUser();
    expect((await api.call(user, 'GET', '/v1/workouts/nope/summary')).statusCode).toBe(404);
  });
});

describe('a workout kept as a routine', () => {
  it('becomes a new one, which the workout then counts as', async () => {
    const user = await api.newUser();
    const { id } = await post(user, '/v1/workouts', { name: 'Evening' });
    await change(user, id, { kind: 'add_exercise', exercise_id: BENCH, slot_id: 'a' });
    await change(user, id, bench(0, 60, 8));
    expect((await summaryOf(user, id)).routine_offer).toBeNull();
    await post(user, `/v1/workouts/${id}/finish`);
    expect((await summaryOf(user, id)).routine_offer).toBe('save');

    const saved = await post(user, `/v1/workouts/${id}/routine`, { name: ' Upper ' });
    const stored = await get<object>(user, `/v1/routines/${saved.routine_id}`);
    expect(stored).toMatchObject({
      name: 'Upper',
      document: { id: saved.routine_id, name: 'Upper', slots: [{ id: 'a', exercise: BENCH }] },
    });
    expect(await get(user, `/v1/workouts/${id}`)).toMatchObject({
      ...{ routine_id: saved.routine_id, name: 'Upper' },
    });
    expect((await summaryOf(user, id)).routine_offer).toBeNull();
    // The phone gets both.
    expect(JSON.stringify(await device(api, user).pull())).toContain(saved.routine_id);
  });

  it('brings the routine it came from up to what was done', async () => {
    const user = await lifter();
    const { id } = await post(user, '/v1/workouts', { routine_id: 'r' });
    await change(user, id, { ...bench(2, 0, 0), kind: 'add_set', values: undefined });
    await change(user, id, bench(0, 60, 5));
    await post(user, `/v1/workouts/${id}/finish`);
    expect((await summaryOf(user, id)).routine_offer).toBe('update');
    expect((await api.call(user, 'PUT', `/v1/workouts/${id}/routine`)).json()).toEqual({
      routine_id: 'r',
    });
    expect(await get(user, '/v1/routines/r')).toMatchObject({
      name: 'Push',
      document: { slots: [{ id: 'a', note: 'Pause', sets: [{ x: 3, reps: '5' }] }] },
    });
    expect((await summaryOf(user, id)).routine_offer).toBeNull();
  });

  it('is refused where there is nothing to keep', async () => {
    const user = await api.newUser();
    const { id } = await post(user, '/v1/workouts', { name: 'Empty' });
    const save = await api.call(user, 'POST', `/v1/workouts/${id}/routine`, { name: 'A' });
    expect(save.statusCode).toBe(409);
    expect((await api.call(user, 'PUT', `/v1/workouts/${id}/routine`)).statusCode).toBe(409);
  });
});
