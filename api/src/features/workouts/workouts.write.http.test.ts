import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

const post = (user: string, url: string, body: unknown = {}) => api.call(user, 'POST', url, body);

describe('workout writes', () => {
  it('start a free workout, log sets that bring their exercise along, finish it', async () => {
    const user = await api.newUser();
    const started = await post(user, '/v1/workouts', { id: 'w1', name: 'Evening' });
    expect(started.statusCode).toBe(201);
    expect(started.json()).toMatchObject({
      id: 'w1',
      name: 'Evening',
      completed_at: null,
      exercises: [],
    });
    const first = await post(user, '/v1/workouts/w1/sets', {
      exercise_id: 'lib.0001',
      weight: 60,
      reps: 8,
      rir: 2,
    });
    expect(first.statusCode).toBe(201);
    expect(first.json()).toMatchObject({
      type: 'working',
      set_index: 0,
      weight: 60,
      reps: 8,
      rir: 2,
    });
    const second = (
      await post(user, '/v1/workouts/w1/sets', { exercise_id: 'lib.0001', weight: 62.5, reps: 6 })
    ).json();
    expect(second).toMatchObject({
      set_index: 1,
      rir: null,
      workout_exercise_id: first.json().workout_exercise_id,
    });
    await post(user, '/v1/workouts/w1/sets', {
      exercise_id: 'lib.0001',
      type: 'warmup',
      weight: 20,
      reps: 10,
    });
    await post(user, '/v1/workouts/w1/sets', {
      exercise_id: 'own.row',
      seconds: 300,
      meters: 1200,
    });
    const finished = (await post(user, '/v1/workouts/w1/finish')).json();
    expect(finished.completed_at).not.toBeNull();
    expect(
      finished.exercises.map((e: { exercise_id: string; position: number }) => [
        e.exercise_id,
        e.position,
      ]),
    ).toEqual([
      ['lib.0001', 0],
      ['own.row', 1],
    ]);
    expect(
      finished.exercises[0].sets.map(
        (s: { type: string; set_index: number }) => `${s.type}${s.set_index}`,
      ),
    ).toEqual(['warmup0', 'working0', 'working1']);
    expect(finished.exercises[1].sets[0]).toMatchObject({ meters: 1200, seconds: 300, rir: null });
  });

  it('log a workout done earlier as finished in one call, never ending before it starts', async () => {
    const user = await api.newUser();
    const done = await post(user, '/v1/workouts', {
      started_at: '2026-12-20T17:00:00.000Z',
      completed_at: '2026-12-20T18:00:00.000Z',
      name: 'Forgot to log',
    });
    expect(done.statusCode).toBe(201);
    expect(done.json()).toMatchObject({ name: 'Forgot to log' });
    expect(Date.parse(done.json().started_at)).toBe(Date.parse('2026-12-20T17:00:00Z'));
    expect(Date.parse(done.json().completed_at)).toBe(Date.parse('2026-12-20T18:00:00Z'));
    const wrong = await post(user, '/v1/workouts', {
      started_at: '2026-12-20T17:00:00.000Z',
      completed_at: '2026-12-20T16:00:00.000Z',
    });
    expect(wrong.statusCode).toBe(400);
    expect(wrong.json().code).toBe('ends_before_start');
    const list = (await api.call(user, 'GET', '/v1/workouts')).json();
    expect(list.workouts).toHaveLength(1);
  });

  it('pause and resume a workout; finishing ends a pause going on', async () => {
    const user = await api.newUser();
    await post(user, '/v1/workouts', { id: 'p' });
    const paused = await post(user, '/v1/workouts/p/pause', {});
    expect(paused.statusCode).toBe(200);
    expect(paused.json().paused_at).not.toBeNull();
    const again = await post(user, '/v1/workouts/p/pause', {});
    expect(again.json().paused_at).toBe(paused.json().paused_at);
    const resumed = (await post(user, '/v1/workouts/p/resume', {})).json();
    expect([resumed.paused_at, resumed.paused_seconds]).toEqual([null, 0]);
    await post(user, '/v1/workouts/p/pause', {});
    const finished = (await post(user, '/v1/workouts/p/finish', {})).json();
    expect(finished.paused_at).toBeNull();
    expect(finished.completed_at).not.toBeNull();
    expect((await post(user, '/v1/workouts/nope/pause', {})).statusCode).toBe(404);
  });

  it('never put an RIR on a warm-up', async () => {
    const user = await api.newUser();
    await post(user, '/v1/workouts', { id: 'w' });
    const warmup = await post(user, '/v1/workouts/w/sets', {
      exercise_id: 'x',
      type: 'warmup',
      reps: 5,
      rir: 3,
    });
    expect(warmup.statusCode).toBe(400);
    expect(warmup.json().code).toBe('rir_on_warmup');
    const set = (
      await post(user, '/v1/workouts/w/sets', { exercise_id: 'x', reps: 5, rir: 3 })
    ).json();
    const toWarmup = await api.call(user, 'PATCH', `/v1/sets/${set.id}`, { type: 'warmup' });
    expect(toWarmup.json().code).toBe('rir_on_warmup');
    const cleared = await api.call(user, 'PATCH', `/v1/sets/${set.id}`, {
      type: 'warmup',
      rir: null,
    });
    expect(cleared.json()).toMatchObject({ type: 'warmup', rir: null, reps: 5 });
  });

  it('change and remove sets; later sets move up', async () => {
    const user = await api.newUser();
    await post(user, '/v1/workouts', { id: 'w' });
    const ids: string[] = [];
    for (const reps of [10, 9, 8])
      ids.push(
        (await post(user, '/v1/workouts/w/sets', { exercise_id: 'x', weight: 50, reps })).json().id,
      );
    const changed = (await api.call(user, 'PATCH', `/v1/sets/${ids[1]}`, { weight: 55 })).json();
    expect(changed).toMatchObject({ weight: 55, reps: 9 });
    expect(changed.modified_at).not.toBeNull();
    expect((await api.call(user, 'DELETE', `/v1/sets/${ids[0]}`)).statusCode).toBe(204);
    expect((await api.call(user, 'DELETE', `/v1/sets/${ids[0]}`)).statusCode).toBe(404);
    const sets = (await api.call(user, 'GET', '/v1/workouts/w')).json().exercises[0].sets;
    expect(sets.map((s: { reps: number; set_index: number }) => [s.reps, s.set_index])).toEqual([
      [9, 0],
      [8, 1],
    ]);
    expect((await api.call(user, 'PATCH', '/v1/sets/nope', { reps: 1 })).statusCode).toBe(404);
  });

  it('start from a routine with a copy of it as the plan, and log against its slots', async () => {
    const user = await api.newUser();
    await post(user, '/v1/routines', {
      id: 'r',
      name: 'Push',
      slots: [{ id: 's1', exercise: 'lib.0001', sets: [{ x: 3, reps: '8' }] }],
    });
    const workout = (await post(user, '/v1/workouts', { routine_id: 'r' })).json();
    expect(workout).toMatchObject({
      routine_id: 'r',
      name: 'Push',
      plan: { id: 'r', name: 'Push' },
    });
    const set = (
      await post(user, `/v1/workouts/${workout.id}/sets`, {
        exercise_id: 'lib.0001',
        slot_id: 's1',
        reps: 8,
      })
    ).json();
    const again = (
      await post(user, `/v1/workouts/${workout.id}/sets`, {
        exercise_id: 'lib.0001',
        workout_exercise_id: set.workout_exercise_id,
        reps: 7,
      })
    ).json();
    expect(again.set_index).toBe(1);
    const view = (await api.call(user, 'GET', `/v1/workouts/${workout.id}`)).json();
    expect(view.exercises[0].slot_id).toBe('s1');
    expect((await post(user, '/v1/workouts', { routine_id: 'gone' })).statusCode).toBe(404);
    const both = await post(user, '/v1/workouts', { routine_id: 'r', program_day: true });
    expect(both.statusCode).toBe(400);
    expect((await post(user, '/v1/workouts', { program_day: true })).json().code).toBe(
      'no_program_day',
    );
    const wrongRow = await post(user, `/v1/workouts/${workout.id}/sets`, {
      exercise_id: 'x',
      workout_exercise_id: 'nope',
    });
    expect(wrongRow.statusCode).toBe(404);
  });

  it('a set logged without its slot goes to the open slot of its exercise', async () => {
    const user = await api.newUser();
    const slots = ['s1', 's2'].map((id) => ({ id, exercise: 'bench', sets: [{ reps: '8' }] }));
    await post(user, '/v1/routines', { id: 'r', name: 'Push', slots });
    await post(user, '/v1/workouts', { id: 'w', routine_id: 'r' });
    const rows = async (url: string) =>
      (await api.call(user, 'GET', url))
        .json()
        .exercises.map((row: { exercise_id: string; slot_id: string | null }) => [
          row.exercise_id,
          row.slot_id,
        ]);
    await post(user, '/v1/workouts/w/sets', { exercise_id: 'bench', reps: 8 });
    await post(user, '/v1/workouts/w/sets', { exercise_id: 'curl', reps: 12 });
    expect(await rows('/v1/workouts/w')).toEqual([
      ['bench', 's1'],
      ['curl', null],
    ]);
    // An explicit null says it is outside the plan.
    await post(user, '/v1/workouts', { id: 'w2', routine_id: 'r' });
    await post(user, '/v1/workouts/w2/sets', { exercise_id: 'bench', slot_id: null, reps: 8 });
    expect(await rows('/v1/workouts/w2')).toEqual([['bench', null]]);
  });

  it('a set of a program day finds its slot in the day the run plans', async () => {
    const user = await api.newUser();
    const slot = (id: string, exercise: string) => ({ id, exercise, sets: [{ reps: '8' }] });
    const days = [
      { id: 'd1', name: 'Push', slots: [slot('a', 'bench'), slot('b', 'fly'), slot('c', 'dip')] },
    ];
    await post(user, '/v1/programs', { document: { id: 'p', name: 'P', days } });
    await post(user, '/v1/program-runs', { program_id: 'p', start_day: '2026-12-05' });
    const phone = device(api, user);
    await phone.push({
      slot_changes: [
        {
          id: 'change',
          updated_at: '2026-12-05T09:00:00.000000Z',
          data: {
            ...{ program_id: 'p', slot_id: 'b', cycle: 1, week_number: 1, day_id: 'd1' },
            patch: { exercise: 'cable-fly' },
          },
        },
      ],
      workouts: [
        {
          id: 'w',
          updated_at: '2026-12-05T10:00:00.000000Z',
          data: {
            started_at: '2026-12-05T10:00:00.000000Z',
            ...{ program_id: 'p', cycle: 1, week_number: 1, day_id: 'd1' },
            slot_patches: { c: { removed: true } },
          },
        },
      ],
    });
    for (const exercise_id of ['cable-fly', 'bench', 'dip'])
      expect((await post(user, '/v1/workouts/w/sets', { exercise_id, reps: 8 })).statusCode).toBe(
        201,
      );
    const view = (await api.call(user, 'GET', '/v1/workouts/w')).json();
    // In the order of the plan, as the app shows a workout, whatever was logged first.
    expect(view.exercises.map((row: { slot_id: string | null }) => row.slot_id)).toEqual([
      'a',
      'b',
      null,
    ]);
  });

  it('rename, reopen and delete a workout; other devices pull every change', async () => {
    const user = await api.newUser();
    const phone = device(api, user);
    await post(user, '/v1/workouts', { id: 'w', started_at: '2026-12-05T10:00:00Z' });
    await post(user, '/v1/workouts/w/sets', { exercise_id: 'x', reps: 5 });
    const pulled = await phone.pullAll();
    expect(pulled.logged_sets?.[0]?.data).toMatchObject({ reps: 5 });
    const renamed = (
      await api.call(user, 'PATCH', '/v1/workouts/w', { name: 'Legs', completed_at: null })
    ).json();
    expect(renamed).toMatchObject({ name: 'Legs', started_at: '2026-12-05T10:00:00.000000Z' });
    expect((await api.call(user, 'DELETE', '/v1/workouts/w')).statusCode).toBe(204);
    expect((await api.call(user, 'GET', '/v1/workouts/w')).statusCode).toBe(404);
    expect((await api.call(user, 'DELETE', '/v1/workouts/w')).statusCode).toBe(404);
    expect((await api.call(user, 'PATCH', '/v1/workouts/w', { name: 'x' })).statusCode).toBe(404);
    expect((await post(user, '/v1/workouts/w/finish')).statusCode).toBe(404);
    expect((await post(user, '/v1/workouts/w/sets', { exercise_id: 'x' })).statusCode).toBe(404);
    const later = await phone.pullAll();
    expect(later.workouts?.[0]).toMatchObject({ id: 'w', deleted: true });
    // The device hides what hangs under a deleted workout itself (docs/SYNC_AND_API.md).
    expect(later.logged_sets).toBeUndefined();
  });

  it('move a finished workout with its sets and correct how long it lasted', async () => {
    const user = await api.newUser();
    const change = (body: unknown) => api.call(user, 'PATCH', '/v1/workouts/w', body);
    await post(user, '/v1/workouts', {
      id: 'w',
      started_at: '2026-12-05T10:00:00Z',
      completed_at: '2026-12-05T11:00:00Z',
    });
    const at = '2026-12-05T10:20:00Z';
    await post(user, '/v1/workouts/w/sets', { exercise_id: 'x', reps: 5, logged_at: at });
    const moved = (await change({ started_at: '2026-12-05T07:30:00Z' })).json();
    expect(moved).toMatchObject({
      started_at: '2026-12-05T07:30:00.000000Z',
      completed_at: '2026-12-05T08:30:00.000000Z',
      totals: { duration_seconds: 3600 },
    });
    expect(moved.exercises[0].sets[0].logged_at).toBe('2026-12-05T07:50:00.000000Z');
    const longer = (await change({ duration_seconds: 5400 })).json();
    expect(longer.completed_at).toBe('2026-12-05T09:00:00.000000Z');
    expect(longer.exercises[0].sets[0].logged_at).toBe('2026-12-05T07:50:00.000000Z');

    const both = await change({ duration_seconds: 60, completed_at: '2026-12-05T09:00:00Z' });
    expect(both.statusCode).toBe(400);
    const backwards = await change({ completed_at: '2026-12-05T07:00:00Z' });
    expect(backwards.json().code).toBe('ends_before_start');
    await change({ completed_at: null });
    expect((await change({ duration_seconds: 60 })).json().code).toBe('not_finished');
    // A workout still going on: what was logged was logged then.
    const open = (await change({ started_at: '2026-12-05T07:00:00Z' })).json();
    expect(open.exercises[0].sets[0].logged_at).toBe('2026-12-05T07:50:00.000000Z');
  });

  it('date a set added after the end within the workout, and one of a workout going on now', async () => {
    const user = await api.newUser();
    const times = { started_at: '2026-12-05T10:00:00Z', completed_at: '2026-12-05T11:00:00Z' };
    await post(user, '/v1/workouts', { id: 'done', ...times });
    const late = await post(user, '/v1/workouts/done/sets', { exercise_id: 'x', reps: 5 });
    expect(late.json().logged_at).toBe('2026-12-05T11:00:00.000000Z');
    await post(user, '/v1/workouts', { id: 'open', started_at: times.started_at });
    const now = await post(user, '/v1/workouts/open/sets', { exercise_id: 'x', reps: 5 });
    expect(now.json().logged_at > '2026-12-05T11:00:00.000000Z').toBe(true);
  });

  it('keep a note on the whole workout that other devices pull; blank takes it off', async () => {
    const user = await api.newUser();
    const phone = device(api, user);
    await post(user, '/v1/workouts', { id: 'w', started_at: '2026-12-05T10:00:00Z' });
    const noted = (
      await api.call(user, 'PATCH', '/v1/workouts/w', { note: '  Felt strong, add 2.5 kg  ' })
    ).json();
    expect(noted.note).toBe('Felt strong, add 2.5 kg');
    expect((await phone.pullAll()).workouts?.[0]?.data).toMatchObject({
      note: 'Felt strong, add 2.5 kg',
    });
    const kept = (await api.call(user, 'PATCH', '/v1/workouts/w', { name: 'Legs' })).json();
    expect(kept.note).toBe('Felt strong, add 2.5 kg');
    const cleared = (await api.call(user, 'PATCH', '/v1/workouts/w', { note: '  ' })).json();
    expect(cleared.note).toBeNull();
  });
});
