import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/plan-catalog-copy.json' with { type: 'json' };
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { testPlanCatalog } from '../../testing/plan-catalog.js';
import { device, T } from '../../testing/sync-client.js';

const OWNER = '7b1f0c52-6a53-4c0e-9d0f-0d5f6f0a1c11';
const PLANS = '/v1/catalog/plans';

let api: TestApi;
const coaching = coachingClient(() => api);

beforeAll(async () => {
  api = await startTestApi({
    now: tickingClock(),
    config: { planCatalog: { path: undefined, ownerUserIds: [OWNER] } },
    dependencies: { planCatalog: testPlanCatalog() },
  });
  await api.postgres.exec(
    `insert into auth.users (id, email) values ('${OWNER}', 'owner@example.com')`,
  );
});
afterAll(() => api.close());

const get = async (user: string, url: string) => {
  const answer = await api.call(user, 'GET', url);
  expect(answer.statusCode, answer.body).toBe(200);
  return answer.json();
};
const add = (user: string, id: string, body?: unknown) =>
  api.call(user, 'POST', `${PLANS}/${id}/add`, body);
const idsOf = async (user: string, query = '') =>
  (await get(user, `${PLANS}${query}`)).plans.map((plan: { id: string }) => plan.id);
const ownedBy = async (user: string) =>
  (await get(user, PLANS)).plans
    .filter((plan: { is_owned: boolean }) => plan.is_owned)
    .map((plan: { id: string; owned_program_id: string | null }) => [
      plan.id,
      plan.owned_program_id,
    ]);
const exercise = (id: string, data: Record<string, unknown>) => ({
  id,
  updated_at: T(0),
  data: { name: id, primary_muscles: ['Lats'], equipment: [], source: 'own', ...data },
});

describe('the list of ready-made plans', () => {
  it('has what everyone may have, in the order of the app, with what it is chosen by', async () => {
    const user = await api.newUser();
    expect(await idsOf(user)).toEqual(['waves', 'starter-2', 'folder-2', 'push']);
    const [waves, starter, , push] = (await get(user, PLANS)).plans;
    expect(waves).toMatchObject({
      ...{ form: 'program', type: 'program', weeks: 3, days_per_week: { fewest: 1, most: 1 } },
      ...{ is_owned: false, owned_program_id: null, visibility: 'everyone' },
    });
    expect(starter).toMatchObject({ form: 'starter_program', weeks: 2, levels: ['beginner'] });
    expect(push).toMatchObject({ form: 'starter_routine', days_per_week: null, weeks: 0 });
  });

  it('is filtered by several values at once, and refuses one it does not know', async () => {
    const user = await api.newUser();
    expect(await idsOf(user, '?type=program,routines&days=2')).toEqual(['starter-2', 'folder-2']);
    expect(await idsOf(user, '?q=two%20DAYS&level=beginner&audience=women')).toEqual(['starter-2']);
    for (const wrong of ['type=meal', 'days=9', 'level=elite', 'audience=dogs'])
      expect((await api.call(user, 'GET', `${PLANS}?${wrong}`)).statusCode, wrong).toBe(400);
    expect((await api.anonymous('GET', PLANS)).statusCode).toBe(401);
  });
});

describe("the owner's plans", () => {
  it('are there for the accounts the server names, listed once added', async () => {
    const others = ['starter-2', 'folder-2', 'secret-folder', 'push'];
    expect(await idsOf(OWNER)).toEqual(['waves', ...others]);
    expect(await idsOf(OWNER, '?q=secret&type=program')).toEqual([]);
    // Asked for by its id it is there.
    expect((await get(OWNER, `${PLANS}/secret`)).name).toBe('Secret');
    expect((await add(OWNER, 'secret')).json()).toMatchObject({ outcome: 'started' });

    // What the lifter has is what they find, not its public copy.
    expect(await idsOf(OWNER)).toEqual(['secret', ...others]);
    expect(await idsOf(OWNER, '?q=waves')).toEqual([]);
    expect((await get(OWNER, `${PLANS}/waves`)).name).toBe('Waves');
  });

  it('do not exist for anybody else, whatever they ask', async () => {
    const user = await api.newUser();
    const missing = await api.call(user, 'GET', `${PLANS}/nothing`);
    for (const id of ['secret', 'secret-folder']) {
      const read = await api.call(user, 'GET', `${PLANS}/${id}`);
      const added = await add(user, id);
      const one = await add(user, id, { routine: 'd1' });
      for (const answer of [read, added, one]) {
        expect(answer.statusCode).toBe(404);
        expect({ ...answer.json(), request_id: '' }).toEqual({ ...missing.json(), request_id: '' });
      }
      expect(await idsOf(user, '?q=secret')).toEqual([]);
    }
    expect((await get(user, '/v1/programs')).programs).toEqual([]);
  });
});

