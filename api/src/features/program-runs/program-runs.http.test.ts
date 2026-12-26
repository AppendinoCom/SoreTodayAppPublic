import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
const { as, linkedPair } = coachingClient(() => api);
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

const documentOf = (id: string, name: string) => ({
  id,
  name,
  days: [
    {
      id: 'day-1',
      name: 'Push',
      slots: [{ id: `${id}.1`, exercise: 'lib.0002', sets: [{ x: 3, reps: '8-10', rir: 2 }] }],
    },
  ],
  weeks: [{ label: 'Week 1' }, { label: 'Week 2' }],
});

async function withPrograms(user: string, client?: string) {
  for (const [id, name] of [
    ['p1', 'PPL'],
    ['p2', 'Upper Lower'],
  ] as const) {
    const created = await as(
      user,
      'POST',
      '/v1/programs',
      { document: documentOf(id, name) },
      client,
    );
    expect(created.statusCode, created.body).toBe(201);
  }
}

describe('program runs', () => {
  it('start, switch, pause and stop, with one active run at a time', async () => {
    const user = await api.newUser();
    await withPrograms(user);
    const started = await api.call(user, 'POST', '/v1/program-runs', {
      program_id: 'p1',
      start_day: '2026-12-28',
    });
    expect(started.statusCode, started.body).toBe(200);
    expect(started.json()).toMatchObject({
      program_id: 'p1',
      program_name: 'PPL',
      cycle: 1,
      is_active: true,
      started_at: '2026-12-28T00:00:00.000000Z',
    });
    await api.call(user, 'POST', '/v1/program-runs', { program_id: 'p2' });
    const runs = (await api.call(user, 'GET', '/v1/program-runs')).json().runs;
    expect(
      runs.map((r: { program_id: string; is_active: boolean }) => [r.program_id, r.is_active]),
    ).toEqual([
      ['p2', true],
      ['p1', false],
    ]);
    const restarted = await api.call(user, 'POST', '/v1/program-runs', {
      program_id: 'p1',
      restart: true,
    });
    expect(restarted.json()).toMatchObject({ cycle: 2, is_active: true });
    const paused = await api.call(user, 'PATCH', '/v1/program-runs/p1', { paused: true });
    expect(paused.json().paused_at).not.toBeNull();
    expect((await api.call(user, 'DELETE', '/v1/program-runs/p1')).statusCode).toBe(204);
    const pulled = await device(api, user).pullAll();
    expect(pulled.program_runs?.every((row) => row.data?.is_active === false)).toBe(true);
  });

  it('are started for a client by their coach', async () => {
    const { coach, client } = await linkedPair();
    await withPrograms(coach, client);
    const started = await as(coach, 'POST', '/v1/program-runs', { program_id: 'p2' }, client);
    expect(started.statusCode, started.body).toBe(200);
    const own = (await api.call(client, 'GET', '/v1/program-runs')).json().runs;
    expect(own[0]).toMatchObject({ program_id: 'p2', is_active: true });
    const missing = await api.call(client, 'POST', '/v1/program-runs', { program_id: 'nope' });
    expect(missing.statusCode).toBe(404);
  });
});

describe('the cycles of a run', () => {
  const logged = async (user: string, cycles: readonly number[]) => {
    await withPrograms(user);
    await api.call(user, 'POST', '/v1/program-runs', { program_id: 'p1' });
    const workouts = cycles.map((cycle, index) => ({
      id: `w${index}`,
      updated_at: '2026-12-01T18:00:00.000000Z',
      data: {
        started_at: '2026-12-01T17:00:00.000000Z',
        completed_at: index === 0 ? '2026-12-01T18:00:00.000000Z' : null,
        ...{ program_id: 'p1', cycle, week_number: 1, day_id: 'day-1' },
      },
    }));
    await device(api, user).push({ workouts });
  };
  const workoutsOf = async (user: string) =>
    (await api.call(user, 'GET', '/v1/workouts')).json().workouts as { id: string }[];

  it('go on past every cycle that has a log, and keep the log', async () => {
    const user = await api.newUser();
    await logged(user, [1, 3]);
    const next = await api.call(user, 'POST', '/v1/program-runs/p1/cycles');
    expect(next.statusCode, next.body).toBe(200);
    expect(next.json()).toMatchObject({ cycle: 4, is_active: true, next_day_id: null });
    expect(await workoutsOf(user)).toHaveLength(2);
    const again = { program_id: 'p1', restart: true };
    expect((await api.call(user, 'POST', '/v1/program-runs', again)).json().cycle).toBe(5);
  });

  it('start over without the log of the cycle named, and only of that one', async () => {
    const user = await api.newUser();
    await logged(user, [1, 1, 3]);
    await api.call(user, 'POST', '/v1/program-runs/p1/skip', { week_number: 2, day_id: 'day-1' });
    const restart = (cycle: number) =>
      api.call(user, 'POST', '/v1/program-runs/p1/restart', { cycle });
    expect((await restart(2)).json()).toMatchObject({ code: 'other_cycle' });
    expect(await workoutsOf(user)).toHaveLength(3);
    const over = await restart(1);
    expect(over.statusCode, over.body).toBe(200);
    expect(over.json()).toMatchObject({ cycle: 1, deleted_workouts: 2, skipped_days: [] });
    expect((await workoutsOf(user)).map(({ id }) => id)).toEqual(['w2']);
  });

  it('are started over by the lifter alone, not by the coach', async () => {
    const { coach, client } = await linkedPair();
    await withPrograms(coach, client);
    await as(coach, 'POST', '/v1/program-runs', { program_id: 'p1' }, client);
    const restart = (user: string, forClient?: string) =>
      as(user, 'POST', '/v1/program-runs/p1/restart', { cycle: 1 }, forClient);
    expect((await restart(coach, client)).json()).toMatchObject({ code: 'own_only' });
    expect((await restart(client)).statusCode).toBe(200);
    const next = await as(coach, 'POST', '/v1/program-runs/p1/cycles', undefined, client);
    expect(next.json()).toMatchObject({ cycle: 2 });
  });

  it('begin now when a run that starts later is gone on with', async () => {
    const user = await api.newUser();
    await withPrograms(user);
    const later = { program_id: 'p1', start_day: '2027-03-01' };
    await api.call(user, 'POST', '/v1/program-runs', later);
    const now = await api.call(user, 'PATCH', '/v1/program-runs/p1', { paused: false });
    expect(now.json().started_at < '2027-03-01').toBe(true);
  });
});

describe('giving a plan to several clients', () => {
  it("copies the coach's program into every client, and refuses someone who is not a client", async () => {
    const first = await linkedPair();
    const coach = first.coach;
    await withPrograms(coach);
    const second = await api.newUser();
    const asked = await api.call(coach, 'POST', '/v1/coach/assign', {
      program: 'p1',
      client_ids: [first.client, second],
    });
    expect(asked.statusCode).toBe(404);
    const given = await api.call(coach, 'POST', '/v1/coach/assign', {
      program: 'p1',
      client_ids: [first.client],
    });
    expect(given.statusCode, given.body).toBe(200);
    expect(given.json().results[0]).toMatchObject({ client_user_id: first.client, programs: 1 });
    const theirs = (await api.call(first.client, 'GET', '/v1/programs')).json().programs;
    expect(theirs.map((p: { name: string }) => p.name)).toEqual(['PPL']);
  });
});
