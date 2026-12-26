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
const technique = { id: 'long', name: 'Long partials', description: 'Half reps at the bottom.' };
const program = {
  ...{ id: 'p', name: 'Strong', techniques: [technique] },
  days: [
    {
      id: 'd1',
      name: 'Upper',
      slots: [
        { id: 'a', exercise: BENCH, technique: 'long', sets: [{ x: 2, reps: '5' }] },
        { id: 'b', exercise: SQUAT, sets: [{ x: 2, reps: '8' }] },
      ],
    },
  ],
  weeks: [{}],
};
const a = { exercise_id: BENCH, slot_id: 'a' };
const b = { exercise_id: SQUAT, slot_id: 'b' };
const log = (place: object, reps = 5) => ({
  ...{ kind: 'log_set', ...place, set_index: 0 },
  values: { weight: 60, reps },
});

async function lifter(): Promise<string> {
  const user = await api.newUser();
  const post = (url: string, body: unknown) => api.call(user, 'POST', url, body);
  expect((await post('/v1/programs', { document: program })).statusCode).toBe(201);
  const run = await post('/v1/program-runs', { program_id: 'p', start_day: '2026-12-14' });
  expect(run.statusCode, run.body).toBe(200);
  expect((await post('/v1/workouts', { id: 'w', program_day: true })).statusCode).toBe(201);
  return user;
}

async function change(user: string, ...changes: object[]): Promise<LiveWorkout> {
  const response = await api.call(user, 'POST', '/v1/workouts/w/sheet/changes', { changes });
  expect(response.statusCode, response.body).toBe(200);
  return response.json();
}

describe('the workout as a whole', () => {
  it('starts over with nothing logged, skipped, added or swapped', async () => {
    const user = await lifter();
    const extra = { kind: 'add_exercise', exercise_id: 'lib.0047' };
    const skip = { kind: 'skip_exercise', ...b, skipped: true };
    const trained = await change(user, log(a), skip, extra);
    expect(trained).toMatchObject({ done_sets: 1, exercises: [{}, { skipped: true }, {}] });
    const again = await change(user, { kind: 'reset_workout' });
    expect(again).toMatchObject({ done_sets: 0, total_sets: 4 });
    expect(again.exercises.map((e) => [e.exercise_id, e.skipped])).toEqual([
      [BENCH, false],
      [SQUAT, false],
    ]);
    // Trained again, the sets of before do not come back.
    const after = await change(user, log(a, 3));
    expect(after.exercises[0]?.lines.map((line) => line.logged?.reps)).toEqual([3, undefined]);
  });

  it("explains the technique of an exercise's last sets", async () => {
    const user = await lifter();
    const { exercises } = await change(user, log(a));
    const { name, description } = technique;
    expect(exercises.map((e) => e.technique)).toEqual([{ name, description }, null]);
  });

  it('is listed with its exercises in the order of its plan', async () => {
    const user = await lifter();
    await change(user, log(b), log(a));
    const order = { exercises: [{ exercise_id: BENCH }, { exercise_id: SQUAT }] };
    const list = await api.call(user, 'GET', '/v1/workouts');
    expect(list.json().workouts).toMatchObject([order]);
    expect((await api.call(user, 'GET', '/v1/workouts/w')).json()).toMatchObject(order);
  });
});

describe('a load picked from bands', () => {
  it('is one of the bands of the gym trained at now', async () => {
    const user = await api.newUser();
    const updated_at = '2026-12-22T09:00:00.000000Z';
    const bands = [{ color: '#F9D648' }, { color: '#D94141', name: 'Light' }];
    const gym = { name: 'Home', equipment: [], position: 0, note: null, weights: { bands } };
    const own = { name: 'Band Pull-Apart', equipment: ['band'], primary_muscles: [] };
    await api.call(user, 'POST', '/v1/exercises', { id: 'apart', ...own });
    const slots = [{ id: 's', exercise: 'apart', sets: [{ reps: '15' }] }];
    const routine = await api.call(user, 'POST', '/v1/routines', { name: 'Bands', slots });
    expect(routine.statusCode, routine.body).toBe(201);
    const started = { id: 'w', routine_id: routine.json().id };
    expect((await api.call(user, 'POST', '/v1/workouts', started)).statusCode).toBe(201);
    const picked = async () => {
      const sheet = await api.call(user, 'GET', '/v1/workouts/w/sheet');
      const [exercise] = (sheet.json() as LiveWorkout).exercises;
      expect(exercise).toMatchObject({ input_mode: 'choice', slot: slots[0] });
      return exercise?.choices?.map(({ label }) => label);
    };
    expect(await picked()).toEqual(['Yellow', 'Red', 'Green', 'Blue', 'Black', 'Purple']);
    await device(api, user).push({
      gyms: [{ id: 'g', updated_at, data: gym }],
      settings: [{ id: 'activeGym', updated_at, data: { value: 'g' } }],
    });
    expect(await picked()).toEqual(['Yellow', 'Light']);
  });
});
