import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import type { AdaptedDayJson } from './program-day.schemas.js';

interface LiveSheet {
  name: string | null;
  program_name: string | null;
  is_free: boolean;
  exercises: { slot_id: string | null; exercise_id: string; swapped: boolean }[];
}

let api: TestApi;
let at = Date.parse('2026-12-09T08:00:00Z');

beforeAll(async () => {
  api = await startTestApi({ now: () => new Date(at++) });
});
afterAll(() => api.close());

type Method = 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE';
async function call<T>(user: string, method: Method, url: string, body?: unknown, status = 200) {
  const response = await api.call(user, method, url, body);
  expect(response.statusCode, response.body).toBe(status);
  return (response.body === '' ? null : response.json()) as T;
}

const own = (id: string, name: string, equipment: string[]) => ({
  ...{ id, name, equipment, primary_muscles: ['Chest'] },
});
const slot = (id: string, exercise: string, over: object = {}) => ({
  ...{ id, exercise, sets: [{ x: 3, reps: '8-10' }], ...over },
});
const program = {
  ...{ id: 'p', name: 'Split', weeks: [{}, {}] },
  days: [
    {
      ...{ id: 'd1', name: 'Day 1: Push' },
      slots: [
        slot('a', 'bar-press', { subs: ['db-press'] }),
        slot('b', 'push-up'),
        slot('c', 'cable-fly'),
      ],
    },
    { id: 'd2', name: 'Day 2: Light', slots: [slot('d', 'push-up')] },
  ],
};

/** A lifter up to the first day of a program, at a gym with dumbbells and a bench. */
async function lifter(): Promise<string> {
  const user = await api.newUser();
  const exercises = [
    own('bar-press', 'Bench Press', ['barbell']),
    own('db-press', 'Dumbbell Press', ['dumbbell']),
    own('push-up', 'Push-Up', []),
    own('cable-fly', 'Cable Fly', ['cable']),
  ];
  for (const exercise of exercises) await call(user, 'POST', '/v1/exercises', exercise, 201);
  await call(user, 'POST', '/v1/programs', { document: program }, 201);
  await call(user, 'POST', '/v1/program-runs', { program_id: 'p', start_day: '2026-12-07' });
  await call(user, 'POST', '/v1/gyms', { name: 'Hotel', equipment: ['dumbbell'] }, 201);
  return user;
}

const PATH = '/v1/smart-workout/program-day';
const offer = async (user: string, query = '') =>
  (await call<{ offer: AdaptedDayJson | null }>(user, 'GET', `${PATH}${query}`)).offer;
const madeOf = (day: AdaptedDayJson) =>
  day.swaps.flatMap(({ slot_id, to }) =>
    to === null ? [] : [{ slot_id, exercise_id: to.exercise_id }],
  );
const start = async (user: string, body: object) =>
  (await call<{ workout_id: string }>(user, 'POST', `${PATH}/start`, body, 201)).workout_id;

const sheet = (user: string, id: string) =>
  call<LiveSheet>(user, 'GET', `/v1/workouts/${encodeURIComponent(id)}/sheet`);

describe('a program day at another gym', () => {
  it('says what the gym cannot do, what stands in and what is missing', async () => {
    const user = await lifter();
    const day = (await offer(user))!;
    expect(day).toMatchObject({
      ...{ program_name: 'Split', week_number: 1, day_id: 'd1', day_name: 'Day 1: Push' },
      ...{ is_paused: false, gym: { name: 'Hotel' }, exercise_count: 3 },
    });
    expect(day.swaps.map(({ slot_id, from }) => [slot_id, from.name])).toEqual([
      ['a', 'Bench Press'],
      ['c', 'Cable Fly'],
    ]);
    // The plan's own alternative comes first.
    expect(day.swaps[0]!.to?.exercise_id).toBe('db-press');
    expect(day.swaps[0]!.missing).toContain('barbell');
    expect(day.swaps[1]!.to?.exercise_id).not.toBe('db-press');
  });

  it('offers nothing where the gym can do the day, or without a gym or a program', async () => {
    const user = await lifter();
    expect(await offer(user, '?week_number=1&day_id=d2')).toBeNull();
    const { gyms } = await call<{ gyms: { id: string }[] }>(user, 'GET', '/v1/gyms');
    const all = ['dumbbell', 'barbell', 'bench', 'bench-press-station', 'dual-cable'];
    await call(user, 'PATCH', `/v1/gyms/${gyms[0]!.id}`, { equipment: all });
    expect(await offer(user)).toBeNull();
    expect(await offer(await api.newUser())).toBeNull();
    await call(user, 'GET', `${PATH}?day_id=d1`, undefined, 400);
  });

  it('starts as that day of the program, with the swaps in this workout only', async () => {
    const user = await lifter();
    const swaps = madeOf((await offer(user))!);
    const id = await start(user, { id: 'w1', swaps });
    expect(await start(user, { id: 'w1', swaps })).toBe(id);
    const workout = await sheet(user, id);
    expect(workout).toMatchObject({ program_name: 'Split', is_free: false });
    expect(workout.exercises.map(({ slot_id, swapped }) => [slot_id, swapped])).toEqual([
      ...([
        ['a', true],
        ['b', false],
        ['c', true],
      ] as const),
    ]);
    expect(workout.exercises[0]!.exercise_id).toBe('db-press');
    const { document } = await call<{ document: typeof program }>(user, 'GET', '/v1/programs/p');
    expect(document.days[0]!.slots.map(({ exercise }) => exercise)).toEqual([
      ...['bar-press', 'push-up', 'cable-fly'],
    ]);
    // Asked again under another id, the day already open is gone on with.
    expect(await start(user, { swaps })).toBe(id);
  });

  it('is a workout of its own while the program is paused', async () => {
    const user = await lifter();
    await call(user, 'PATCH', '/v1/program-runs/p', { paused: true });
    expect(await offer(user, '?week_number=1&day_id=d2')).toMatchObject({
      ...{ is_paused: true, swaps: [] },
    });
    const day = (await offer(user))!;
    const id = await start(user, { swaps: madeOf(day) });
    const workout = await sheet(user, id);
    expect(workout).toMatchObject({ name: 'Day 1: Push', is_free: true });
    expect(workout.exercises[0]).toMatchObject({ exercise_id: 'db-press', swapped: false });
    expect(await offer(user)).toMatchObject({ day_id: 'd1' });
  });

  it('takes only slots of the day and exercises the lifter has', async () => {
    const user = await lifter();
    const post = (body: object, status: number) =>
      call(user, 'POST', `${PATH}/start`, body, status);
    await post({ swaps: [{ slot_id: 'nope', exercise_id: 'db-press' }] }, 404);
    await post({ swaps: [{ slot_id: 'a', exercise_id: 'nope' }] }, 404);
    await post({ week_number: 9, day_id: 'd1', swaps: [] }, 409);
    await call(await api.newUser(), 'POST', `${PATH}/start`, { swaps: [] }, 409);
  });
});
