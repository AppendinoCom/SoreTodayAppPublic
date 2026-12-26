import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { rowsToBackup } from '../../engine/backup/rows-to-backup.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

describe('routine writes', () => {
  it('keep the effort choice of a routine, and null gives it back to the setting', async () => {
    const user = await api.newUser();
    const made = await api.call(user, 'POST', '/v1/routines', { name: 'Arms', effort: 'off' });
    expect(made.json().document).toMatchObject({ name: 'Arms', effort: 'off' });
    const path = `/v1/routines/${made.json().id as string}`;
    const renamed = await api.call(user, 'PATCH', path, { name: 'Arms 2' });
    expect(renamed.json().document.effort).toBe('off');
    const on = await api.call(user, 'PATCH', path, { effort: 'on' });
    expect(on.json().document.effort).toBe('on');
    const back = await api.call(user, 'PATCH', path, { effort: null });
    expect(back.json().document).not.toHaveProperty('effort');
    expect((await api.call(user, 'PATCH', path, { effort: 'rpe' })).statusCode).toBe(400);
  });

  it('keep where a copy came from, also once it is changed', async () => {
    const user = await api.newUser();
    const body = { name: 'Push (copy)', origin: 'muscle-ladder-push' };
    const made = await api.call(user, 'POST', '/v1/routines', body);
    expect(made.json().document.origin).toBe('muscle-ladder-push');
    const path = `/v1/routines/${made.json().id as string}`;
    const renamed = await api.call(user, 'PATCH', path, { name: 'My push' });
    expect(renamed.json().document).toMatchObject({
      name: 'My push',
      origin: 'muscle-ladder-push',
    });
    const own = await api.call(user, 'POST', '/v1/routines', { name: 'Mine' });
    expect(own.json().document).not.toHaveProperty('origin');
  });

  it('create, change and delete a routine with its progression rule', async () => {
    const user = await api.newUser();
    const created = await api.call(user, 'POST', '/v1/routines', {
      name: 'Pull',
      progression: 'linear',
      slots: [{ exercise: 'lib.0002', sets: [{ x: 3, reps: '8-10', rir: 2 }], note: 'slow' }],
    });
    expect(created.statusCode).toBe(201);
    const routine = created.json();
    expect(routine.document).toMatchObject({ id: routine.id, name: 'Pull', progression: 'linear' });
    const noted = await api.call(user, 'PATCH', `/v1/routines/${routine.id}`, {
      note: ' Pull to the hip ',
    });
    expect(noted.json().document.note).toBe('Pull to the hip');
    const unnoted = await api.call(user, 'PATCH', `/v1/routines/${routine.id}`, { note: null });
    expect(unnoted.json().document).not.toHaveProperty('note');
    expect(routine.document.slots[0]).toMatchObject({ exercise: 'lib.0002', note: 'slow' });
    expect(typeof routine.document.slots[0].id).toBe('string');
    const second = (
      await api.call(user, 'POST', '/v1/routines', { id: 'r2', name: 'Legs' })
    ).json();
    expect([routine.sort_order, second.sort_order]).toEqual([0, 1]);
    expect(second.document).toEqual({ id: 'r2', name: 'Legs' });

    const changed = (
      await api.call(user, 'PATCH', `/v1/routines/${routine.id}`, {
        name: 'Pull B',
        progression: null,
        slots: [],
      })
    ).json();
    expect(changed.document).toEqual({ id: routine.id, name: 'Pull B' });
    expect(changed.edited_at > routine.edited_at).toBe(true);
    const moved = (await api.call(user, 'PATCH', '/v1/routines/r2', { sort_order: 0 })).json();
    expect(moved.edited_at).toBe(second.edited_at);

    const backup = rowsToBackup(await device(api, user).pullAll(), '2026-12-06T00:00:00Z');
    expect(backup.routines.map((r) => r.routine.name).sort()).toEqual(['Legs', 'Pull B']);

    expect((await api.call(user, 'DELETE', '/v1/routines/r2')).statusCode).toBe(204);
    expect((await api.call(user, 'DELETE', '/v1/routines/r2')).statusCode).toBe(404);
    expect((await api.call(user, 'PATCH', '/v1/routines/r2', { name: 'x' })).statusCode).toBe(404);
    expect((await api.call(user, 'GET', '/v1/routines')).json().routines).toHaveLength(1);
  });

  it('keeps a slot logged on a list of values, and refuses a malformed one', async () => {
    const user = await api.newUser();
    const choices = {
      laterIs: 'easier',
      values: [
        { label: 'Green', color: '#3E9B4F' },
        { label: 'Blue', color: '#3C6FD1', aka: ['blue band'] },
      ],
    };
    const created = await api.call(user, 'POST', '/v1/routines', {
      name: 'Pull',
      slots: [{ exercise: 'lib.0002', input: 'choice', choices, sets: [{ x: 3, reps: '6-10' }] }],
    });
    expect(created.statusCode).toBe(201);
    expect(created.json().document.slots[0]).toMatchObject({ input: 'choice', choices });
    const malformed = await api.call(user, 'POST', '/v1/routines', {
      name: 'Pull',
      slots: [{ exercise: 'lib.0002', input: 'choice', choices: { values: [{ label: '' }] } }],
    });
    expect(malformed.statusCode).toBe(400);
  });

  it("keeps a slot that picks from the gym's bands, with its role and target", async () => {
    const user = await api.newUser();
    const choices = { source: 'gymBands', band: 'assistance', target: 'Red', values: [] };
    const created = await api.call(user, 'POST', '/v1/routines', {
      name: 'Pull',
      slots: [{ exercise: 'lib.0970', input: 'choice', choices, sets: [{ x: 3, reps: '6-8' }] }],
    });
    expect(created.statusCode).toBe(201);
    expect(created.json().document.slots[0]).toMatchObject({ input: 'choice', choices });
    const unknownRole = await api.call(user, 'POST', '/v1/routines', {
      name: 'Pull',
      slots: [
        {
          exercise: 'lib.0970',
          input: 'choice',
          choices: { source: 'gymBands', band: 'helps', values: [] },
        },
      ],
    });
    expect(unknownRole.statusCode).toBe(400);
  });

  it('keeps a progression rule given as none out of the document', async () => {
    const user = await api.newUser();
    const routine = (
      await api.call(user, 'POST', '/v1/routines', { name: 'X', progression: 'none' })
    ).json();
    expect(routine.document).toEqual({ id: routine.id, name: 'X' });
  });
});

