import { sql } from 'kysely';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { COLLECTIONS } from '../../engine/sync/collections.js';
import type { SyncedRows } from '../../engine/backup/rows-to-backup.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { coachingClient } from '../../testing/coaching-client.js';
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

/** In every text of the lifter's; none of it may be left. */
const OWN = 'Private';
const day = '2026-12-05';
/** Deleted on the phone, and written on another one after that. */
const [DELETED, LATER] = [T(30), T(40)];
const made = { created_at: T(1), edited_at: T(1) };
const program = {
  name: `${OWN} plan`,
  document: { id: 'p1', name: `${OWN} plan`, days: [{ id: 'd1', name: `${OWN} day`, slots: [] }] },
};
const run = { cycle: 2, is_active: true, started_at: T(1), next_day_id: `${OWN}-day` };
const change = {
  ...{ program_id: 'p1', slot_id: `${OWN}-slot`, cycle: 2, week_number: 3, day_id: `${OWN}-day` },
  ...{ patch: { note: OWN }, changed_at: T(1) },
};

const data: Record<string, Record<string, Record<string, unknown>>> = {
  exercises: { x1: { name: `${OWN} press`, source: 'own', note: OWN, equipment: [OWN] } },
  gyms: { g1: { name: `${OWN} gym`, equipment: [OWN], note: OWN } },
  programs: { p1: program },
  program_runs: { p1: run },
  slot_changes: { c1: change },
  routine_folders: { f1: { name: `${OWN} folder`, ...made } },
  routines: {
    r1: {
      name: `${OWN} day`,
      document: { id: 'r1', name: OWN, slots: [] },
      folder_id: 'f1',
      ...made,
    },
  },
  exercise_notes: { n1: { exercise_id: `${OWN}-press`, body: `${OWN} note`, created_at: T(1) } },
  week_plan_days: { 1: { routine_id: `${OWN}-routine` } },
  day_moves: { m1: { from_day: '2025-02-03', to_day: '2025-02-04', moved_at: T(1) } },
  planned_sessions: {
    s1: { day: '2025-02-05', kind: 'cardio', document: { name: OWN }, sort_order: 3, ...made },
  },
  body_weights: { w1: { day: '2025-02-06', kilograms: 83.4 } },
  body_measurements: { b1: { day: '2025-02-07', kind: 'waist', value: 91.5 } },
};

const rowsOf = (from: typeof data, at = T(1)) =>
  Object.fromEntries(
    Object.entries(from).map(([collection, rows]) => [
      collection,
      Object.entries(rows).map(([id, row]) => ({ id, updated_at: at, data: row })),
    ]),
  );
const log = () => ({
  workouts: [workoutRow('w1', 1, { name: OWN })],
  workout_exercises: [exerciseRow('e1', 'w1', 1)],
  logged_sets: [setRow('s1', 'e1', 1)],
});

/** What the phone sends after "Delete everything": what hangs under a deleted row goes unsaid. */
const deletions = () => {
  const unsaid = ['program_runs', 'slot_changes'];
  const marks = Object.entries(data)
    .filter(([collection]) => !unsaid.includes(collection))
    .map(([collection, rows]) => [
      collection,
      Object.keys(rows).map((id) => ({ id, updated_at: DELETED, deleted: true })),
    ]);
  return {
    ...Object.fromEntries(marks),
    workouts: [{ id: 'w1', updated_at: DELETED, deleted: true }],
  };
};

async function deleteEverything() {
  const phone = device(api, user);
  await phone.push({
    ...rowsOf(data),
    ...log(),
    settings: [{ id: 'weightUnit', updated_at: T(1), data: { value: 'lb' } }],
  });
  await phone.push(deletions());
  const answer = await api.call(user, 'POST', '/v1/sync/erase', { parts: ['everything'] });
  expect(answer.statusCode, answer.body).toBe(204);
}

