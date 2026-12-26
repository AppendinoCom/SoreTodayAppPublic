import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
const { as, linkedPair } = coachingClient(() => api);
beforeAll(async () => {
  // Monday of a new calendar week (UTC, weeks from Monday: the lifter sent no calendar).
  api = await startTestApi({ now: tickingClock('2026-12-21T09:00:00Z') });
});
afterAll(() => api.close());

const day = (id: string) => ({
  id,
  name: `Day ${id.slice(1)}`,
  slots: [{ id: `${id}.a`, exercise: 'lib.0002', sets: [{ x: 3, reps: '8' }] }],
});
const program = {
  id: 'p',
  name: 'Four a week',
  days: [day('d1'), day('d2'), day('d3'), day('d4')],
  weeks: [{}, {}, {}],
};

/** Three days of week 1 trained last week; the fourth is left. */
async function ownersWeek(user: string, client?: string) {
  const created = await as(user, 'POST', '/v1/programs', { document: program }, client);
  expect(created.statusCode, created.body).toBe(201);
  const run = { program_id: 'p', start_day: '2026-12-14' };
  expect((await as(user, 'POST', '/v1/program-runs', run, client)).statusCode).toBe(200);
  const target = client ?? user;
  await device(api, target).push({
    workouts: [
      ['w1', '2026-12-14', 'd1'],
      ['w2', '2026-12-15', 'd2'],
      ['w3', '2026-12-17', 'd3'],
    ].map(([id, date, dayId]) => ({
      id,
      updated_at: `${date}T18:00:00.000000Z`,
      data: {
        started_at: `${date}T17:00:00.000000Z`,
        completed_at: `${date}T18:00:00.000000Z`,
        program_id: 'p',
        cycle: 1,
        week_number: 1,
        day_id: dayId,
      },
    })),
  });
}

const today = async (user: string) =>
  (await api.call(user, 'GET', '/v1/plan/today?day=2026-12-21')).json().program;
const statusOf = (
  days: { weeks: { days: { day_id: string; status: string }[] }[] },
  w: number,
  d: string,
) => days.weeks[w - 1]?.days.find((x) => x.day_id === d)?.status;

