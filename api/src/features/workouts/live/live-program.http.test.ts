import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import { device } from '../../../testing/sync-client.js';
import type { LiveWorkout } from './live.schemas.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-22T09:00:00Z') });
});
afterAll(() => api.close());

const BENCH = 'lib.0025';
const SQUAT = 'lib.0043';

const program = {
  id: 'p',
  name: 'Strong',
  effort: 'on',
  days: [
    {
      id: 'd1',
      name: 'Upper',
      slots: [
        { id: 'a', exercise: BENCH, sets: [{ x: 2, reps: '5', rir: 2 }] },
        { id: 'b', exercise: SQUAT, sets: [{ x: 2, reps: '8' }] },
      ],
    },
    { id: 'd2', name: 'Lower', slots: [{ id: 'c', exercise: SQUAT, sets: [{ reps: '5' }] }] },
  ],
  weeks: [{}, {}, { kind: 'deload' }],
};

const post = (user: string, url: string, body: unknown = {}) => api.call(user, 'POST', url, body);
const sheet = async (user: string, id: string): Promise<LiveWorkout> =>
  (await api.call(user, 'GET', `/v1/workouts/${id}/sheet`)).json();
const change = async (user: string, id: string, ...changes: object[]): Promise<LiveWorkout> => {
  const response = await post(user, `/v1/workouts/${id}/sheet/changes`, { changes });
  expect(response.statusCode, response.body).toBe(200);
  return response.json();
};

async function onProgram(): Promise<string> {
  const user = await api.newUser();
  expect((await post(user, '/v1/programs', { document: program })).statusCode).toBe(201);
  const run = await post(user, '/v1/program-runs', { program_id: 'p', start_day: '2026-12-14' });
  expect(run.statusCode, run.body).toBe(200);
  return user;
}

const a = { exercise_id: BENCH, slot_id: 'a' };
const bench = (index: number, values: object) => ({
  kind: 'log_set',
  ...a,
  set_index: index,
  values,
});

