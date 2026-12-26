import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, exerciseRow, setRow, workoutRow } from '../../testing/sync-client.js';

let api: TestApi;
let now = '2026-12-06T09:00:00.000Z';
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date(now) });
});
afterAll(() => api.close());

/** A workout with two exercises of two sets each, as a phone logs it: with ids of its own. */
const logged = {
  workouts: [workoutRow('w', 0, { name: 'Push' })],
  workout_exercises: [
    exerciseRow('phone-a', 'w', 1),
    {
      ...exerciseRow('phone-b', 'w', 1, 1),
      data: { workout_id: 'w', position: 1, exercise_id: 'lib.bench' },
    },
  ],
  logged_sets: [
    setRow('a0', 'phone-a', 2),
    setRow('a1', 'phone-a', 3, 1),
    setRow('b0', 'phone-b', 4),
    setRow('b1', 'phone-b', 5, 1),
  ],
};

type Answer = { exercises: { exercise_id: string; sets: { weight: number | null }[] }[] };

async function lifterWithWorkout() {
  now = '2026-12-06T09:00:00.000Z';
  const user = await api.newUser();
  const phone = device(api, user);
  await phone.push(logged);
  await phone.pullAll();
  const backup = (await api.call(user, 'GET', '/v1/backup')).json();
  const shown = async () => {
    const { exercises }: Answer = (await api.call(user, 'GET', '/v1/workouts/w')).json();
    return exercises.map((exercise) => [exercise.exercise_id, exercise.sets.length]);
  };
  const restore = () => api.call(user, 'POST', '/v1/backup', backup);
  return { user, phone, backup, shown, restore };
}

const ONCE = [
  ['lib.squat', 2],
  ['lib.bench', 2],
];

describe('a backup over a workout a phone logged', () => {
  it('leaves each exercise once', async () => {
    const { phone, shown, restore } = await lifterWithWorkout();
    expect(await shown()).toEqual(ONCE);
    now = '2026-12-06T10:00:00.000Z';
    expect((await restore()).statusCode).toBe(200);
    expect(await shown()).toEqual(ONCE);
    // The phone hears that its own rows went, so it does not show them twice either.
    const pulled = (await phone.pullAll()) as {
      workout_exercises: { id: string; deleted?: boolean }[];
    };
    const gone = pulled.workout_exercises.filter((row) => row.deleted).map((row) => row.id);
    expect(gone.sort()).toEqual(['phone-a', 'phone-b']);
  });

  it('is refused when a set was changed since the backup was made', async () => {
    const { phone, user, restore } = await lifterWithWorkout();
    now = '2026-12-06T11:00:00.000Z';
    const [first] = logged.logged_sets;
    const changed = {
      ...first,
      updated_at: '2026-12-06T10:30:00.000000Z',
      data: { ...first?.data, weight: 105 },
    };
    await phone.push({ logged_sets: [changed] });
    const refused = await restore();
    expect([refused.statusCode, refused.json().code]).toEqual([409, 'backup_conflict']);
    const { exercises }: Answer = (await api.call(user, 'GET', '/v1/workouts/w')).json();
    expect(exercises.map((exercise) => exercise.sets.map((set) => set.weight))).toEqual([
      [105, 100],
      [100, 100],
    ]);
  });

  it('brings a deleted one back with each exercise once', async () => {
    const { user, shown, restore } = await lifterWithWorkout();
    // The backup is from before the deletion, so it is taken only as a newer write of the workout.
    now = '2026-12-06T08:59:00.000Z';
    expect((await api.call(user, 'DELETE', '/v1/workouts/w')).statusCode).toBe(204);
    now = '2026-12-06T10:00:00.000Z';
    expect((await restore()).statusCode).toBe(200);
    expect(await shown()).toEqual(ONCE);
  });
});
