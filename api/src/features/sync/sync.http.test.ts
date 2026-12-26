import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, exerciseRow, ids, setRow, T, workoutRow } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date('2026-12-05T12:00:00Z') });
});
afterAll(() => api.close());

describe('sync endpoints', () => {
  it('requires a valid token', async () => {
    expect((await api.anonymous('GET', '/v1/sync/pull')).statusCode).toBe(401);
    expect((await api.anonymous('POST', '/v1/sync/push')).statusCode).toBe(401);
  });

  it('pushes a workout and pulls it on another device', async () => {
    const user = await api.newUser();
    const phone = device(api, user);
    const answer = await phone.push({
      workouts: [workoutRow('w1', 1)],
      workout_exercises: [exerciseRow('we1', 'w1', 2)],
      logged_sets: [setRow('s1', 'we1', 3)],
    });
    expect(answer).toMatchObject({ applied: 3, unchanged: 0, rejected: [] });

    const tablet = device(api, user);
    const rows = await tablet.pullAll();
    expect(ids(rows, 'workouts')).toEqual(['w1']);
    expect(rows.logged_sets?.[0]).toEqual({
      id: 's1',
      updated_at: T(3),
      deleted: false,
      data: {
        workout_exercise_id: 'we1',
        type: 'working',
        set_index: 0,
        weight: 100,
        weight_text: null,
        reps: 5,
        seconds: null,
        rir: null,
        rest_seconds_actual: null,
        meters: null,
        cardio: null,
        logged_at: T(3),
        modified_at: null,
      },
    });
    expect((await tablet.pull()).rows).toEqual({});
  });

  it('changes nothing when the same batch comes again', async () => {
    const phone = device(api, await api.newUser());
    const batch = { workouts: [workoutRow('w1', 1, { name: 'Legs' })] };
    await phone.push(batch);
    const again = await phone.push(batch);
    expect(again).toMatchObject({ applied: 0, unchanged: 1 });
  });

  it('round-trips a body measurement of a kind the server does not know yet', async () => {
    const user = await api.newUser();
    const measurements = [
      { id: 'm1', updated_at: T(1), data: { day: '2026-12-04', kind: 'waist', value: 84.5 } },
      { id: 'm2', updated_at: T(2), data: { day: '2026-12-04', kind: 'wrist_left', value: 17 } },
    ];
    expect(await device(api, user).push({ body_measurements: measurements })).toMatchObject({
      applied: 2,
      rejected: [],
    });
    const rows = await device(api, user).pullAll();
    expect(rows.body_measurements).toEqual(measurements.map((row) => ({ ...row, deleted: false })));
    const bad = await api.call(user, 'POST', '/v1/sync/push', {
      rows: {
        body_measurements: [
          { id: 'm3', updated_at: T(3), data: { day: '2026-12-04', kind: 'Waist', value: 80 } },
        ],
      },
    });
    expect(bad.statusCode).toBe(400);
  });

  it('keeps every lifter to their own rows', async () => {
    const alice = await api.newUser();
    const bob = await api.newUser();
    await device(api, alice).push({ workouts: [workoutRow('same-id', 1, { name: 'Alice' })] });
    await device(api, bob).push({ workouts: [workoutRow('same-id', 2, { name: 'Bob' })] });

    const bobRows = await device(api, bob).pullAll();
    expect(bobRows.workouts?.map((row) => row.data?.['name'])).toEqual(['Bob']);
    const aliceWorkout = await api.call(alice, 'GET', '/v1/workouts/same-id');
    expect(aliceWorkout.json().name).toBe('Alice');
  });

  it('refuses rows to another lifter even past the API, in the database', async () => {
    const alice = await api.newUser();
    const bob = await api.newUser();
    await device(api, alice).push({
      gyms: [{ id: 'g', updated_at: T(1), data: { name: 'Mine' } }],
    });
    // As Bob, with no WHERE at all: row-level security still hides Alice's rows.
    const { createUserScope } = await import('../../db/user-scope.js');
    const seen = await createUserScope(api.db)(bob, (trx) =>
      trx.selectFrom('gyms').select('id').execute(),
    );
    expect(seen).toEqual([]);
    await expect(
      createUserScope(api.db)(bob, (trx) =>
        trx
          .insertInto('gyms')
          .values({ user_id: alice, id: 'x', updated_at: T(1), seq: 1, name: 'Sneaky' })
          .execute(),
      ),
    ).rejects.toThrow(/row-level security/);
  });

  it('hands an old client the newer server row instead of taking its stale one', async () => {
    const user = await api.newUser();
    await device(api, user).push({ gyms: [{ id: 'g', updated_at: T(5), data: { name: 'New' } }] });
    const old = await device(api, user).push({
      gyms: [{ id: 'g', updated_at: T(1), data: { name: 'Old' } }],
    });
    expect(old.rejected).toEqual([
      {
        collection: 'gyms',
        id: 'g',
        reason: 'stale',
        current: {
          id: 'g',
          updated_at: T(5),
          deleted: false,
          data: { name: 'New', equipment: [], position: 0, note: null, weights: null },
        },
      },
    ]);
  });

  it('does not lose sets logged on one device into a workout deleted on another', async () => {
    const user = await api.newUser();
    const phone = device(api, user);
    const watch = device(api, user);
    await phone.push({
      workouts: [workoutRow('w', 1)],
      workout_exercises: [exerciseRow('we', 'w', 1)],
    });
    await phone.pullAll();
    await watch.pullAll();

    // The watch logs a set at 10:20; the phone, offline, deleted the workout at 10:10.
    await watch.push({ logged_sets: [setRow('s', 'we', 20)] });
    const deletion = await phone.push({
      workouts: [{ id: 'w', updated_at: T(10), deleted: true }],
    });
    expect(deletion.rejected).toMatchObject([{ id: 'w', reason: 'has_newer_child' }]);

    // The phone gets the workout and everything under it back.
    const back = await phone.pullAll();
    expect(ids(back, 'workout_exercises')).toEqual(['we']);
    expect(ids(back, 'logged_sets')).toEqual(['s']);
  });

  it('brings a deleted workout back when a set logged later arrives', async () => {
    const user = await api.newUser();
    const phone = device(api, user);
    const watch = device(api, user);
    await phone.push({
      workouts: [workoutRow('w', 1)],
      workout_exercises: [exerciseRow('we', 'w', 1)],
    });
    await watch.pullAll();
    await phone.push({ workouts: [{ id: 'w', updated_at: T(10), deleted: true }] });
    expect(ids(await watch.pullAll(), 'workouts')).toEqual(['w (deleted)']);

    await watch.push({ logged_sets: [setRow('s', 'we', 20)] });
    const rows = await phone.pullAll();
    expect(ids(rows, 'workouts')).toEqual(['w']);
    expect(ids(rows, 'workout_exercises')).toEqual(['we']);
    expect(ids(rows, 'logged_sets')).toEqual(['s']);
  });

  it('shows rows under a deleted workout as deleted to a new device', async () => {
    const user = await api.newUser();
    const phone = device(api, user);
    await phone.push({
      workouts: [workoutRow('w', 1)],
      workout_exercises: [exerciseRow('we', 'w', 1)],
      logged_sets: [setRow('s', 'we', 2)],
    });
    await phone.push({ workouts: [{ id: 'w', updated_at: T(30), deleted: true }] });
    const rows = await device(api, user).pullAll();
    expect(ids(rows, 'logged_sets')).toEqual(['s (deleted)']);
    expect(rows.logged_sets?.[0]?.data).toBeNull();
  });

  it('keeps both sets when two devices log the same place', async () => {
    const user = await api.newUser();
    const phone = device(api, user);
    await phone.push({
      workouts: [workoutRow('w', 1)],
      workout_exercises: [exerciseRow('we', 'w', 1)],
    });
    await phone.push({ logged_sets: [setRow('s-phone', 'we', 5)] });
    const watch = await device(api, user).push({ logged_sets: [setRow('s-watch', 'we', 6)] });
    expect(watch.rejected).toMatchObject([
      { id: 's-watch', reason: 'adjusted', current: { data: { set_index: 1 } } },
    ]);
    const workout = (await api.call(user, 'GET', '/v1/workouts/w')).json();
    expect(workout.exercises[0].sets.map((set: { id: string }) => set.id)).toEqual([
      's-phone',
      's-watch',
    ]);
  });

  it('refuses a row whose parent never reached the server', async () => {
    const answer = await device(api, await api.newUser()).push({
      logged_sets: [setRow('s', 'unknown', 1)],
    });
    expect(answer.rejected).toEqual([
      { collection: 'logged_sets', id: 's', reason: 'missing_parent', current: null },
    ]);
  });

  it('pages a pull and resumes from the cursor', async () => {
    const user = await api.newUser();
    await device(api, user).push({
      gyms: [1, 2, 3].map((n) => ({ id: `g${n}`, updated_at: T(n), data: { name: `Gym ${n}` } })),
      settings: [{ id: 'weightUnit', updated_at: T(1), data: { value: 'kg' } }],
    });
    const tablet = device(api, user);
    const first = await tablet.pull(3);
    expect(first.has_more).toBe(true);
    const second = await tablet.pull(3);
    expect(second.has_more).toBe(false);
    const all = [first, second].flatMap((page) => Object.values(page.rows).flat());
    expect(all).toHaveLength(4);
  });

  it('checks what comes in', async () => {
    const user = await api.newUser();
    const half = await api.call(user, 'POST', '/v1/sync/push', {
      rows: { workouts: [workoutRow('w', 1, { program_id: 'p' })] },
    });
    expect(half.statusCode).toBe(400);
    expect(half.json().code).toBe('validation_failed');
    const twice = await api.call(user, 'POST', '/v1/sync/push', {
      rows: { gyms: [1, 1].map(() => ({ id: 'g', updated_at: T(1), data: { name: 'x' } })) },
    });
    expect(twice.json().code).toBe('duplicate_row');
    const sunday = { updated_at: T(1), data: { routine_id: 'r' } };
    const noWeekday = await api.call(user, 'POST', '/v1/sync/push', {
      rows: { week_plan_days: [{ id: '8', ...sunday }] },
    });
    expect(noWeekday.statusCode).toBe(400);
    const badDay = await api.call(user, 'POST', '/v1/sync/push', {
      rows: {
        body_weights: [{ id: 'b', updated_at: T(1), data: { day: '5.12.', kilograms: 80 } }],
      },
    });
    expect(badDay.statusCode).toBe(400);
    const ok = await api.call(user, 'POST', '/v1/sync/push', {
      rows: { week_plan_days: [{ id: '7', ...sunday }] },
    });
    expect(ok.json().applied).toBe(1);
  });

  it('refuses a batch larger than the limit', async () => {
    const small = await startTestApi({ config: { sync: { pushMaxRows: 1, pullMaxRows: 10 } } });
    try {
      const user = await small.newUser();
      const response = await small.call(user, 'POST', '/v1/sync/push', {
        rows: { gyms: [1, 2].map((n) => ({ id: `g${n}`, updated_at: T(1), data: { name: 'x' } })) },
      });
      expect(response.statusCode).toBe(413);
      expect(response.json()).toMatchObject({ code: 'batch_too_large', max_rows: 1 });
    } finally {
      await small.close();
    }
  });
});