/** Everything the database holds of the lifter, by collection. */
async function held() {
  const rows: Record<string, Record<string, unknown>[]> = {};
  for (const collection of COLLECTIONS)
    rows[collection] = (
      await sql<Record<string, unknown>>`
        select * from ${sql.table(`app.${collection}`)} where user_id = ${user}`.execute(api.db)
    ).rows;
  return rows;
}

const shown = (rows: SyncedRows) =>
  Object.fromEntries(
    Object.entries(rows).flatMap(([collection, list]) => {
      const ids = list.filter((row) => !row.deleted).map(({ id }) => id);
      return ids.length === 0 ? [] : [[collection, ids]];
    }),
  );
const pullNew = async () => shown(await device(api, user).pullAll());
const SETTINGS = { settings: ['weightUnit'] };

describe('the account after everything was deleted on a phone', () => {
  it('holds marks for the other devices and nothing of what they were', async () => {
    await deleteEverything();
    const rows = await held();
    for (const [collection, ids] of Object.entries(data))
      expect(rows[collection]?.map((row) => row['id'])).toEqual(Object.keys(ids));
    const text = JSON.stringify({ ...rows, settings: [] });
    for (const own of [OWN, '83.4', '91.5', '2025-02', 'waist']) expect(text).not.toContain(own);
    expect(rows['workout_exercises']).toEqual([]);
    expect(await pullNew()).toEqual(SETTINGS);
  });

  it('tells a device that had it all to drop it, the run of the program too', async () => {
    const tablet = device(api, user);
    await device(api, user).push(rowsOf(data));
    await tablet.pullAll();
    await deleteEverything();
    const news = await tablet.pullAll();
    for (const collection of Object.keys(data) as (keyof SyncedRows)[])
      expect(news[collection], collection).toMatchObject([{ deleted: true, data: null }]);
    expect((await tablet.pull()).rows).toEqual({});
  });

  it('keeps what is not deleted as it is', async () => {
    const phone = device(api, user);
    await phone.push({
      ...rowsOf({
        programs: { p2: { ...program, name: 'Kept' } },
        program_runs: { p2: { ...run, is_active: false } },
        slot_changes: { c2: { ...change, program_id: 'p2' } },
        body_weights: { w2: { day, kilograms: 80 } },
      }),
    });
    const before = (await phone.pullAll()).slot_changes;
    await deleteEverything();
    const after = await device(api, user).pullAll();
    expect(shown(after)).toEqual({
      ...SETTINGS,
      ...{ programs: ['p2'], program_runs: ['p2'], slot_changes: ['c2'], body_weights: ['w2'] },
    });
    expect(after.slot_changes?.find(({ id }) => id === 'c2')).toEqual(before?.[0]);
  });
});

describe('the account after everything was deleted on the web', () => {
  const settings = [
    { id: 'weightUnit', updated_at: T(1), data: { value: 'lb' } },
    { id: `readinessPlan.${day}`, updated_at: T(1), data: { value: { choice: 'hold' } } },
  ];
  const wellness = [{ id: day, updated_at: T(1), data: { day, document: {} } }];
  const all = () => ({ ...rowsOf(data), ...log(), settings, wellness_days: wellness });
  const remove = () => api.call(user, 'DELETE', '/v1/account/data');

  it('holds the settings and nothing else, as after the phone did it', async () => {
    const phone = device(api, user);
    await phone.push(all());
    await phone.pullAll();
    // Without the run and the change of the program, which hang under it.
    const deleted_rows = Object.keys(data).length - 2 + 3;
    expect((await remove()).json()).toEqual({ deleted_rows, kept_coach_plan: false });
    const text = JSON.stringify({ ...(await held()), settings: [] });
    for (const own of [OWN, '83.4', '91.5', '2025-02', 'waist']) expect(text).not.toContain(own);
    expect(await pullNew()).toEqual(SETTINGS);
    const news = await phone.pullAll();
    for (const collection of [...Object.keys(data), 'workouts'] as (keyof SyncedRows)[])
      expect(news[collection], collection).toMatchObject([{ deleted: true, data: null }]);
    expect((await remove()).json()).toMatchObject({ deleted_rows: 0 });
  });

  it('keeps the plan of a coach with its exercises', async () => {
    await device(api, user).push(all());
    await coachingClient(() => api).linkedPair(user);
    expect((await remove()).json()).toMatchObject({ kept_coach_plan: true });
    expect(Object.keys(await pullNew()).sort()).toEqual([
      ...['day_moves', 'exercises', 'planned_sessions', 'program_runs', 'programs'],
      ...['routine_folders', 'routines', 'settings', 'slot_changes', 'week_plan_days'],
    ]);
  });

  it('is the lifter’s own to ask for', async () => {
    const created = await api.call(user, 'POST', '/v1/api-keys', {
      ...{ name: 'k', scopes: ['read', 'write'] },
    });
    const { key } = created.json<{ key: string }>();
    expect((await api.withKey(key, 'DELETE', '/v1/account/data')).statusCode).toBe(403);
  });
});

