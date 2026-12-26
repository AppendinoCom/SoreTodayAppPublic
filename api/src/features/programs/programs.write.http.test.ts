import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

const documentOf = (id: string, name = 'PPL') => ({
  id,
  name,
  days: [
    {
      id: 'day-1',
      name: 'Push',
      slots: [
        {
          id: 'slot-1',
          exercise: 'lib.0002',
          sets: [{ x: 3, reps: '8-10', rir: 2, rest: 120 }],
        },
      ],
    },
  ],
  weeks: [{ label: 'Week 1' }],
});

describe('program writes', () => {
  it('creates, changes and deletes a program through the sync rules', async () => {
    const user = await api.newUser();
    const created = await api.call(user, 'POST', '/v1/programs', {
      document: documentOf('p1'),
    });
    expect(created.statusCode).toBe(201);
    expect(created.json()).toMatchObject({ id: 'p1', name: 'PPL', original: null, run: null });
    expect(created.json().document).toMatchObject({
      id: 'p1',
      name: 'PPL',
      days: [{ id: 'day-1', name: 'Push' }],
    });

    const duplicate = await api.call(user, 'POST', '/v1/programs', {
      document: documentOf('p1'),
    });
    expect(duplicate.statusCode).toBe(409);
    expect(duplicate.json().code).toBe('id_taken');

    const changed = await api.call(user, 'PATCH', '/v1/programs/p1', {
      document: documentOf('other', 'PPL B'),
    });
    expect(changed.statusCode).toBe(200);
    expect(changed.json()).toMatchObject({ id: 'p1', name: 'PPL B' });
    expect(changed.json().document.id).toBe('p1');
    expect(changed.json().document.name).toBe('PPL B');

    const renamed = await api.call(user, 'PATCH', '/v1/programs/p1', { name: 'PPL C' });
    expect(renamed.statusCode).toBe(200);
    expect(renamed.json().document.name).toBe('PPL C');

    const pulled = await device(api, user).pullAll();
    const programs = pulled.programs ?? [];
    expect(programs).toHaveLength(1);
    expect(programs[0]?.data).toMatchObject({ name: 'PPL C' });

    expect((await api.call(user, 'GET', '/v1/programs/p1')).json().document.name).toBe('PPL C');
    expect((await api.call(user, 'DELETE', '/v1/programs/p1')).statusCode).toBe(204);
    expect((await api.call(user, 'DELETE', '/v1/programs/p1')).statusCode).toBe(404);
    expect((await api.call(user, 'PATCH', '/v1/programs/p1', { name: 'x' })).statusCode).toBe(404);
    expect((await api.call(user, 'GET', '/v1/programs')).json().programs).toEqual([]);
  });

  it('refuses a malformed document and an empty change', async () => {
    const user = await api.newUser();
    const invalid = await api.call(user, 'POST', '/v1/programs', {
      document: { id: 'p1', name: 'Bad', days: 'nope' },
    });
    expect(invalid.statusCode).toBe(400);
    expect(invalid.json().code).toBe('validation_failed');

    await api.call(user, 'POST', '/v1/programs', { document: documentOf('p1') });
    const empty = await api.call(user, 'PATCH', '/v1/programs/p1', {});
    expect(empty.statusCode).toBe(400);
  });

  /** A program of four weeks in its first cycle, day 1 of week 2 trained, one swap in week 3. */
  async function trainedProgram() {
    const user = await api.newUser();
    const slot = (id: string) => ({ id, exercise: 'lib.0002', sets: [{ reps: '8' }] });
    const document = {
      id: 'p',
      name: 'Four',
      days: ['d1', 'd2'].map((id) => ({ id, name: id, slots: [slot(`${id}.a`)] })),
      weeks: [{ label: 'One' }, { label: 'Two' }, { label: 'Three' }, { label: 'Four' }],
    };
    await api.call(user, 'POST', '/v1/programs', { document });
    const run = { program_id: 'p', start_day: '2026-12-05' };
    await api.call(user, 'POST', '/v1/program-runs', run);
    const at = '2026-12-06T10:00:00.000000Z';
    const phone = device(api, user);
    await phone.push({
      workouts: [
        {
          id: 'w',
          updated_at: at,
          data: {
            ...{ started_at: at, completed_at: '2026-12-06T11:00:00.000000Z' },
            ...{ program_id: 'p', cycle: 1, week_number: 2, day_id: 'd1' },
          },
        },
      ],
      slot_changes: [
        {
          id: 'swap',
          updated_at: at,
          data: {
            ...{ program_id: 'p', slot_id: 'd2.a', cycle: 1, week_number: 3, day_id: 'd2' },
            patch: { exercise: 'lib.0003' },
          },
        },
      ],
      program_runs: [
        {
          id: 'p',
          updated_at: '2026-12-31T10:00:00.000000Z',
          data: {
            ...{ cycle: 1, is_active: true, started_at: at, next_set_at: at },
            ...{ next_week_number: 4, next_day_id: 'd1' },
          },
        },
      ],
    });
    const patch = (body: unknown) => api.call(user, 'PATCH', '/v1/programs/p', body);
    return { user, document, patch, phone };
  }

  it('says what was trained and keeps those days and weeks in place', async () => {
    const { user, document, patch } = await trainedProgram();
    const read = (await api.call(user, 'GET', '/v1/programs/p')).json();
    expect(read.trained).toEqual({ week: 2, day_ids: ['d1'] });

    const [one = {}, two = {}, three = {}, four = {}] = document.weeks;
    const withoutDay = await patch({ document: { ...document, days: document.days.slice(1) } });
    expect([withoutDay.statusCode, withoutDay.json().code]).toEqual([409, 'trained_day']);
    const weeks = { ...document, weeks: [one, three, four] };
    const without = await patch({ document: weeks, weeks_from: [1, 3, 4] });
    expect([without.statusCode, without.json().code]).toEqual([409, 'trained_week']);
    const swapped = { ...document, weeks: [two, one, three, four] };
    expect((await patch({ document: swapped, weeks_from: [2, 1, 3, 4] })).statusCode).toBe(409);
    const shorter = { ...document, weeks: [one] };
    expect((await patch({ document: shorter })).json().code).toBe('trained_week');
    expect((await patch({ document, weeks_from: [1] })).statusCode).toBe(400);
    // Nothing of it was stored.
    const after = (await api.call(user, 'GET', '/v1/programs/p')).json();
    expect(after.document.weeks).toHaveLength(4);
    const other = await patch({ document: { ...document, days: document.days.slice(0, 1) } });
    expect(other.statusCode, other.body).toBe(200);
    // The swap goes with its slot.
    expect(other.json().changes).toEqual([]);
  });

  it('moves the swaps with their week and lets up next follow the log again', async () => {
    const { document, patch, phone } = await trainedProgram();
    const [one = {}, two = {}, three = {}, four = {}] = document.weeks;
    const renamed = (await patch({ document: { ...document, name: 'Renamed' } })).json();
    expect(renamed.run).toMatchObject({ next_week_number: 4, next_day_id: 'd1' });
    expect(renamed.changes[0].week_number).toBe(3);

    await phone.pullAll();
    const copied = await patch({
      document: { ...document, weeks: [one, two, two, three, four] },
      weeks_from: [1, 2, 2, 3, 4],
    });
    expect(copied.statusCode, copied.body).toBe(200);
    expect(copied.json().changes[0]).toMatchObject({ id: 'swap', week_number: 4 });
    expect(copied.json().run).toMatchObject({ next_week_number: null, next_day_id: null });
    const pulled = await phone.pullAll();
    expect(pulled.slot_changes?.[0]?.data).toMatchObject({ week_number: 4 });
    expect(pulled.program_runs?.[0]?.data).toMatchObject({ next_week_number: null });
  });

  it('goes once it is not followed, with its run and swaps, so the same program added again starts clean', async () => {
    const { user, document, phone } = await trainedProgram();
    await phone.pullAll();
    // The program being followed stays until the lifter stops it, as in the app.
    const followed = await api.call(user, 'DELETE', '/v1/programs/p');
    expect([followed.statusCode, followed.json().code]).toEqual([409, 'program_is_active']);
    expect((await api.call(user, 'GET', '/v1/programs/p')).json().run.is_active).toBe(true);
    await api.call(user, 'DELETE', '/v1/program-runs/p');
    expect((await api.call(user, 'DELETE', '/v1/programs/p')).statusCode).toBe(204);
    expect((await api.call(user, 'GET', '/v1/program-runs')).json().runs).toEqual([]);
    const pulled = await phone.pullAll();
    expect(pulled.programs).toMatchObject([{ id: 'p', deleted: true }]);
    expect(pulled.program_runs).toMatchObject([{ id: 'p', deleted: true }]);
    expect(pulled.slot_changes).toMatchObject([{ id: 'swap', deleted: true }]);
    // The log stays.
    expect(pulled.workouts ?? []).toEqual([]);

    const again = await api.call(user, 'POST', '/v1/programs', { document });
    expect(again.statusCode, again.body).toBe(201);
    expect(again.json()).toMatchObject({ run: null, changes: [] });
  });
});

