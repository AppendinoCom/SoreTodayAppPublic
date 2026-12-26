import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/history-import.json' with { type: 'json' };
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import type { SyncedRows } from '../../engine/backup/rows-to-backup.js';
import { device, workoutRow } from '../../testing/sync-client.js';
import type { HistoryPreview, HistoryResult } from './history-import.schemas.js';

let api: TestApi;
let user: string;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
beforeEach(async () => {
  user = await api.newUser();
});
afterAll(() => api.close());

const csvOf = (name: string) => shared.cases.find((each) => each.name.startsWith(name))!.csv;
const hevy = {
  ...{ format: 'hevy', text: csvOf('Hevy in kilograms'), time_zone: 'Europe/Bratislava' },
};
const post = (url: string, body: unknown) => api.call(user, 'POST', url, body);
const preview = async (body: unknown) =>
  (await post('/v1/history-import/preview', body)).json<HistoryPreview>();
const take = async (body: unknown) =>
  (await post('/v1/history-import', body)).json<HistoryResult>();
const live = async (collection: string) =>
  ((await device(api, user).pullAll())[collection as 'workouts'] ?? []).filter(
    (row) => !row.deleted,
  );
const counts = async () => ({
  workouts: (await live('workouts')).length,
  exercises: (await live('workout_exercises')).length,
  sets: (await live('logged_sets')).length,
  notes: (await live('exercise_notes')).length,
  own: (await live('exercises')).length,
});

describe('a history from Fitbod', () => {
  const fitbod = { ...hevy, format: 'fitbod', text: csvOf('Fitbod: moments in UTC') };

  it('leaves the walks out and says how many there are', async () => {
    const seen = await preview(fitbod);
    expect(seen).toMatchObject({ format: 'fitbod', new_workouts: 3, walk_workouts: 1 });
    expect(seen).toMatchObject({ first_day: '2021-05-30', last_day: '2021-06-03' });
    expect(await take(fitbod)).toMatchObject({ added_workouts: 3 });
    const started = (await live('workouts')).map(
      ({ data }) => (data as { started_at: string }).started_at,
    );
    expect(started.map((moment) => new Date(moment).toISOString()).sort()).toEqual([
      ...['2021-05-30T09:00:00.000Z', '2021-06-01T22:40:09.000Z', '2021-06-03T17:05:00.000Z'],
    ]);
  });

  it('takes the walks in when asked, also after the rest is here', async () => {
    await take(fitbod);
    const all = { ...fitbod, include_walks: true };
    expect(await preview(all)).toMatchObject({
      ...{ new_workouts: 1, known_workouts: 3, walk_workouts: 1 },
    });
    expect(await take(all)).toMatchObject({ added_workouts: 1, updated_workouts: 3 });
    // Without them again: what is in the log stays.
    await take(fitbod);
    expect((await counts()).workouts).toBe(4);
  });

  it('may be nothing but walks', async () => {
    const [header, ...rows] = fitbod.text.split('\n');
    const text = [header, ...rows.filter((row) => row.startsWith('2021-06-02'))].join('\n');
    expect(await preview({ ...fitbod, text })).toMatchObject({
      ...{ new_workouts: 0, walk_workouts: 1, set_count: 0, first_day: null, names: [] },
    });
    expect(await take({ ...fitbod, text })).toMatchObject({ added_workouts: 0, set_count: 0 });
  });
});

describe('a history from another app', () => {
  it('is shown before anything is written', async () => {
    const seen = await preview(hevy);
    expect(seen).toMatchObject({
      ...{ format: 'hevy', weight_unit: 'kg', is_unit_stated: true },
      ...{ new_workouts: 2, known_workouts: 0, own_workouts: 0 },
    });
    expect(seen.names.map(({ name, origin }) => [name, origin])).toEqual([
      ['Bench Press (Barbell)', 'matched'],
      ['Plank', 'created'],
      ['Running', 'matched'],
      ['Zercher Hold, Heavy', 'created'],
    ]);
    expect(seen.names[0]).toMatchObject({
      exercise_id: 'lib.0025',
      exercise_name: 'Barbell Bench Press',
    });
    expect(await counts()).toEqual({ workouts: 0, exercises: 0, sets: 0, notes: 0, own: 0 });
  });

  it('is taken in once however often it is sent, as the preview said', async () => {
    const seen = await preview(hevy);
    const result = await take(hevy);
    expect(result).toEqual({
      ...{ added_workouts: 2, updated_workouts: 0, created_exercises: 2 },
      ...{ set_count: seen.set_count, note_count: seen.note_count },
    });
    const first = await counts();
    expect(first.sets).toBe(seen.set_count);
    const before = await device(api, user).pullAll();

    expect(await preview(hevy)).toMatchObject({ new_workouts: 0, known_workouts: 2 });
    expect(await take(hevy)).toMatchObject({ added_workouts: 0, updated_workouts: 2 });
    expect(await counts()).toEqual(first);
    // Nothing is even written again.
    expect(await device(api, user).pullAll()).toEqual(before);
  });

  it('stands in the log on the lifter’s own clock and counts as brought along', async () => {
    await take(hevy);
    const starts = (await live('workouts')).map((row) => row.data?.['started_at']);
    const expected = shared.cases[0]!.expected.workouts.map(({ startedAt }) => startedAt);
    // Winter in Bratislava is an hour ahead of UTC.
    expect(
      starts
        .map((at) => new Date(Date.parse(String(at)) + 3_600_000).toISOString().slice(0, 19))
        .sort(),
    ).toEqual(expected);
    const settings = await live('settings');
    expect(settings.map(({ id, data }) => [id, data?.['value']])).toEqual([
      ['onboarding.history', 'imported'],
    ]);
  });

  it('takes the exercises the lifter picked, and only ones there are', async () => {
    const picked = { Plank: 'lib.0274' };
    expect(await take({ ...hevy, picked })).toMatchObject({ created_exercises: 1 });
    const used = (await live('workout_exercises')).map((row) => row.data?.['exercise_id']);
    expect(used).toContain('lib.0274');
    const response = await post('/v1/history-import', { ...hevy, picked: { Plank: 'nothing' } });
    expect([response.statusCode, response.json().code]).toEqual([400, 'unknown_exercise']);
  });

  it('puts back what was changed or deleted since', async () => {
    await take(hevy);
    const before = await counts();
    const [first, second] = await live('workouts');
    await api.call(user, 'DELETE', `/v1/workouts/${first!.id}`);
    const set = (await live('logged_sets')).find(({ id }) => id.startsWith(second!.id))!;
    await api.postgres.exec(
      `update app.logged_sets set reps = 99, set_index = 40 where id = '${set.id}'`,
    );
    expect(await preview(hevy)).toMatchObject({ new_workouts: 1, known_workouts: 1 });
    expect(await take(hevy)).toMatchObject({ added_workouts: 1, updated_workouts: 1 });
    expect(await counts()).toEqual(before);
    const again = await live('logged_sets');
    expect(again.map((row) => row.data?.['reps'])).not.toContain(99);
  });
});