describe('where a routine is and when it was trained', () => {
  it('goes last when it is moved to another folder, unless told where', async () => {
    const user = await api.newUser();
    await api.call(user, 'POST', '/v1/routine-folders', { id: 'f', name: 'Push' });
    for (const id of ['a', 'b', 'c'])
      await api.call(user, 'POST', '/v1/routines', { id, name: id });
    const move = async (id: string, change: object) =>
      (await api.call(user, 'PATCH', `/v1/routines/${id}`, change)).json().sort_order;
    expect(await move('a', { folder_id: 'f' })).toBe(3);
    expect(await move('a', { folder_id: 'f', name: 'A' })).toBe(3);
    expect(await move('b', { folder_id: 'f', sort_order: 0 })).toBe(0);
  });

  it('says when a workout was last started from it', async () => {
    const user = await api.newUser();
    for (const id of ['a', 'b']) await api.call(user, 'POST', '/v1/routines', { id, name: id });
    const workout = (id: string, day: string) => ({
      id,
      updated_at: `${day}T19:00:00.000000Z`,
      data: { started_at: `${day}T18:00:00.000000Z`, completed_at: null, routine_id: 'a' },
    });
    await device(api, user).push({
      workouts: [workout('w1', '2026-12-01'), workout('w2', '2026-12-04')],
    });
    const trained = async () =>
      (await api.call(user, 'GET', '/v1/routines'))
        .json()
        .routines.map((r: { last_trained_at: string | null }) => r.last_trained_at);
    expect(await trained()).toEqual(['2026-12-04T18:00:00.000000Z', null]);
    await api.call(user, 'DELETE', '/v1/workouts/w2');
    expect(await trained()).toEqual(['2026-12-01T18:00:00.000000Z', null]);
  });
});

describe('body weight', () => {
  it('logs one weigh-in a day, lists them latest first and deletes them', async () => {
    const user = await api.newUser();
    const first = await api.call(user, 'POST', '/v1/body-weights', {
      day: '2026-12-01',
      kilograms: 82.4,
    });
    expect(first.statusCode).toBe(201);
    const replaced = await api.call(user, 'POST', '/v1/body-weights', {
      day: '2026-12-01',
      kilograms: 82.1,
    });
    expect(replaced.statusCode).toBe(200);
    expect(replaced.json()).toMatchObject({ id: first.json().id, kilograms: 82.1 });
    await api.call(user, 'POST', '/v1/body-weights', { day: '2026-12-04', kilograms: 81.9 });
    const list = (await api.call(user, 'GET', '/v1/body-weights')).json().weigh_ins;
    expect(list.map((w: { day: string }) => w.day)).toEqual(['2026-12-04', '2026-12-01']);
    const ranged = (
      await api.call(user, 'GET', '/v1/body-weights?from=2026-12-02&to=2026-12-31')
    ).json();
    expect(ranged.weigh_ins).toHaveLength(1);
    expect((await api.call(user, 'DELETE', `/v1/body-weights/${first.json().id}`)).statusCode).toBe(
      204,
    );
    expect((await api.call(user, 'DELETE', `/v1/body-weights/${first.json().id}`)).statusCode).toBe(
      404,
    );
    const weighIns = rowsToBackup(
      await device(api, user).pullAll(),
      '2026-12-06T00:00:00Z',
    ).weighIns;
    expect(weighIns).toEqual([{ id: expect.any(String), day: '2026-12-04', kg: 81.9 }]);
    const wrong = await api.call(user, 'POST', '/v1/body-weights', {
      day: '2026-12-04',
      kilograms: 0,
    });
    expect(wrong.statusCode).toBe(400);
  });
});
