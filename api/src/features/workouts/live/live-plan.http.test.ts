import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../../testing/coaching-client.js';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import { device } from '../../../testing/sync-client.js';
import type { ExerciseAlternatives } from './alternatives.schemas.js';
import type { LiveWorkout } from './live.schemas.js';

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
  name: 'Strong',
  days: [
    {
      id: 'd1',
      name: 'Upper',
      slots: [
        { id: 'a', exercise: BENCH, note: 'Pause', subs: [DUMBBELLS], sets: [{ x: 2, reps: '5' }] },
      ],
    },
  ],
  weeks: [{}, { patches: { a: { sets: [{ x: 4, reps: '3' }] } } }],
};
const routine = {
  id: 'r',
  name: 'Legs',
  slots: [{ id: 's', exercise: SQUAT, sets: [{ x: 3, reps: '8', rest: 120 }] }],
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

async function lifter(): Promise<string> {
  const user = await api.newUser();
  await post(user, '/v1/routines', routine);
  await post(user, '/v1/programs', { document: program });
  await post(user, '/v1/program-runs', { program_id: 'p', start_day: '2026-12-14' });
  return user;
}

const swap = { kind: 'swap_exercise', exercise_id: BENCH, slot_id: 'a', to: DUMBBELLS };
const slotsOf = (workout: LiveWorkout) =>
  workout.exercises.map((e) => [e.exercise_id, e.swapped, e.lines.length]);

describe('another exercise in a slot', () => {
  it('is for this workout, or for later ones too, and sent twice it changes nothing', async () => {
    const user = await lifter();
    await post(user, '/v1/workouts', { id: 'w', program_day: true });
    expect(slotsOf(await change(user, 'w', swap))).toEqual([[DUMBBELLS, true, 2]]);
    const lasting = { ...swap, lasting: true };
    expect(slotsOf(await change(user, 'w', lasting, lasting))).toEqual([[DUMBBELLS, false, 2]]);
    const { slot_changes } = await device(api, user).pullAll();
    expect(slot_changes).toHaveLength(1);
    const next = await get<LiveWorkout>(user, '/v1/workouts/w/sheet');
    expect(next.exercises[0]).toMatchObject({ lasting: 'program' });
    expect(next.exercises[0]?.slot?.['note']).toBeUndefined();
  });

  it('is asked only for the sets still to do, today', async () => {
    const user = await lifter();
    await post(user, '/v1/workouts', { id: 'w', program_day: true });
    const set = { kind: 'log_set', exercise_id: BENCH, slot_id: 'a', type: 'working' };
    await change(user, 'w', { ...set, set_index: 0, values: { weight: 100, reps: 5 } });
    const today = await change(user, 'w', { ...swap, lasting: true });
    expect(today.exercises.map((e) => [e.exercise_id, e.lines.map((l) => l.set_index)])).toEqual([
      [DUMBBELLS, [1]],
      [BENCH, [0]],
    ]);
    // A client that still shows them all may log the first one: it is not lost.
    const first = { ...set, exercise_id: DUMBBELLS, set_index: 0 };
    const more = await change(user, 'w', { ...first, values: { weight: 30, reps: 5 } });
    expect(more.exercises[0]?.lines.map((l) => [l.set_index, l.logged?.reps])).toEqual([
      [0, 5],
      [1, undefined],
    ]);
  });

  it('is the plan again when it is the exercise of the program', async () => {
    const user = await lifter();
    await post(user, '/v1/workouts', { id: 'w', program_day: true });
    const back = { ...swap, exercise_id: DUMBBELLS, to: BENCH, lasting: true };
    const workout = await change(user, 'w', { ...swap, lasting: true }, back);
    expect(workout.exercises[0]).toMatchObject({
      exercise_id: BENCH,
      slot: { note: 'Pause' },
      swapped: false,
    });
  });

  it('refuses an exercise nobody knows and one outside the plan', async () => {
    const user = await lifter();
    await post(user, '/v1/workouts', { id: 'w', program_day: true });
    const send = (body: object) =>
      api.call(user, 'POST', '/v1/workouts/w/sheet/changes', { changes: [body] });
    expect((await send({ ...swap, to: 'nobody' })).statusCode).toBe(404);
    expect((await send({ ...swap, slot_id: 'z' })).statusCode).toBe(404);
  });
});

describe('other sets of a slot', () => {
  const edit = (slot: object, lasting: boolean) => ({
    ...{ kind: 'edit_slot', exercise_id: BENCH, slot_id: 'a', lasting },
    slot: { id: 'a', exercise: BENCH, note: 'Pause', subs: [DUMBBELLS], ...slot },
  });

  it('go into the program as edits each week lays over its own sets', async () => {
    const user = await lifter();
    await post(user, '/v1/workouts', { id: 'w', program_day: true });
    const more = edit({ sets: [{ x: 3, reps: '5' }] }, true);
    const today = await change(user, 'w', more, more);
    expect(today.exercises[0]?.lines).toHaveLength(3);
    const rows = await device(api, user).pullAll();
    expect(rows.slot_changes).toHaveLength(1);
    expect(rows.workouts?.[0]?.data).toMatchObject({ slot_patches: null });
    const later = await post(user, '/v1/workouts', { week_number: 2, day_id: 'd1' });
    const sheet = await get<LiveWorkout>(user, `/v1/workouts/${later.id}/sheet`);
    expect(sheet.exercises[0]?.lines.map((line) => line.planned?.reps)).toEqual(Array(5).fill('3'));
  });

  it('stay with the workout otherwise', async () => {
    const user = await lifter();
    await post(user, '/v1/workouts', { id: 'w', program_day: true });
    await change(user, 'w', edit({ sets: [{ reps: '5' }] }, false));
    const rows = await device(api, user).pullAll();
    expect(rows.slot_changes ?? []).toEqual([]);
    expect(rows.workouts?.[0]?.data).toMatchObject({
      slot_patches: { a: { sets: [{ reps: '5' }] } },
    });
  });

  it('go into the routine only while it still has the slot', async () => {
    const user = await lifter();
    await post(user, '/v1/workouts', { id: 'w', routine_id: 'r' });
    const [squat] = (await get<LiveWorkout>(user, '/v1/workouts/w/sheet')).exercises;
    expect(squat?.lasting).toBe('routine');
    await api.call(user, 'PATCH', '/v1/routines/r', { slots: [{ id: 'x', exercise: BENCH }] });
    const other = await get<LiveWorkout>(user, '/v1/workouts/w/sheet');
    expect(other.exercises[0]?.lasting).toBeNull();
  });
});

describe('while a coach manages the plan', () => {
  it('a change made while training stays with the workout', async () => {
    const coaching = coachingClient(() => api);
    const { coach, client } = await coaching.linkedPair();
    const given = await coaching.as(coach, 'POST', '/v1/routines', routine, client);
    expect(given.statusCode, given.body).toBe(201);
    await post(client, '/v1/workouts', { id: 'w', routine_id: 'r' });
    const edited = { ...routine.slots[0], sets: [{ reps: '5' }] };
    const place = { exercise_id: SQUAT, slot_id: 's' };
    const workout = await change(
      client,
      'w',
      { kind: 'edit_slot', ...place, slot: edited, lasting: true },
      { kind: 'swap_exercise', ...place, to: BENCH, lasting: true },
    );
    expect(slotsOf(workout)).toEqual([[BENCH, false, 1]]);
    expect(workout.exercises[0]?.lasting).toBeNull();
    const [kept] = (await device(api, client).pullAll()).routines ?? [];
    expect(kept?.data).toMatchObject({ document: { slots: routine.slots } });
  });
});

describe('what an exercise can be swapped for', () => {
  const of = (user: string, slot = 'a') =>
    get<ExerciseAlternatives>(user, `/v1/workouts/w/alternatives?slot_id=${slot}`);

  it('is what the plan names, then the same muscle in the gym of today', async () => {
    const user = await lifter();
    await post(user, '/v1/workouts', { id: 'w', program_day: true });
    const anywhere = await of(user);
    expect(anywhere).toMatchObject({ gym: null, original_exercise_id: BENCH });
    expect(anywhere.planned.map((e) => e.exercise_id)).toEqual([DUMBBELLS]);
    expect(anywhere.suggested).toHaveLength(4);
    const updated_at = '2026-12-22T09:00:00.000000Z';
    const home = { name: 'Home', equipment: ['dumbbell', 'adjustable-bench'], position: 0 };
    await device(api, user).push({
      gyms: [{ id: 'g', updated_at, data: { ...home, note: null, weights: null } }],
      settings: [{ id: 'activeGym', updated_at, data: { value: 'g' } }],
    });
    const atHome = await of(user);
    expect(atHome.gym).toEqual({ id: 'g', name: 'Home' });
    expect(atHome.current?.missing).toEqual(['barbell', 'bench-press-station']);
    expect(atHome.suggested).toHaveLength(6);
    expect(atHome.suggested.every((e) => e.missing.length === 0)).toBe(true);
    await device(api, user).push({
      settings: [
        {
          ...{ id: 'gymForToday', updated_at },
          data: { value: { day: '2026-12-22', travel: 'bodyweight', name: 'Just me' } },
        },
      ],
    });
    expect((await of(user)).gym).toEqual({ id: 'travel-bodyweight', name: 'Just me' });
  });

  it('has the way back to the exercise of the program first', async () => {
    const user = await lifter();
    await post(user, '/v1/workouts', { id: 'w', program_day: true });
    await change(user, 'w', { ...swap, lasting: true });
    const { current, planned } = await of(user);
    expect(current?.exercise_id).toBe(DUMBBELLS);
    expect(planned.map((e) => e.exercise_id)).toEqual([BENCH]);
    expect((await api.call(user, 'GET', '/v1/workouts/w/alternatives?slot_id=z')).statusCode).toBe(
      404,
    );
  });
});