describe('one plan', () => {
  it('shows one week, the exercises it has and what may be done instead', async () => {
    const user = await api.newUser();
    const plan = await get(user, `${PLANS}/waves?week=2`);
    expect(plan.week_list.map((week: { kind: string }) => week.kind)).toEqual([
      ...['normal', 'normal', 'deload'],
    ]);
    expect(plan.week).toMatchObject({ number: 2, kind: 'normal' });
    const [day, rest] = plan.week.days;
    expect(day.slots[0]).toMatchObject({ id: 'a', exercise: 'cable-curl' });
    expect(day.slots[1].sets).toEqual([{ reps: '5', percent: '80' }]);
    expect(rest).toEqual({ id: 'rest', name: 'Rest', slots: [] });
    expect(plan.exercises.map((each: { id: string }) => each.id)).toEqual([
      ...['cable-curl', 'row', 'plank', 'curl'],
    ]);
    expect(plan.exercises[1]).toMatchObject({ name: 'Row', note: 'Pull to the hip' });
    expect(plan.exercises[1].substitution_ids).toEqual(['pulldown']);
    expect((await api.call(user, 'GET', `${PLANS}/waves?week=4`)).statusCode).toBe(404);
  });

  it('is the routines of a folder, and a starter plan with exercises of the library', async () => {
    const user = await api.newUser();
    const folder = await get(user, `${PLANS}/folder-2`);
    expect(folder.week.days.map((day: { name: string }) => day.name)).toEqual([
      ...['Pull #1', 'Pull #2'],
    ]);
    expect(folder.techniques[0]).toMatchObject({ id: 'myo', name: 'Myo-reps' });
    const push = await get(user, `${PLANS}/push`);
    expect(push.exercises[0]).toMatchObject({ id: 'lib.0025', library_id: '0025' });
    expect(push.exercises[0].name).not.toBe('lib.0025');
  });
});

describe('adding a program', () => {
  it('starts it for a lifter who follows none, and once only', async () => {
    const user = await api.newUser();
    const first = await add(user, 'waves');
    expect(first.statusCode, first.body).toBe(201);
    expect(first.json()).toEqual({
      ...{ outcome: 'started', program_id: 'waves', folder_id: null, routine_ids: [] },
      exercises: 5,
    });
    const program = await get(user, '/v1/programs/waves');
    expect(program.document).toEqual(shared.programs[0]!.program);
    expect(program.original).toEqual(program.document);
    expect(program.run).toMatchObject({ is_active: true, cycle: 1 });
    expect((await get(user, '/v1/plan/today')).program.program_id).toBe('waves');

    await api.call(user, 'PATCH', '/v1/programs/waves', { name: 'Mine' });
    const again = await add(user, 'waves');
    expect(again.statusCode).toBe(200);
    expect(again.json()).toMatchObject({ outcome: 'already_owned', program_id: 'waves' });
    expect((await get(user, '/v1/programs/waves')).name).toBe('Mine');
    expect(await ownedBy(user)).toEqual([['waves', 'waves']]);
  });

  it('gives the plan anew, and starts it, after the lifter deleted theirs', async () => {
    const user = await api.newUser();
    await add(user, 'waves');
    await api.call(user, 'PATCH', '/v1/programs/waves', { name: 'Mine' });
    await api.call(user, 'DELETE', '/v1/program-runs/waves');
    await api.call(user, 'DELETE', '/v1/programs/waves');
    expect(await ownedBy(user)).toEqual([]);
    expect((await add(user, 'waves')).json()).toMatchObject({ outcome: 'started', exercises: 0 });
    const anew = await get(user, '/v1/programs/waves');
    expect(anew).toMatchObject({ name: 'Waves', changes: [], run: { cycle: 1, is_active: true } });
  });

  it('knows the copy stored under a former id', async () => {
    const user = await api.newUser();
    const document = { id: 'old-waves', name: 'Waves', days: [] };
    await api.call(user, 'POST', '/v1/programs', { document });
    expect((await add(user, 'waves')).json()).toMatchObject({
      ...{ outcome: 'already_owned', program_id: 'old-waves' },
    });
  });

  it('stands next to the program the lifter follows', async () => {
    const user = await api.newUser();
    const starter = (await add(user, 'starter-2')).json();
    expect(starter).toMatchObject({ outcome: 'started', exercises: 0 });
    expect(starter.program_id).toMatch(/^own\./);
    const own = await get(user, `/v1/programs/${starter.program_id as string}`);
    expect(own.original).toBeNull();
    expect(own.document.days[0].origin).toBe('starter-2');
    expect((await add(user, 'waves')).json().outcome).toBe('added');
    const again = (await add(user, 'starter-2')).json();
    expect(again.outcome).toBe('added');
    expect(again.program_id).not.toBe(starter.program_id);
    const { runs } = await get(user, '/v1/program-runs');
    expect(runs.filter((run: { is_active: boolean }) => run.is_active)).toMatchObject([
      { program_id: starter.program_id },
    ]);
  });

  it("leaves the lifter's exercises alone and lets the slots say what the plan means", async () => {
    const user = await api.newUser();
    const [, , { known, program, exercises }] = shared.programs as unknown as [
      unknown,
      unknown,
      {
        known: { id: string; note: string | null; subs: string[] }[];
        program: unknown;
        exercises: string[];
      },
    ];
    await device(api, user).push({
      exercises: known.map(({ id, note, subs }) =>
        exercise(id, { note, substitution_ids: subs, video_url: 'https://example.test/mine' }),
      ),
    });
    expect((await add(user, 'waves')).json().exercises).toBe(exercises.length);
    expect((await get(user, '/v1/programs/waves')).document).toEqual(program);
    const row = await get(user, '/v1/exercises/row');
    expect(row).toMatchObject({ note: 'My own cue', video_url: 'https://example.test/mine' });
  });
});

