import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import { device } from '../../../testing/sync-client.js';
import type { LiveExercise, LiveWorkout } from './live.schemas.js';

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
  slots: [
    {
      id: 's1',
      exercise: BENCH,
      warmups: [{ reps: '10' }],
      sets: [{ x: 3, reps: '6-8', rir: 1, rest: 120 }],
    },
    { id: 's2', exercise: SQUAT, sets: [{ x: 2, reps: '10' }] },
  ],
};

const get = async (user: string, id: string): Promise<LiveWorkout> => {
  const response = await api.call(user, 'GET', `/v1/workouts/${id}/sheet`);
  expect(response.statusCode, response.body).toBe(200);
  return response.json();
};

const send = (user: string, id: string, ...changes: object[]) =>
  api.call(user, 'POST', `/v1/workouts/${id}/sheet/changes`, { changes });

const change = async (user: string, id: string, ...changes: object[]): Promise<LiveWorkout> => {
  const response = await send(user, id, ...changes);
  expect(response.statusCode, response.body).toBe(200);
  return response.json();
};

/** `warmup0 working0✓ working1`: the sets of an exercise, the logged ones ticked. */
const lines = (exercise: LiveExercise | undefined) =>
  (exercise?.lines ?? [])
    .map((line) => `${line.type}${line.set_index}${line.logged === null ? '' : '✓'}`)
    .join(' ');

async function fromRoutine(): Promise<string> {
  const user = await api.newUser();
  await api.call(user, 'POST', '/v1/routines', routine);
  const started = await api.call(user, 'POST', '/v1/workouts', { id: 'w', routine_id: 'r' });
  expect(started.statusCode, started.body).toBe(201);
  return user;
}

const s1 = { exercise_id: BENCH, slot_id: 's1' };
const log = (index: number, values: object, place: object = s1) => ({
  kind: 'log_set',
  ...place,
  set_index: index,
  values,
});