/** The history as the app takes it in: exercises and sets of a workout have ids of its own. */
function asOfPhone(web: SyncedRows): Record<string, unknown[]> {
  const renamed = (rows: readonly { id: string; data?: unknown }[] | undefined, parent?: string) =>
    (rows ?? []).map(({ id, data }) => {
      const fields = data as Record<string, unknown>;
      const link = parent === undefined ? {} : { [parent]: `phone-${String(fields[parent])}` };
      return {
        ...{ id: `phone-${id}`, updated_at: '2026-12-06T07:00:00.000Z' },
        data: { ...fields, ...link },
      };
    });
  return {
    workouts: (web.workouts ?? []).map(({ id, updated_at, data }) => ({ id, updated_at, data })),
    workout_exercises: renamed(web.workout_exercises),
    logged_sets: renamed(web.logged_sets, 'workout_exercise_id'),
  };
}

describe('the same file in the app and on the web', () => {
  it('is one history when the phone sends its import after the web took it in', async () => {
    await take(hevy);
    const before = await counts();
    const web = await device(api, user).pullAll();
    const pushed = await device(api, user).push({ ...asOfPhone(web), workouts: [] });
    expect(new Set(pushed.rejected.map(({ reason }) => reason))).toEqual(new Set(['adjusted']));
    expect(await counts()).toEqual(before);
  });

  it('is one history when the web takes in what the phone brought', async () => {
    await take(hevy);
    const before = await counts();
    const web = await device(api, user).pullAll();
    user = await api.newUser();
    await device(api, user).push(asOfPhone(web));
    expect(await take(hevy)).toMatchObject({ added_workouts: 0, updated_workouts: 2 });
    expect(await counts()).toEqual(before);
  });
});

describe('this app’s own export', () => {
  it('leaves out the workouts that are still in the log', async () => {
    await device(api, user).push({ workouts: [workoutRow('w1', 5)] });
    const own = { ...hevy, format: 'soretoday', text: csvOf("this app's own export") };
    const seen = await preview(own);
    expect(seen).toMatchObject({ own_workouts: 1, new_workouts: 2 });
    expect(seen.names.map(({ name }) => name)).toEqual(['Bench Press', 'Run', 'Swim']);
    expect(await take(own)).toMatchObject({ added_workouts: 2 });
    expect((await live('workouts')).map(({ id }) => id)).toContain('w1');
  });
});

describe('a file the server cannot take', () => {
  it.each(shared.refused)(
    'says why: $name',
    async ({ format, csv, problem, column, looksLike }) => {
      const response = await post('/v1/history-import/preview', {
        ...{ ...hevy, format: format.toLowerCase(), text: csv },
      });
      expect(response.statusCode).toBe(400);
      const code = {
        empty: 'history_empty',
        missingColumn: 'history_missing_column',
        noSets: 'history_no_sets',
      }[problem];
      expect(response.json()).toMatchObject({
        ...{ code, ...(column && { column }), ...(looksLike && { looks_like: looksLike }) },
      });
    },
  );

  it('is one with more rows than it reads at once, or from no known zone', async () => {
    const header = 'Date,Exercise,Category,Reps\n';
    const long = header + '2024-01-01,Squat,Legs,5\n'.repeat(100_001);
    const tooLong = await post('/v1/history-import', { ...hevy, format: 'fitnotes', text: long });
    expect(tooLong.json()).toMatchObject({ code: 'history_too_long', max_rows: 100_000 });
    const nowhere = await post('/v1/history-import', { ...hevy, time_zone: 'Mars/Olympus' });
    expect(nowhere.json().code).toBe('validation_failed');
  });

  it('is no matter for an API key', async () => {
    const created = await post('/v1/api-keys', { name: 'k', scopes: ['read', 'write'] });
    const { key } = created.json<{ key: string }>();
    const response = await api.withKey(key, 'POST', '/v1/history-import', hevy);
    expect(response.json().code).toBe('session_required');
  });
});