describe('adding routines', () => {
  it('puts a folder after the others, a new copy each time', async () => {
    const user = await api.newUser();
    await api.call(user, 'POST', '/v1/routines', { name: 'Mine', slots: [] });
    const first = await add(user, 'folder-2');
    expect(first.statusCode, first.body).toBe(201);
    expect(first.json()).toMatchObject({ outcome: 'added', program_id: null, exercises: 5 });
    const second = (await add(user, 'folder-2')).json();
    expect(second.exercises).toBe(0);
    const { folders } = await get(user, '/v1/routine-folders');
    expect(folders).toMatchObject([
      { name: 'Pull 2x', id: first.json().folder_id, routine_ids: first.json().routine_ids },
      { name: 'Pull 2x (2)', routine_ids: second.routine_ids },
    ]);
    const { routines } = await get(user, '/v1/routines');
    expect(routines.map((routine: { name: string }) => routine.name)).toEqual([
      ...['Mine', 'Pull #1', 'Pull #2', 'Pull #1', 'Pull #2'],
    ]);
    expect(routines[1].document).toMatchObject({
      ...{ origin: 'folder-2', note: 'Rest two days after it.' },
      slots: [{ note: 'Pull to the hip' }, { subs: [] }, { note: 'Hold it\n\nSlow' }],
    });
    expect(await ownedBy(user)).toEqual([['folder-2', null]]);
  });

  it('puts one routine of a folder in no folder and says where it is from', async () => {
    const user = await api.newUser();
    const one = await add(user, 'folder-2', { routine: 'd2' });
    expect(one.json()).toMatchObject({ folder_id: null, exercises: 1 });
    const [id] = one.json().routine_ids;
    const routine = await get(user, `/v1/routines/${id as string}`);
    expect(routine).toMatchObject({ name: 'Pull #2', folder_id: null });
    expect(routine.document.note).toBe('Pull 2x');
    await add(user, 'folder-2', { routine: 'd2' });
    const names = (await get(user, '/v1/routines')).routines.map((r: { name: string }) => r.name);
    expect(names).toEqual(['Pull #2', 'Pull #2 (2)']);
    expect((await add(user, 'folder-2', { routine: 'd7' })).statusCode).toBe(404);
    const program = await add(user, 'waves', { routine: 'd1' });
    expect([program.statusCode, program.json().code]).toEqual([400, 'not_a_folder']);
  });

  it('makes a starter routine the lifter’s own', async () => {
    const user = await api.newUser();
    const { routine_ids } = (await add(user, 'push', {})).json();
    const routine = await get(user, `/v1/routines/${routine_ids[0] as string}`);
    expect(routine.document).toMatchObject({ name: 'Push', origin: 'push' });
    expect(await ownedBy(user)).toEqual([['push', null]]);
    await api.call(user, 'DELETE', `/v1/routines/${routine_ids[0] as string}`);
    expect(await ownedBy(user)).toEqual([]);
  });

  it('reaches the device by sync like any other write', async () => {
    const user = await api.newUser();
    await add(user, 'folder-2');
    const rows = await device(api, user).pullAll();
    expect(rows.routine_folders).toHaveLength(1);
    expect(rows.routines).toHaveLength(2);
    expect(rows.exercises).toHaveLength(5);
  });
});

describe('who may add', () => {
  it('a key that only reads may look and not add', async () => {
    const user = await api.newUser();
    const make = async (scopes: string[]) =>
      (await api.call(user, 'POST', '/v1/api-keys', { name: 'k', scopes })).json().key as string;
    const reader = await make(['read']);
    expect((await api.withKey(reader, 'GET', PLANS)).statusCode).toBe(200);
    const refused = await api.withKey(reader, 'POST', `${PLANS}/push/add`, {});
    expect([refused.statusCode, refused.json().code]).toEqual([403, 'insufficient_scope']);
    const writer = await make(['read', 'write']);
    expect((await api.withKey(writer, 'POST', `${PLANS}/push/add`)).statusCode).toBe(201);
  });

  it('a coach adds for the client, who may not while the coach manages the plan', async () => {
    const { coach, client } = await coaching.linkedPair();
    const own = await coaching.as(client, 'POST', `${PLANS}/waves/add`);
    expect([own.statusCode, own.json().code]).toEqual([403, 'managed_by_coach']);
    const added = await coaching.as(coach, 'POST', `${PLANS}/waves/add`, undefined, client);
    expect(added.statusCode, added.body).toBe(201);
    expect(await ownedBy(client)).toEqual([['waves', 'waves']]);
    expect(await ownedBy(coach)).toEqual([]);
  });
});
