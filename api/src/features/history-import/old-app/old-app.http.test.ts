import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import shared from '../../../../../fixtures/old-app-export.json' with { type: 'json' };
import type { SyncedRows } from '../../../engine/backup/rows-to-backup.js';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import { device, exerciseRow, setRow, workoutRow } from '../../../testing/sync-client.js';
import type { OldAppPreview, OldAppResult } from './old-app.schemas.js';

let api: TestApi;
let user: string;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
beforeEach(async () => {
  user = await api.newUser();
});
afterAll(() => api.close());

const file = { export: shared.cases[0]!.export, time_zone: 'Europe/Bratislava' };
const post = (url: string, body: unknown) => api.call(user, 'POST', url, body);
const preview = async (body: unknown = file) =>
  (await post('/v1/old-app-import/preview', body)).json<OldAppPreview>();
const take = async (body: unknown = file) =>
  (await post('/v1/old-app-import', body)).json<OldAppResult>();
const pulled = () => device(api, user).pullAll();
const live = async <C extends keyof SyncedRows>(collection: C) =>
  ((await pulled())[collection] ?? []).filter((row) => !row.deleted);

describe('an export of the old app', () => {
  it('is shown before anything is written', async () => {
    expect(await preview()).toEqual({
      ...{ program_id: 'p', program_name: 'P', is_known_program: false, cycle: 2, swap_count: 3 },
      ...{ new_workouts: 4, known_workouts: 0, set_count: 7, note_count: 1, new_exercises: 5 },
      ...{ setting_count: 6, skipped: 0, first_day: '2025-12-20', last_day: '2026-03-09' },
      warnings: [],
    });
    expect(await live('programs')).toEqual([]);
  });

  it('brings the program, the log, the notes and the settings, once', async () => {
    expect(await take()).toEqual({
      ...{ program_id: 'p', program_name: 'P', added_workouts: 4, updated_workouts: 0 },
      ...{ set_count: 7, created_exercises: 5, note_count: 1 },
    });
    const runs = (await api.call(user, 'GET', '/v1/program-runs')).json().runs;
    expect(runs).toMatchObject([{ program_id: 'p', cycle: 2, is_active: true }]);
    const settings = (await live('settings')).map(({ id, data }) => [id, data!.value]);
    expect(Object.fromEntries(settings)).toMatchObject({
      ...{ timerBeep: 'last5', 'onboarding.history': 'imported' },
    });
    expect(await live('progress_resets')).toHaveLength(1);
    expect(await live('exercise_notes')).toHaveLength(1);

    const before = await pulled();
    expect(await preview()).toMatchObject({ new_workouts: 0, known_workouts: 4, new_exercises: 0 });
    expect(await take()).toMatchObject({ added_workouts: 0, updated_workouts: 4 });
    expect(await pulled()).toEqual(before);
  });

  it('goes over what a phone took in before, whatever ids the phone gave', async () => {
    const press = exerciseRow('phone-1', 'p-c1-w1-d1', 1);
    await device(api, user).push({
      workouts: [workoutRow('p-c1-w1-d1', 0)],
      workout_exercises: [{ ...press, data: { ...press.data, exercise_id: 'press' } }],
      logged_sets: [setRow('phone-set', 'phone-1', 2)],
    });
    expect(await take()).toMatchObject({ added_workouts: 3, updated_workouts: 1 });
    const exercises = (await live('workout_exercises')).filter(
      ({ data }) => data!.workout_id === 'p-c1-w1-d1',
    );
    expect(exercises.map(({ id, data }) => [id, data!.exercise_id])).toEqual(
      expect.arrayContaining([['phone-1', 'press']]),
    );
    expect(exercises).toHaveLength(2);
    const phoneSet = (await live('logged_sets')).find(({ id }) => id === 'phone-set');
    expect(phoneSet?.data).toMatchObject({ weight: 50, reps: 8, rir: 1 });
  });

  it('takes the place of the program the lifter follows, and puts swaps back as the file has them', async () => {
    await api.call(user, 'POST', '/v1/programs', {
      document: { id: 'mine', name: 'Mine', days: [{ id: 'd1', name: 'A', slots: [] }] },
    });
    await api.call(user, 'POST', '/v1/program-runs', { program_id: 'mine' });
    await take();
    const own = await live('slot_changes');
    expect(own).toHaveLength(3);
    const active = (await live('program_runs')).filter(({ data }) => data!.is_active);
    expect(active.map(({ id }) => id)).toEqual(['p']);

    await take({ ...file, export: { ...file.export, exerciseAlternatives: {} } });
    expect(await live('slot_changes')).toEqual([]);
  });

  it('refuses a file of another kind', async () => {
    const program = shared.cases[0]!.export.program;
    for (const other of [{ ...program }, { program: { name: 'New', days: [] } }, {}]) {
      const response = await post('/v1/old-app-import/preview', { ...file, export: other });
      expect(response.statusCode).toBe(400);
    }
  });
});
