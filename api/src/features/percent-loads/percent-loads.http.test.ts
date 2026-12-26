import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device, exerciseRow, setRow, T, workoutRow } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

const SQUAT = 'lib.squat';

/** A lifter with a barbell exercise and a finished workout of 100 kg × 5 (116.67 kg by Epley). */
async function lifter(): Promise<string> {
  const user = await api.newUser();
  const lift = (id: string, name: string, equipment: string[]) => ({
    id,
    updated_at: T(0),
    data: { name, primary_muscles: ['Quads'], equipment, source: 'own', created_at: T(0) },
  });
  await device(api, user).push({
    exercises: [
      lift(SQUAT, 'Back Squat', ['barbell']),
      lift('own.pause', 'Pause Squat', ['barbell']),
      lift('own.pull', 'Pull-up', ['pull-up-bar']),
    ],
    workouts: [workoutRow('w1', 1, { completed_at: T(40) })],
    workout_exercises: [exerciseRow('e1', 'w1', 2)],
    logged_sets: [setRow('s1', 'e1', 3)],
  });
  return user;
}

const slot = (over: Record<string, unknown> = {}) => ({
  id: 'a',
  exercise: SQUAT,
  sets: [{ x: 3, reps: '5', percent: '75' }],
  ...over,
});

const loadOf = (exercise_id: string, max_of: string, loads: [string, number, number][]) => ({
  exercise_id,
  max_of,
  one_rep_max_kg: 116.67,
  loads: loads.map(([percent, from_kg, to_kg]) => ({ percent, from_kg, to_kg })),
});

describe('planned percentages through REST', () => {
  it('come back with the weights they ask for', async () => {
    const user = await lifter();
    const made = await api.call(user, 'POST', '/v1/routines', {
      name: 'Heavy',
      slots: [
        slot({ warmups: [{ reps: '5', percent: '50' }] }),
        slot({ id: 'b', exercise: 'own.pause', percentOf: SQUAT, sets: [{ percent: '70-80' }] }),
      ],
    });
    expect(made.statusCode, made.body).toBe(201);
    const loads = [
      loadOf(SQUAT, SQUAT, [
        ['50', 57.5, 57.5],
        ['75', 87.5, 87.5],
      ]),
      loadOf('own.pause', SQUAT, [['70-80', 80, 92.5]]),
    ];
    expect(made.json().percent_loads).toEqual(loads);
    expect(made.json().document).not.toHaveProperty('percent_loads');
    const { id } = made.json();
    const read = await api.call(user, 'GET', `/v1/routines/${id}`);
    expect(read.json().percent_loads).toEqual(loads);
    const [listed] = (await api.call(user, 'GET', '/v1/routines')).json().routines;
    expect(listed.percent_loads).toEqual(loads);
  });

  it('say so where no weight can be told, and are left out of a plan without them', async () => {
    const user = await lifter();
    const plain = await api.call(user, 'POST', '/v1/routines', {
      name: 'Plain',
      slots: [slot({ sets: [{ reps: '5' }] })],
    });
    expect(plain.json()).not.toHaveProperty('percent_loads');
    const unknown = await api.call(user, 'POST', '/v1/routines', {
      name: 'Unknown',
      slots: [slot({ exercise: 'lib.0025' }), slot({ exercise: 'own.pull', percentOf: SQUAT })],
    });
    expect(unknown.json().percent_loads).toMatchObject([
      { exercise_id: 'lib.0025', one_rep_max_kg: null, loads: [] },
      { exercise_id: 'own.pull', max_of: SQUAT, one_rep_max_kg: 116.67, loads: [] },
    ]);
  });

  it('go by the gym and the step the lifter set', async () => {
    const user = await lifter();
    await device(api, user).push({
      gyms: [
        {
          id: 'home',
          updated_at: T(5),
          data: {
            name: 'Home',
            position: 0,
            equipment: ['barbell', 'weight-plates'],
            weights: { plates: { bar: 15, plates: [20, 10] } },
            created_at: T(5),
          },
        },
      ],
    });
    const routine = { name: 'Heavy', slots: [slot()] };
    const { id } = (await api.call(user, 'POST', '/v1/routines', routine)).json();
    const kilograms = async (changes: Record<string, unknown>) => {
      await api.call(user, 'PATCH', '/v1/settings', { changes });
      const read = await api.call(user, 'GET', `/v1/routines/${id}`);
      return read.json().percent_loads[0].loads[0].from_kg;
    };
    expect(await kilograms({ suggestedWeightStep: 'whole' })).toBe(87);
    expect(await kilograms({ suggestedWeightStep: null, activeGym: 'home' })).toBe(75);
  });

  it('are refused when nobody could read them', async () => {
    const user = await lifter();
    const refused = async (over: Record<string, unknown>) => {
      const answer = await api.call(user, 'POST', '/v1/routines', {
        name: 'Heavy',
        slots: [slot(over)],
      });
      return [answer.statusCode, JSON.stringify(answer.json()).includes('slots')];
    };
    for (const percent of ['heavy', '80-75', '0', '75 %', 75])
      expect(await refused({ sets: [{ percent }] }), String(percent)).toEqual([400, true]);
    expect(await refused({ warmups: [{ percent: '' }] })).toEqual([400, true]);
    expect(await refused({ extensions: [{ type: 'drop', percent: 'x' }] })).toEqual([400, true]);
    expect(await refused({ percentOf: '' })).toEqual([400, true]);
    const document = {
      ...{ id: 'p', name: 'Waves', days: [{ id: 'd', name: 'Day', slots: [slot()] }] },
      weeks: [{}, { patches: { a: { sets: [{ percent: 'more' }] } } }],
    };
    const program = await api.call(user, 'POST', '/v1/programs', { document });
    expect(program.statusCode).toBe(400);
    expect(program.body).toContain('75-80');
  });
});