describe('skipping days of a program run', () => {
  it('asks about the leftover of last week, skips it, and takes the skip back', async () => {
    const user = await api.newUser();
    await ownersWeek(user);
    expect(await today(user)).toMatchObject({
      week_number: 1,
      day_id: 'd4',
      leftover: {
        week_number: 1,
        days: [{ week_number: 1, day_id: 'd4', day_name: 'Day 4' }],
        next_week_day: { week_number: 2, day_id: 'd1', day_name: 'Day 1' },
        prompt: 'ask',
      },
    });

    const skipped = await api.call(user, 'POST', '/v1/program-runs/p/skip', {
      week_number: 1,
      day_id: 'd4',
      scope: 'rest_of_week',
    });
    expect(skipped.statusCode, skipped.body).toBe(200);
    expect(skipped.json()).toMatchObject({
      skipped: [{ week_number: 1, day_id: 'd4' }],
      next: { week_number: 2, day_id: 'd1' },
      leftover: null,
    });
    expect(statusOf(skipped.json(), 1, 'd4')).toBe('skipped');
    expect(await today(user)).toMatchObject({ week_number: 2, day_id: 'd1', leftover: null });

    const done = await api.call(user, 'POST', '/v1/program-runs/p/skip', {
      week_number: 1,
      day_id: 'd3',
    });
    expect(done.statusCode).toBe(409);

    const undone = await api.call(user, 'POST', '/v1/program-runs/p/unskip', {
      days: [{ week_number: 1, day_id: 'd4' }],
      carry_on: false,
    });
    expect(undone.json()).toMatchObject({ next: { day_id: 'd4' }, leftover: { prompt: 'ask' } });
  });

  it('says since when the program waits, and how much of the cycle is trained', async () => {
    const user = await api.newUser();
    await ownersWeek(user);
    const running = { paused: false, paused_at: null, starts_on: null };
    expect(await today(user)).toMatchObject({ ...running, days_done: 3, days_total: 12 });
    await api.call(user, 'PATCH', '/v1/program-runs/p', { paused: true });
    const paused = await today(user);
    expect(paused).toMatchObject({ paused: true, starts_on: null });
    expect(paused.paused_at).toMatch(/^2026-12-21T/);
  });

  it('waits for the day it begins on, until it is begun at once', async () => {
    const user = await api.newUser();
    await as(user, 'POST', '/v1/programs', { document: program });
    await as(user, 'POST', '/v1/program-runs', { program_id: 'p', start_day: '2026-12-28' });
    const days = async () => (await api.call(user, 'GET', '/v1/program-runs/p/days')).json();
    expect(await today(user)).toMatchObject({ paused: false, starts_on: '2026-12-28' });
    expect(await days()).toMatchObject({ paused: false, starts_on: '2026-12-28' });
    await api.call(user, 'PATCH', '/v1/program-runs/p', { paused: false });
    expect(await today(user)).toMatchObject({ starts_on: null });
    expect(await days()).toMatchObject({ starts_on: null });
  });

  it('starts the next week by itself when the lifter chose so, until a day is done anyway', async () => {
    const user = await api.newUser();
    await ownersWeek(user);
    await api.call(user, 'PATCH', '/v1/settings', {
      changes: { 'program.weekLeftover': 'next_week' },
    });
    expect(await today(user)).toMatchObject({
      week_number: 2,
      day_id: 'd1',
      leftover: { week_number: 1, prompt: 'skip_rest' },
    });
    const days = (await api.call(user, 'GET', '/v1/program-runs/p/days')).json();
    expect(statusOf(days, 1, 'd4')).toBe('skipped');
    expect(statusOf(days, 2, 'd1')).toBe('up_next');

    const anyway = await api.call(user, 'POST', '/v1/program-runs/p/unskip', {
      days: [{ week_number: 1, day_id: 'd4' }],
    });
    expect(anyway.json()).toMatchObject({ next: { week_number: 1, day_id: 'd4' } });
    expect(await today(user)).toMatchObject({ day_id: 'd4', leftover: { prompt: 'none' } });
    const answer = (await api.call(user, 'GET', '/v1/settings'))
      .json()
      .settings.find((s: { key: string }) => s.key === 'program.weekLeftoverAnswer');
    expect(answer.value).toEqual({ key: 'p:1:1', answer: 'carry_on', day: '2026-12-21' });
  });

  it("is the lifter's own choice: a managed client skips, and the coach skips for the client", async () => {
    const { coach, client } = await linkedPair();
    await ownersWeek(coach, client);
    const own = await api.call(client, 'POST', '/v1/program-runs/p/skip', {
      week_number: 1,
      day_id: 'd4',
    });
    expect(own.statusCode, own.body).toBe(200);
    const byCoach = await as(
      coach,
      'POST',
      '/v1/program-runs/p/skip',
      { week_number: 2, day_id: 'd1' },
      client,
    );
    expect(byCoach.statusCode, byCoach.body).toBe(200);
    expect(byCoach.json().next).toMatchObject({ week_number: 2, day_id: 'd2' });
    const runs = (await device(api, client).pullAll()).program_runs ?? [];
    expect((runs[0]?.data?.['skipped_days'] as { day_id: string }[]).map((s) => s.day_id)).toEqual([
      'd4',
      'd1',
    ]);
  });
});

describe('moving up next to a day', () => {
  const move = (user: string, week: number, dayId: string) =>
    api.call(user, 'POST', '/v1/program-runs/p/next', { week_number: week, day_id: dayId });

  it('holds until a workout is started, and refuses a day done or up next already', async () => {
    const user = await api.newUser();
    await ownersWeek(user);
    const moved = await move(user, 2, 'd3');
    expect(moved.statusCode, moved.body).toBe(200);
    expect(moved.json()).toMatchObject({
      next: { week_number: 2, day_id: 'd3' },
      logged_workouts: 3,
    });
    expect(await today(user)).toMatchObject({ week_number: 2, day_id: 'd3' });
    for (const [week, dayId] of [
      [2, 'd3'],
      [1, 'd1'],
      [1, 'nope'],
    ] as const)
      expect((await move(user, week, dayId)).json().code).toBe('not_movable');
  });

  it('takes a skipped day back and answers what was left of its week', async () => {
    const user = await api.newUser();
    await ownersWeek(user);
    const skip = { week_number: 1, day_id: 'd4', scope: 'rest_of_week' };
    await api.call(user, 'POST', '/v1/program-runs/p/skip', skip);
    const moved = (await move(user, 1, 'd4')).json();
    expect(moved.next).toMatchObject({ week_number: 1, day_id: 'd4' });
    expect(statusOf(moved, 1, 'd4')).toBe('up_next');
    expect(moved.leftover).toMatchObject({ prompt: 'none' });
  });
});