describe('a week of a program', () => {
  it('has the days of that week with what the lifter changed for the run', async () => {
    const user = await api.newUser();
    const document = {
      ...documentOf('p1'),
      weeks: [{ label: 'Week 1' }, { label: 'Deload', patches: { 'slot-1': { note: 'Easy' } } }],
    };
    await api.call(user, 'POST', '/v1/programs', { document });
    const at = '2026-12-01T18:00:00.000000Z';
    await device(api, user).push({
      slot_changes: [
        {
          id: 'c1',
          updated_at: at,
          data: {
            ...{ program_id: 'p1', slot_id: 'slot-1', cycle: 1, week_number: 2, day_id: 'day-1' },
            ...{ patch: { exercise: 'lib.0025' }, changed_at: at },
          },
        },
      ],
    });
    const week = async (number: number) =>
      (await api.call(user, 'GET', `/v1/programs/p1/weeks/${number}`)).json();
    const first = await week(1);
    expect(first).toMatchObject({ program_id: 'p1', name: 'PPL', cycle: 1, cycle_days: null });
    expect(first.week.days[0].slots[0]).toMatchObject({ exercise: 'lib.0002' });
    const second = await week(2);
    expect(second.week).toMatchObject({ number: 2, kind: 'deload' });
    expect(second.week.days[0].slots[0]).toMatchObject({ exercise: 'lib.0025', note: 'Easy' });
    expect(second.week_list).toHaveLength(2);
    expect((await api.call(user, 'GET', '/v1/programs/p1/weeks/3')).statusCode).toBe(404);
    expect((await api.call(user, 'GET', '/v1/programs/other/weeks/1')).statusCode).toBe(404);
  });
});