describe('training a day of a program', () => {
  it('starts the day chosen, and goes on with it when it is begun already', async () => {
    const user = await onProgram();
    const started = await post(user, '/v1/workouts', { week_number: 2, day_id: 'd2' });
    expect(started.statusCode, started.body).toBe(201);
    expect(started.json()).toMatchObject({ program_id: 'p', cycle: 1, week_number: 2 });
    const again = await post(user, '/v1/workouts', { week_number: 2, day_id: 'd2' });
    expect(again.json().id).toBe(started.json().id);
    const day = await sheet(user, started.json().id);
    expect(day).toMatchObject({
      name: 'Lower',
      program_name: 'Strong',
      is_free: false,
      effort: 'on',
    });
    const unknown = await post(user, '/v1/workouts', { week_number: 9, day_id: 'd2' });
    expect(unknown.statusCode).toBe(404);
    const half = await post(user, '/v1/workouts', { day_id: 'd2' });
    expect(half.statusCode).toBe(400);
  });

  it('changes the day for this workout only', async () => {
    const user = await onProgram();
    await post(user, '/v1/workouts', { id: 'w', program_day: true });
    const more = await change(
      user,
      'w',
      { kind: 'add_set', ...a, set_index: 2 },
      { kind: 'add_exercise', exercise_id: SQUAT },
      { kind: 'remove_exercise', exercise_id: SQUAT, slot_id: 'b' },
      { kind: 'order_exercises', places: [`/${SQUAT}`, 'a'] },
    );
    expect(more.exercises.map((e) => [e.key, e.lines.length])).toEqual([
      [`/${SQUAT}`, 3],
      [`a/${BENCH}`, 3],
    ]);
    expect(more.exercises[1]?.lines[2]).toMatchObject({ extra: true, planned: { reps: '5' } });
    const fewer = await change(
      user,
      'w',
      { kind: 'remove_set', ...a, set_index: 2 },
      { kind: 'remove_set', ...a, set_index: 1 },
    );
    expect(fewer.exercises[1]).toMatchObject({ extra_sets: {}, removed_sets: { working: [1] } });
    const [row] = (await device(api, user).pullAll()).workouts ?? [];
    expect(row?.data).toMatchObject({
      plan: null,
      slot_patches: { b: { removed: true } },
      exercise_order: [`/${SQUAT}`, 'a'],
    });
  });

  it('holds an exercise against the same day of the week before', async () => {
    const user = await onProgram();
    const compared: unknown[] = [];
    for (const week of [1, 2, 3]) {
      const id = `w${week}`;
      await post(user, '/v1/workouts', { id, week_number: week, day_id: 'd1' });
      const weights = [80 + week, 79 + week];
      const sets = weights.map((weight, index) => bench(index, { weight, reps: 5 }));
      compared.push((await change(user, id, ...sets)).exercises[0]?.week_before);
      await post(user, `/v1/workouts/${id}/finish`);
    }
    expect(compared).toEqual([
      null,
      { week: 1, weight: 80, this_week: 'normal' },
      { week: 2, weight: 81, this_week: 'deload' },
    ]);
  });

  it('shows last time and suggests the best set of a normal week in the slot', async () => {
    const user = await onProgram();
    for (const [week, weight] of [
      [1, 100],
      [2, 95],
      [3, 60],
    ] as const) {
      const id = `w${week}`;
      await post(user, '/v1/workouts', { id, week_number: week, day_id: 'd1' });
      await change(user, id, bench(0, { weight, reps: 5, rir: 1 }));
      await post(user, `/v1/workouts/${id}/finish`);
    }
    await post(user, '/v1/workouts', { id: 'free' });
    const free = await change(user, 'free', { kind: 'add_exercise', exercise_id: BENCH });
    expect(free.exercises[0]?.lines).toHaveLength(1);
    expect(free.exercises[0]?.lines[0]).toMatchObject({
      previous: { weight: 60 },
      suggested: { weight: 100, reps: 5 },
    });
  });

  it('says when an exercise was trained last, with the week of a program that has weeks', async () => {
    const user = await onProgram();
    const lastTimeIn = async (id: string, start: object) => {
      await post(user, '/v1/workouts', { id, ...start });
      const { exercises } = await change(user, id, bench(0, { weight: 80, reps: 5 }));
      await post(user, `/v1/workouts/${id}/finish`);
      return exercises.find(({ exercise_id }) => exercise_id === BENCH)?.last_time;
    };
    expect(await lastTimeIn('w1', { week_number: 1, day_id: 'd1' })).toBeNull();
    const second = await lastTimeIn('w2', { week_number: 2, day_id: 'd1' });
    expect(second).toMatchObject({ week: 1 });
    expect(second?.at).toMatch(/^2026-12-22T/);
    const slots = [{ id: 'a', exercise: BENCH, sets: [{ reps: '5' }] }];
    const own = await post(user, '/v1/routines', { id: 'r', name: 'Own', slots });
    expect(own.statusCode, own.body).toBe(201);
    expect(await lastTimeIn('w3', { routine_id: 'r' })).toMatchObject({ week: 2 });
    expect(await lastTimeIn('w4', { routine_id: 'r' })).toMatchObject({ week: null });
  });

  it('trains a workout again as a free one, with what was really done', async () => {
    const user = await onProgram();
    await post(user, '/v1/workouts', { id: 'w', program_day: true });
    await change(user, 'w', bench(0, { weight: 80, reps: 5 }), bench(1, { weight: 80, reps: 5 }));
    await post(user, '/v1/workouts/w/finish');
    const again = await post(user, '/v1/workouts', { repeat_workout_id: 'w', name: 'Upper' });
    expect(again.statusCode, again.body).toBe(201);
    expect(again.json()).toMatchObject({ program_id: null, routine_id: null, name: 'Upper' });
    expect(again.json().plan.slots).toEqual([
      { id: expect.any(String), exercise: BENCH, sets: [{ x: 2 }] },
    ]);
    await post(user, '/v1/workouts', { id: 'empty' });
    const nothing = await post(user, '/v1/workouts', { repeat_workout_id: 'empty' });
    expect(nothing.json().code).toBe('nothing_to_repeat');
  });

  it('tells the workout going on, wherever it was started', async () => {
    const user = await onProgram();
    const running = async () => (await api.call(user, 'GET', '/v1/workouts/running')).json();
    expect(await running()).toEqual({ workout: null });
    const phone = device(api, user);
    const at = (iso: string) => ({ updated_at: iso, data: { started_at: iso } });
    await phone.push({ workouts: [{ id: 'old', ...at('2026-12-21T18:00:00.000000Z') }] });
    expect(await running()).toEqual({ workout: null });
    const mine = at('2026-12-22T08:00:00.000000Z');
    const day = { program_id: 'p', cycle: 1, week_number: 1, day_id: 'd1' };
    await phone.push({ workouts: [{ id: 'w', ...mine, data: { ...mine.data, ...day } }] });
    expect((await running()).workout).toMatchObject({ id: 'w', name: 'Upper', total_sets: 4 });
  });
});