describe('a phone that was offline while everything was deleted', () => {
  beforeEach(deleteEverything);
  const only = (...collections: string[]) =>
    Object.fromEntries(collections.map((collection) => [collection, data[collection]!]));

  it('brings back whole what it changed later', async () => {
    const own = only('exercises', 'gyms', 'routines', 'exercise_notes', 'body_weights');
    const answer = await device(api, user).push(rowsOf(own, LATER));
    expect(answer.rejected).toEqual([]);
    const rows = await device(api, user).pullAll();
    for (const [collection, list] of Object.entries(own))
      expect(rows[collection as keyof SyncedRows]?.at(-1)?.data).toMatchObject(
        Object.values(list)[0]!,
      );
  });

  it('drops what it had written before', async () => {
    const answer = await device(api, user).push(rowsOf(data, T(5)));
    expect(answer.rejected).toHaveLength(Object.keys(data).length);
    for (const { reason, current } of answer.rejected)
      expect({ reason, current }).toMatchObject({ reason: 'stale', current: { deleted: true } });
    expect(await pullNew()).toEqual(SETTINGS);
  });

  it('does not bring a program back empty, only with its run and changes', async () => {
    const phone = device(api, user);
    const refused = (id: string) =>
      expect.objectContaining({ id, reason: 'erased', current: null });
    const under = rowsOf(only('program_runs', 'slot_changes'), LATER);
    expect((await phone.push(under)).rejected).toEqual([refused('p1'), refused('c1')]);
    const renamed = rowsOf(only('programs'), LATER);
    expect((await phone.push(renamed)).rejected).toEqual([refused('p1')]);
    expect(await pullNew()).toEqual(SETTINGS);

    const whole = { ...renamed, programs: [{ ...renamed['programs']![0]!, whole: true }] };
    expect((await phone.push({ ...whole, ...under })).rejected).toEqual([]);
    expect(await pullNew()).toEqual({
      ...SETTINGS,
      ...{ programs: ['p1'], program_runs: ['p1'], slot_changes: ['c1'] },
    });
  });
});

describe('a program with the same id put in again', () => {
  it('is taken over REST, without the run it had', async () => {
    await deleteEverything();
    const answer = await api.call(user, 'POST', '/v1/programs', { document: program.document });
    expect(answer.statusCode, answer.body).toBe(201);
    expect(await pullNew()).toEqual({ ...SETTINGS, programs: ['p1'] });
  });
});

describe('a backup taken back in after everything was deleted', () => {
  it('restores all of it', async () => {
    const phone = device(api, user);
    await phone.push({ ...rowsOf(data), ...log() });
    const backup = (await api.call(user, 'GET', '/v1/backup')).json();
    const before = await pullNew();
    await deleteEverything();
    const answer = await api.call(user, 'POST', '/v1/backup', backup);
    expect(answer.statusCode, answer.body).toBeLessThan(300);
    const after = await pullNew();
    for (const collection of ['programs', 'program_runs', 'routines', 'workouts', 'exercises'])
      expect(after[collection], collection).toEqual(before[collection]);
    expect(after['body_weights']).toHaveLength(1);
  });
});
