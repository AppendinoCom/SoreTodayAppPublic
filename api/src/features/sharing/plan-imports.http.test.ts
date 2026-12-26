import { readFileSync } from 'node:fs';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';

let api: TestApi;
let limited: TestApi;
const coaching = coachingClient(() => api);
const fixture = (name: string): Record<string, unknown> =>
  JSON.parse(
    readFileSync(new URL(`../../../../fixtures/plan-files/${name}`, import.meta.url), 'utf8'),
  );

beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-21T08:00:00Z') });
  limited = await startTestApi({
    config: { rateLimit: { perKeyPerMinute: 100, perUserPerMinute: 100, publicPerMinute: 2 } },
  });
});
afterAll(async () => {
  await api.close();
  await limited.close();
});

/** An author with a folder of routines shared on a link; returns the slug. */
async function sharedFolder(): Promise<string> {
  const author = await api.newUser();
  const imported = await api.call(author, 'POST', '/v1/plan-imports', {
    plan: fixture('routines-folder.json'),
  });
  expect(imported.statusCode, imported.body).toBe(201);
  const created = await api.call(author, 'POST', '/v1/shares', {
    source: { folder_id: 'folder-home' },
    listed: true,
  });
  expect(created.statusCode, created.body).toBe(201);
  return created.json().slug;
}

describe('taking plans in', () => {
  it('copies a share into an account once; adding again updates the same copy', async () => {
    const slug = await sharedFolder();
    const taker = await api.newUser();
    await api.call(taker, 'POST', '/v1/routines', { id: 'mine', name: 'Mine' });
    const first = await api.call(taker, 'POST', '/v1/plan-imports', { share: slug });
    expect(first.statusCode, first.body).toBe(201);
    expect(first.json()).toMatchObject({
      programs: 0,
      routines: 2,
      folders: 1,
      exercises: 1,
      routine_ids: [`s.${slug}.routine-home-full`, `s.${slug}.routine-core`],
      folder_ids: [`s.${slug}.folder-home`],
    });
    const again = (await api.call(taker, 'POST', '/v1/plan-imports', { share: slug })).json();
    expect(again.exercises).toBe(0);
    const routines = (await api.call(taker, 'GET', '/v1/routines')).json().routines;
    expect(routines.map((r: { id: string; sort_order: number }) => [r.id, r.sort_order])).toEqual([
      ['mine', 0],
      [`s.${slug}.routine-home-full`, 3],
      [`s.${slug}.routine-core`, 4],
    ]);
    const folder = (
      await api.call(taker, 'GET', `/v1/routine-folders/s.${slug}.folder-home`)
    ).json();
    expect(folder).toMatchObject({
      name: 'Home',
      routine_ids: routines.slice(1).map((r: { id: string }) => r.id),
    });
    const towel = await api.call(taker, 'GET', '/v1/exercises/own.towel-row');
    expect(towel.statusCode, towel.body).toBe(200);
  });

  it('takes a plan file in and writes one out as the app does', async () => {
    const user = await api.newUser();
    const program = fixture('program.json');
    const imported = await api.call(user, 'POST', '/v1/plan-imports', { plan: program });
    expect(imported.json()).toMatchObject({
      programs: 1,
      exercises: 2,
      program_ids: ['own.upper-lower'],
    });
    const file = await api.call(user, 'GET', '/v1/plan-file?program=own.upper-lower');
    expect(file.statusCode, file.body).toBe(200);
    expect({ ...file.json(), exportedAt: program['exportedAt'] }).toEqual(program);
    const routines = await api.call(user, 'GET', '/v1/plan-file?routines=nope');
    expect(routines.statusCode).toBe(404);
    const both = await api.call(user, 'GET', '/v1/plan-file?program=a&folder=b');
    expect(both.json().code).toBe('invalid_plan_query');
  });

  it('refuses what is not a plan, saying why', async () => {
    const user = await api.newUser();
    const refusal = async (plan: unknown) =>
      (await api.call(user, 'POST', '/v1/plan-imports', { plan })).json().code;
    expect(await refusal({ format: 'soretoday.backup', version: 3 })).toBe('plan_is_backup');
    expect(await refusal({ name: 'x' })).toBe('not_a_plan');
    expect(await refusal({ ...fixture('program.json'), version: 9 })).toBe('plan_newer_version');
    const neither = await api.call(user, 'POST', '/v1/plan-imports', {});
    expect(neither.json().code).toBe('invalid_plan_import');
    const gone = await api.call(user, 'POST', '/v1/plan-imports', { share: 'zzzzzzzzzz' });
    expect(gone.statusCode).toBe(404);
  });

  it('takes in a program of the old Sore Today, each time as a new one', async () => {
    const user = await api.newUser();
    const legacy = (
      JSON.parse(
        readFileSync(new URL('../../../../fixtures/legacy-program.json', import.meta.url), 'utf8'),
      ) as { cases: { legacy: Record<string, unknown> }[] }
    ).cases[0]!.legacy;
    const first = await api.call(user, 'POST', '/v1/plan-imports', { legacy });
    expect(first.statusCode, first.body).toBe(201);
    expect(first.json()).toMatchObject({
      programs: 1,
      exercises: 3,
      program_ids: ['two-weeks'],
      warnings: ['Unknown weekday "Someday" in the schedule'],
    });
    const again = await api.call(user, 'POST', '/v1/plan-imports', { legacy });
    expect(again.json()).toMatchObject({ exercises: 0, program_ids: ['two-weeks-2'] });
    const saved = await api.call(user, 'GET', '/v1/programs/two-weeks');
    expect(saved.json().document.weeks[1].kind).toBe('deload');
    const wrong = await api.call(user, 'POST', '/v1/plan-imports', { legacy: { name: 'New' } });
    expect(wrong.statusCode).toBe(400);
    expect(wrong.json().code).toBe('not_a_plan');
  });

  it("tells a managed client their coach manages the plan; the coach adds it to the client's", async () => {
    const slug = await sharedFolder();
    const { coach, client } = await coaching.linkedPair();
    const own = await coaching.as(client, 'POST', '/v1/plan-imports', { share: slug });
    expect(own.statusCode).toBe(403);
    expect(own.json().code).toBe('managed_by_coach');
    const forClient = await coaching.as(coach, 'POST', '/v1/plan-imports', { share: slug }, client);
    expect(forClient.statusCode, forClient.body).toBe(201);
    const routines = (await coaching.as(client, 'GET', '/v1/routines')).json().routines;
    expect(routines).toHaveLength(2);
    const coachOwn = await coaching.as(coach, 'POST', '/v1/plan-imports', { share: slug });
    expect(coachOwn.statusCode).toBe(201);
  });
});

describe('public reading limits', () => {
  it('limits each address and leaves others alone', async () => {
    const read = (ip: string) =>
      limited.app.inject({ method: 'GET', url: '/v1/public/shares', remoteAddress: ip });
    expect((await read('10.0.0.1')).statusCode).toBe(200);
    expect((await read('10.0.0.1')).statusCode).toBe(200);
    const third = await read('10.0.0.1');
    expect(third.statusCode).toBe(429);
    expect(third.headers['retry-after']).toBeDefined();
    expect((await read('10.0.0.2')).statusCode).toBe(200);
  });
});