describe('another exercise in a slot', () => {
  it('counts from its own maximum again, in a routine and in a program', async () => {
    const user = await lifter();
    const pause = slot({ exercise: 'own.pause', percentOf: SQUAT });
    const swapped = { ...pause, exercise: 'own.front' };
    const made = await api.call(user, 'POST', '/v1/routines', { name: 'A', slots: [pause] });
    const path = `/v1/routines/${made.json().id as string}`;
    const routine = await api.call(user, 'PATCH', path, { slots: [swapped] });
    expect(routine.json().document.slots).toEqual([slot({ exercise: 'own.front' })]);

    const document = (slots: unknown[]) => ({
      ...{ id: 'p', name: 'Waves', days: [{ id: 'd', name: 'Day', slots }] },
    });
    await api.call(user, 'POST', '/v1/programs', { document: document([pause]) });
    const kept = await api.call(user, 'PATCH', '/v1/programs/p', { document: document([pause]) });
    expect(kept.json().document.days[0].slots[0].percentOf).toBe(SQUAT);
    expect(kept.json().percent_loads).toEqual([loadOf('own.pause', SQUAT, [['75', 87.5, 87.5]])]);
    const changed = { document: document([swapped]) };
    const program = await api.call(user, 'PATCH', '/v1/programs/p', changed);
    expect(program.json().document.days[0].slots[0]).not.toHaveProperty('percentOf');
  });
});

describe('percentages in synced plans', () => {
  it('are kept as the device sent them, with where a copy came from', async () => {
    const user = await lifter();
    const document = {
      ...{ id: 'r1', name: 'Heavy', origin: 'ready-made/day-1' },
      slots: [slot({ percentOf: 'own.gone', sets: [{ percent: 'about 75' }, { percent: '80' }] })],
    };
    const row = { name: 'Heavy', document, sort_order: 0, created_at: T(9), edited_at: T(9) };
    const answer = await device(api, user).push({
      routines: [{ id: 'r1', updated_at: T(9), data: row }],
    });
    expect(answer).toMatchObject({ applied: 1, rejected: [] });
    const read = await api.call(user, 'GET', '/v1/routines/r1');
    expect(read.json().document).toEqual(document);
    expect(read.json().percent_loads).toMatchObject([{ max_of: 'own.gone', loads: [] }]);
    const renamed = await api.call(user, 'PATCH', '/v1/routines/r1', { name: 'Heavier' });
    expect(renamed.json().document.origin).toBe('ready-made/day-1');
  });
});

describe('the plan of the day', () => {
  it('has the weights of its percentages', async () => {
    const user = await lifter();
    const day = { id: 'd', name: 'Day', slots: [slot()] };
    await api.call(user, 'POST', '/v1/programs', {
      document: { id: 'p', name: 'Waves', days: [day] },
    });
    await device(api, user).push({
      program_runs: [
        { id: 'p', updated_at: T(9), data: { cycle: 1, is_active: true, started_at: T(9) } },
      ],
    });
    const today = await api.call(user, 'GET', '/v1/plan/today?day=2026-12-06');
    expect(today.statusCode, today.body).toBe(200);
    expect(today.json().program.percent_loads).toEqual([
      loadOf(SQUAT, SQUAT, [['75', 87.5, 87.5]]),
    ]);
  });
});

describe('the loads of a one-rep max through REST', () => {
  it('are what the gym, the plates and the step allow', async () => {
    const user = await lifter();
    const tableOf = async () => {
      const answer = await api.call(user, 'GET', `/v1/exercises/${SQUAT}/loads?one_rep_max=114`);
      return answer.json().loads.map((load: { weight: number }) => load.weight);
    };
    expect((await tableOf()).slice(0, 4)).toEqual([115, 107.5, 102.5, 100]);
    await device(api, user).push({
      gyms: [
        {
          id: 'home',
          updated_at: T(5),
          data: {
            name: 'Home',
            position: 0,
            equipment: ['barbell', 'weight-plates'],
            weights: { plates: { bar: 15, plates: [20, 10] } },
            created_at: T(5),
          },
        },
      ],
    });
    await api.call(user, 'PATCH', '/v1/settings', { changes: { activeGym: 'home' } });
    expect((await tableOf()).slice(0, 4)).toEqual([115, 115, 95, 95]);
  });

  it('are not told for an exercise that is not there, nor without a max', async () => {
    const user = await lifter();
    const none = await api.call(user, 'GET', '/v1/exercises/nothing/loads?one_rep_max=100');
    expect(none.statusCode).toBe(404);
    const zero = await api.call(user, 'GET', `/v1/exercises/${SQUAT}/loads?one_rep_max=0`);
    expect(zero.statusCode).toBe(400);
  });
});
