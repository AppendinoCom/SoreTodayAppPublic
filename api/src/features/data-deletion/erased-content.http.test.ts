import { sql } from 'kysely';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/history-import.json' with { type: 'json' };
import type { SyncedRows } from '../../engine/backup/rows-to-backup.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device, exerciseRow, setRow, T, workoutRow } from '../../testing/sync-client.js';

let api: TestApi;
let user: string;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
beforeEach(async () => {
  user = await api.newUser();
});
afterAll(() => api.close());

const day = '2026-12-05';
/** Written on a phone long after the server's clock of these tests. */
const LATER = '2027-01-01T00:00:00.000000Z';
const log = () => ({
  workouts: [workoutRow('w1', 1, { name: 'Legs with Jana', note: 'Knee hurts', routine_id: 'r1' })],
  workout_exercises: [exerciseRow('e1', 'w1', 1)],
  logged_sets: [setRow('s1', 'e1', 1), setRow('s2', 'e1', 2, 1)],
});
const later = <Row extends object>(row: Row) => ({ ...row, updated_at: LATER });

const erase = () => api.call(user, 'DELETE', '/v1/training-history');
const live = (rows: SyncedRows) =>
  Object.fromEntries(
    (['workouts', 'workout_exercises', 'logged_sets'] as const).map((collection) => [
      collection,
      (rows[collection] ?? []).filter((row) => !row.deleted).map(({ id }) => id),
    ]),
  );
const shown = async () => live(await device(api, user).pullAll());
const NOTHING = { workouts: [], workout_exercises: [], logged_sets: [] };
const ALL = { workouts: ['w1'], workout_exercises: ['e1'], logged_sets: ['s1', 's2'] };
/** Everything the database holds of the lifter in these tables, as text. */
const held = async (...tables: string[]) => {
  const rows = [];
  for (const table of tables)
    rows.push(
      ...(
        await sql`select * from ${sql.table(`app.${table}`)} where user_id = ${user}`.execute(
          api.db,
        )
      ).rows,
    );
  return rows as Record<string, unknown>[];
};

describe('the training history on the server after it was deleted', () => {
  it('is a mark for the other devices and nothing more', async () => {
    const phone = device(api, user);
    await phone.push(log());
    await phone.pullAll();
    await erase();
    const [row, ...rest] = await held('workouts', 'workout_exercises', 'logged_sets');
    expect(rest).toEqual([]);
    expect(row).toMatchObject({ id: 'w1', name: null, note: null, routine_id: null, plan: null });
    expect(row?.['started_at']).toEqual(row?.['deleted_at']);
    expect((await phone.pullAll()).workouts).toMatchObject([
      { id: 'w1', deleted: true, data: null },
    ]);
  });

  it('is gone too of a workout that was deleted on its own before', async () => {
    const phone = device(api, user);
    await phone.push(log());
    await phone.push({ workouts: [{ id: 'w1', updated_at: T(9), deleted: true }] });
    expect(await held('logged_sets')).toHaveLength(2);
    expect((await erase()).json()).toMatchObject({ deleted_workouts: 0 });
    expect(await held('workout_exercises', 'logged_sets')).toEqual([]);
  });
});

describe('a phone that was offline while the history was deleted', () => {
  beforeEach(async () => {
    await device(api, user).push(log());
    await erase();
  });
  const refused = (reason: string, id: string) =>
    expect.objectContaining({ reason, id, current: null });

  it('does not bring a workout back without its sets', async () => {
    const phone = device(api, user);
    const renamed = later(workoutRow('w1', 1, { name: 'Renamed' }));
    expect((await phone.push({ workouts: [renamed] })).rejected).toEqual([refused('erased', 'w1')]);
    // A set of its own: the exercise it hangs under is gone, then the workout is.
    const set = later(setRow('s3', 'e1', 3, 2));
    expect((await phone.push({ logged_sets: [set] })).rejected).toEqual([
      refused('missing_parent', 's3'),
    ]);
    const exercise = later(exerciseRow('e1', 'w1', 1));
    const answer = await phone.push({ workout_exercises: [exercise], logged_sets: [set] });
    expect(answer.rejected).toEqual([refused('erased', 'e1'), refused('missing_parent', 's3')]);
    expect(await shown()).toEqual(NOTHING);
    expect(await held('workout_exercises', 'logged_sets')).toEqual([]);
  });

  it('brings it back with every set when it sends all of it', async () => {
    const { workouts, workout_exercises, logged_sets } = log();
    const whole = {
      workouts: workouts.map((row) => ({ ...later(row), whole: true })),
      workout_exercises: workout_exercises.map(later),
      logged_sets: logged_sets.map(later),
    };
    expect((await device(api, user).push(whole)).rejected).toEqual([]);
    expect(await shown()).toEqual(ALL);
    // From then on it is a workout like any other.
    const next = { ...setRow('s3', 'e1', 3, 2), updated_at: '2027-01-02T00:00:00.000000Z' };
    expect((await device(api, user).push({ logged_sets: [next] })).rejected).toEqual([]);
  });

  it('drops what it had written before', async () => {
    const answer = await device(api, user).push({
      workouts: [workoutRow('w1', 5)],
      workout_exercises: [exerciseRow('e2', 'w1', 5, 1)],
    });
    expect(answer.rejected).toMatchObject([
      { id: 'w1', reason: 'stale', current: { deleted: true } },
      { id: 'e2', reason: 'stale', current: { deleted: true } },
    ]);
    expect(await held('workout_exercises')).toEqual([]);
  });

  it('deletes it as well without an answer to take', async () => {
    const deletion = { id: 'w1', updated_at: LATER, deleted: true };
    expect(await device(api, user).push({ workouts: [deletion] })).toMatchObject({
      ...{ unchanged: 1, rejected: [] },
    });
  });
});

