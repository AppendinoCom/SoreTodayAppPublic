import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import { device, T } from '../../../testing/sync-client.js';
import type { LiveExercise, LiveWorkout } from './live.schemas.js';

/** Percentages of a one-rep max in a workout; the rules are in `fixtures/percent-tips.json`. */

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-22T09:00:00Z') });
});
afterAll(() => api.close());

const BENCH = 'lib.0025';
const DUMBBELLS = 'lib.0289';
const SQUAT = 'lib.0043';

const program = {
  id: 'p',
  name: 'Waves',
  days: [
    {
      id: 'd1',
      name: 'Heavy',
      slots: [
        { id: 'a', exercise: BENCH, sets: [{ x: 2, reps: '5', percent: '75' }] },
        { id: 'b', exercise: DUMBBELLS, percentOf: SQUAT, sets: [{ reps: '5', percent: '50-55' }] },
        { id: 'c', exercise: SQUAT, sets: [{ reps: '5' }] },
      ],
    },
  ],
};

const post = async (user: string, url: string, body: unknown = {}) => {
  const response = await api.call(user, 'POST', url, body);
  expect(response.statusCode, `${url} ${response.body}`).toBeLessThan(300);
  return response.json();
};
const change = (user: string, ...changes: object[]): Promise<LiveWorkout> =>
  post(user, '/v1/workouts/w/sheet/changes', { changes });
const sheet = async (user: string): Promise<LiveExercise[]> =>
  ((await api.call(user, 'GET', '/v1/workouts/w/sheet')).json() as LiveWorkout).exercises;

/** Bench 100 x 6 and squat 140 x 5 last week: maxima of 120 and 163.3 kg. */
async function trained(settings: Record<string, unknown> = {}): Promise<string> {
  const user = await api.newUser();
  const updated_at = T(1);
  const lifts = [
    { id: 'e1', exercise_id: BENCH, weight: 100, reps: 6 },
    { id: 'e2', exercise_id: SQUAT, weight: 140, reps: 5 },
  ];
  const pushed = await device(api, user).push({
    workouts: [{ id: 'before', updated_at, data: { started_at: '2026-12-15T09:00:00Z' } }],
    workout_exercises: lifts.map(({ id, exercise_id }, position) => ({
      ...{ id, updated_at },
      data: { workout_id: 'before', exercise_id, slot_id: null, position },
    })),
    logged_sets: lifts.map(({ id, weight, reps }) => ({
      ...{ id: `${id}.0`, updated_at },
      data: {
        ...{ workout_exercise_id: id, type: 'working', set_index: 0, weight, reps },
        logged_at: '2026-12-15T09:10:00Z',
      },
    })),
    settings: Object.entries(settings).map(([id, value]) => ({ id, updated_at, data: { value } })),
  });
  expect(pushed.rejected).toEqual([]);
  await post(user, '/v1/programs', { document: program });
  await post(user, '/v1/program-runs', { program_id: 'p', start_day: '2026-12-21' });
  await post(user, '/v1/workouts', { id: 'w', program_day: true });
  return user;
}

describe('sets planned as a percentage of a one-rep max', () => {
  it('are told with their weight, and a tick logs the plan', async () => {
    const [bench, dumbbells, squat] = await sheet(await trained());
    expect(bench).toMatchObject({
      percent_load: {
        ...{ exercise_id: BENCH, max_of: BENCH, one_rep_max_kg: 120 },
        loads: [{ percent: '75', from_kg: 90, to_kg: 90 }],
      },
      progression: null,
    });
    expect(bench!.lines[0]).toMatchObject({
      tip: {
        ...{ reason: 'percent', weight: 90, percent: '75', one_rep_max: 120, trend: 'steady' },
        values: { weight: 90, reps: 5 },
      },
      ...{ suggested: { weight: 90, reps: 5 }, previous: { weight: 100, reps: 6 } },
    });
    // Half of the squat's 163.3 kg, down to what dumbbells there are.
    expect(dumbbells!.percent_load).toMatchObject({ max_of: SQUAT, one_rep_max_kg: 163.33 });
    expect(dumbbells!.percent_load?.max_of_name).toMatch(/squat/i);
    expect(dumbbells!.lines[0]?.tip?.weight).toBe(dumbbells!.percent_load?.loads[0]?.from_kg);
    expect(squat!.percent_load).toBeNull();
  });

  it('are the plan also with the tips switched off', async () => {
    const [bench] = await sheet(await trained({ showProgressTips: false }));
    expect(bench!.lines[0]).toMatchObject({ tip: null, suggested: { weight: 90, reps: 5 } });
  });

  it('count from the maximum of the exercise that stands in', async () => {
    const user = await trained();
    const swap = { kind: 'swap_exercise', exercise_id: DUMBBELLS, slot_id: 'b', to: BENCH };
    const today = (await change(user, swap)).exercises[1];
    expect(today).toMatchObject({ swapped: true, percent_load: { max_of: BENCH } });
    const forGood = (await change(user, { ...swap, lasting: true })).exercises[1];
    expect(forGood).toMatchObject({ swapped: false, percent_load: { max_of: BENCH } });
    expect(forGood?.slot?.['percentOf']).toBeUndefined();
    const { slot_changes } = await device(api, user).pullAll();
    expect(slot_changes?.map(({ data }) => (data as { patch: unknown }).patch)).toEqual([
      { exercise: BENCH, note: null, percentOf: null },
    ]);
  });

  it('keep the maximum of the day in a finished workout', async () => {
    const user = await trained();
    const response = await api.call(user, 'PATCH', '/v1/workouts/w', {
      completed_at: '2026-12-22T10:00:00Z',
    });
    expect(response.statusCode, response.body).toBe(200);
    const [bench] = await sheet(user);
    expect(bench).toMatchObject({ percent_load: { one_rep_max_kg: 120 } });
    expect(bench!.lines[0]?.tip).toBeNull();
  });
});