describe('a workout in progress', () => {
  it('lays the plan out and logs sets at their places, once however often sent', async () => {
    const user = await fromRoutine();
    const sheet = await get(user, 'w');
    expect(sheet).toMatchObject({ name: 'Push', is_free: true, done_sets: 0, total_sets: 5 });
    expect(sheet.exercises.map((e) => [e.key, e.bar])).toEqual([
      [`s1/${BENCH}`, 'barbell'],
      [`s2/${SQUAT}`, 'barbell'],
    ]);
    expect(lines(sheet.exercises[0])).toBe('warmup0 working0 working1 working2');

    const second = log(1, { weight: 80, reps: 8, rir: 1 });
    const after = await change(user, 'w', second);
    expect(lines(after.exercises[0])).toBe('warmup0 working0 working1✓ working2');
    expect(after).toMatchObject({ done_sets: 1, total_sets: 5 });
    const again = await change(user, 'w', second);
    expect(again.exercises[0]?.lines[2]?.logged).toEqual(after.exercises[0]?.lines[2]?.logged);

    const edited = await change(user, 'w', log(1, { weight: 82.5, reps: 8, rir: 1 }));
    expect(edited.exercises[0]?.lines[2]?.logged).toMatchObject({
      weight: 82.5,
      logged_at: after.exercises[0]?.lines[2]?.logged?.logged_at,
      modified_at: expect.any(String),
    });
    const back = await change(user, 'w', { kind: 'unlog_set', ...s1, set_index: 1 });
    expect(lines(back.exercises[0])).toBe('warmup0 working0 working1 working2');
    const rows = await device(api, user).pullAll();
    expect(rows.workout_exercises?.filter((row) => !row.deleted)).toEqual([]);
  });

  it('dates a set sent later when it was done, never in the future', async () => {
    const user = await fromRoutine();
    const { started_at } = await get(user, 'w');
    const late = { ...log(0, { reps: 8 }), at: new Date(Date.parse(started_at) + 1).toISOString() };
    const ahead = { ...log(1, { reps: 8 }), at: '2030-01-01T00:00:00Z' };
    const sheet = await change(user, 'w', late, ahead);
    const [first, next] = sheet.exercises[0]!.lines.slice(1, 3).map(
      (line) => line.logged!.logged_at,
    );
    expect(Date.parse(first!) - Date.parse(started_at)).toBe(1);
    expect(next! < '2026-12-23').toBe(true);
  });

  it('adds and removes sets in the plan of a free workout only', async () => {
    const user = await fromRoutine();
    const added = await change(user, 'w', { kind: 'add_set', ...s1, set_index: 3 });
    expect(lines(added.exercises[0])).toBe('warmup0 working0 working1 working2 working3');
    expect(added.exercises[0]?.lines[4]).toMatchObject({ extra: false, planned: { rir: 1 } });

    await change(user, 'w', log(1, { weight: 80, reps: 8 }));
    const gone = { kind: 'remove_set', ...s1, set_index: 1 };
    const without = await change(user, 'w', gone, gone);
    expect(lines(without.exercises[0])).toBe('warmup0 working0 working2 working3');
    const short = await change(user, 'w', { ...gone, set_index: 3 }, { ...gone, set_index: 2 });
    expect(lines(short.exercises[0])).toBe('warmup0 working0');
    expect(short.exercises[0]?.removed_sets).toEqual({});
    const last = await send(user, 'w', { ...gone, set_index: 0 });
    expect([last.statusCode, last.json().code]).toEqual([409, 'last_set']);
    const kept = await api.call(user, 'GET', '/v1/routines/r');
    expect(kept.json().document.slots[0].sets).toEqual(routine.slots[0]?.sets);
  });

  it('skips, completes, adds, moves and removes exercises', async () => {
    const user = await fromRoutine();
    const skipped = await change(user, 'w', { kind: 'skip_exercise', ...s1, skipped: true });
    expect(skipped).toMatchObject({ total_sets: 2, exercises: [{ skipped: true }, {}] });
    const taken = await change(user, 'w', log(0, { weight: 60, reps: 8 }), {
      kind: 'complete_exercise',
      ...s1,
      completed: true,
    });
    expect(taken).toMatchObject({ done_sets: 1, total_sets: 3 });
    expect(taken.exercises[0]).toMatchObject({ skipped: false, completed_at: expect.any(String) });
    const open = await change(user, 'w', { kind: 'unlog_set', ...s1, set_index: 0 });
    expect(open.exercises[0]?.completed_at).toBeNull();

    const add = { kind: 'add_exercise', exercise_id: BENCH, slot_id: 'mine' };
    const more = await change(user, 'w', add, add);
    expect(more.exercises.map((e) => e.place)).toEqual(['s1', 's2', 'mine']);
    expect(lines(more.exercises[2])).toBe('working0 working1 working2');
    const moved = await change(user, 'w', {
      kind: 'order_exercises',
      places: ['mine', 's2', 's1'],
    });
    expect(moved.exercises.map((e) => e.place)).toEqual(['mine', 's2', 's1']);
    const left = await change(user, 'w', {
      kind: 'remove_exercise',
      exercise_id: SQUAT,
      slot_id: 's2',
    });
    expect(left.exercises.map((e) => e.place)).toEqual(['mine', 's1']);
    const unknown = await send(user, 'w', { kind: 'add_exercise', exercise_id: 'nope' });
    expect(unknown.statusCode).toBe(404);
  });

  it('shows the workout in the history in the order it was trained', async () => {
    const user = await fromRoutine();
    const squat = { exercise_id: SQUAT, slot_id: 's2' };
    const names = async () => {
      const detail = await api.call(user, 'GET', '/v1/workouts/w');
      const { exercises } = detail.json<{ exercises: { exercise_id: string }[] }>();
      return exercises.map((exercise) => exercise.exercise_id);
    };
    await change(user, 'w', log(0, { reps: 10 }, squat), log(0, { reps: 8 }));
    expect(await names()).toEqual([BENCH, SQUAT]);
    await change(user, 'w', { kind: 'order_exercises', places: ['s2', 's1'] });
    expect(await names()).toEqual([SQUAT, BENCH]);
  });

  it('goes on with a paused workout when a set is logged, and keeps the rest taken', async () => {
    const user = await fromRoutine();
    await api.call(user, 'POST', '/v1/workouts/w/pause');
    const logged = await change(user, 'w', log(0, { reps: 8 }), {
      kind: 'rest_taken',
      ...s1,
      set_index: 0,
      seconds: 95,
    });
    expect(logged.paused_at).toBeNull();
    expect(logged.exercises[0]?.lines[1]?.logged).toMatchObject({
      rest_seconds_actual: 95,
      modified_at: null,
    });
    const warmup = await send(user, 'w', { ...log(0, { reps: 5, rir: 2 }), type: 'warmup' });
    expect(warmup.json().code).toBe('rir_on_warmup');
  });
});