describe('a device that never heard of the deletion', () => {
  it('drops what it has of a workout before it gets the workout anew', async () => {
    const [phone, tablet] = [device(api, user), device(api, user)];
    await phone.push(log());
    await tablet.pullAll();
    await erase();
    // The phone takes its backup back in: the same workout, its exercises and sets under new ids.
    await phone.push({
      workouts: [{ ...later(workoutRow('w1', 1)), whole: true }],
      workout_exercises: [later(exerciseRow('e9', 'w1', 1))],
      logged_sets: [later(setRow('s9', 'e9', 1))],
    });
    const news = await tablet.pull();
    expect(news.rows).toMatchObject({ workouts: [{ id: 'w1', deleted: true }] });
    expect(news.has_more).toBe(true);
    expect(live(await tablet.pullAll())).toEqual({
      ...{ workouts: ['w1'], workout_exercises: ['e9'], logged_sets: ['s9'] },
    });
    expect((await tablet.pull()).rows).toEqual({});
  });

  it('hears of a later deletion of its own as of any other', async () => {
    const phone = device(api, user);
    await phone.push(log());
    await erase();
    const whole = { workouts: [{ ...later(workoutRow('w1', 1)), whole: true }] };
    await phone.push({ ...whole, workout_exercises: [later(exerciseRow('e1', 'w1', 1))] });
    await api.call(user, 'DELETE', '/v1/workouts/w1');
    const set = { ...setRow('s1', 'e1', 1), updated_at: '2027-02-01T00:00:00.000000Z' };
    expect((await phone.push({ logged_sets: [set] })).rejected).toEqual([]);
  });
});

describe('a workout deleted on its own', () => {
  it('still comes back with all it had', async () => {
    const phone = device(api, user);
    await phone.push(log());
    await phone.push({ workouts: [{ id: 'w1', updated_at: T(9), deleted: true }] });
    await phone.push({ logged_sets: [{ ...setRow('s3', 'e1', 3, 2), updated_at: T(11) }] });
    expect(await shown()).toEqual({ ...ALL, logged_sets: ['s1', 's2', 's3'] });
  });
});

describe('the same file imported again', () => {
  it('writes every workout, exercise and set anew', async () => {
    const { csv } = shared.cases.find(({ name }) => name.startsWith('Hevy in kilograms'))!;
    const file = { format: 'hevy', text: csv, time_zone: 'Europe/Bratislava' };
    const take = async () => (await api.call(user, 'POST', '/v1/history-import', file)).json();
    const first = await take();
    const before = await shown();
    await erase();
    expect(await shown()).toEqual(NOTHING);
    expect(await take()).toMatchObject({
      added_workouts: first.added_workouts,
      set_count: first.set_count,
    });
    const after = await shown();
    for (const [collection, ids] of Object.entries(before))
      expect(after[collection]?.toSorted()).toEqual(ids.toSorted());
  });
});

describe('a history deleted on a phone', () => {
  const eraseDeleted = (parts: string[]) => api.call(user, 'POST', '/v1/sync/erase', { parts });

  it('is erased once the phone says so, and only what is deleted', async () => {
    const phone = device(api, user);
    await phone.push({ ...log(), workouts: [...log().workouts, workoutRow('w2', 3)] });
    await phone.push({ workouts: [{ id: 'w1', updated_at: T(9), deleted: true }] });
    expect((await eraseDeleted(['history'])).statusCode).toBe(204);
    expect(await held('workout_exercises', 'logged_sets')).toEqual([]);
    expect(await shown()).toEqual({ ...NOTHING, workouts: ['w2'] });
  });

  it('is for a session only', async () => {
    const created = await api.call(user, 'POST', '/v1/api-keys', {
      ...{ name: 'k', scopes: ['read', 'write'] },
    });
    const { key } = created.json<{ key: string }>();
    const answer = await api.withKey(key, 'POST', '/v1/sync/erase', { parts: ['history'] });
    expect(answer.json().code).toBe('session_required');
  });
});

describe('the wellness data on the server after it was deleted', () => {
  const at = T(1);
  const data = {
    wellness_days: [{ id: day, updated_at: at, data: { day, document: { hrv: 61.5 } } }],
    wellness_check_ins: [
      {
        ...{ id: day, updated_at: at },
        data: {
          day,
          document: { soreness: 2, rested: 4, stress: 1, answeredAt: `${day}T07:03:00.000Z` },
        },
      },
    ],
    settings: [
      { id: `readinessPlan.${day}`, updated_at: at, data: { value: { band: 'low' } } },
      { id: 'weightUnit', updated_at: at, data: { value: 'lb' } },
    ],
  };

  it('holds no value, and a new night of that day is taken as ever', async () => {
    const phone = device(api, user);
    await phone.push(data);
    await phone.pullAll();
    await api.call(user, 'DELETE', '/v1/wellness-data');
    const rows = await held('wellness_days', 'wellness_check_ins');
    expect(rows.map((row) => row['document'])).toEqual([{}, {}]);
    expect((await held('settings')).map((row) => [row['id'], row['value']]).toSorted()).toEqual([
      [`readinessPlan.${day}`, null],
      ['weightUnit', 'lb'],
    ]);
    const pulled = await phone.pullAll();
    expect(pulled.wellness_check_ins).toMatchObject([{ id: day, deleted: true, data: null }]);
    const again = { ...data.wellness_days[0]!, updated_at: LATER };
    expect((await phone.push({ wellness_days: [again] })).applied).toBe(1);
  });
});
