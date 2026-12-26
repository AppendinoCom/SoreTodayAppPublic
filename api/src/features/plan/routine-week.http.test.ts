import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';
import type { RoutineWeekView } from './routine-week.schemas.js';

let api: TestApi;
let at = 0;
const itIs = (moment: string) => {
  at = Date.parse(moment);
};
const { as, linkedPair } = coachingClient(() => api);
beforeAll(async () => {
  itIs('2026-12-09T08:00:00Z');
  api = await startTestApi({ now: () => new Date(at++) });
});
afterAll(() => api.close());

const MONDAY = '2026-12-07';
const WEDNESDAY = '2026-12-09';
const FRIDAY = '2026-12-11';
const SATURDAY = '2026-12-12';

type Method = Parameters<TestApi['call']>[1];

async function call(user: string, method: Method, path: string, body?: unknown, status = 200) {
  const response = await api.call(user, method, `/v1/routine-week${path}`, body);
  expect(response.statusCode, response.body).toBe(status);
  return response.json() as RoutineWeekView & { code?: string };
}

async function routine(user: string, name: string): Promise<string> {
  const slots = [{ id: 'a', exercise: 'lib.0002', sets: [{ x: 3, reps: '8' }] }];
  const made = await api.call(user, 'POST', '/v1/routines', { name, document: { slots } });
  expect(made.statusCode, made.body).toBe(201);
  return (made.json() as { id: string }).id;
}

/** Push every Wednesday and Pull every Friday. */
async function lifter() {
  const user = await api.newUser();
  const push = await routine(user, 'Push');
  const pull = await routine(user, 'Pull');
  await call(user, 'PUT', '/weekdays/3', { routine_id: push });
  const week = await call(user, 'PUT', '/weekdays/5', { routine_id: pull });
  return { user, push, pull, week };
}

const names = (week: RoutineWeekView) => week.days.map((day) => day.routine_name);

describe('the week of routines', () => {
  it('starts empty and holds a routine for each weekday', async () => {
    itIs('2026-12-09T08:00:00Z');
    const empty = await call(await api.newUser(), 'GET', '');
    expect(empty).toMatchObject({ is_managed: false, follows_program: false, has_moves: false });
    expect(empty.weekdays.every(({ routine_id }) => routine_id === null)).toBe(true);

    const { user, week } = await lifter();
    expect(names(week)).toEqual([null, null, 'Push', null, 'Pull', null, null]);
    expect(week.weekdays[2]).toMatchObject({ weekday: 3, routine_name: 'Push' });
    const rested = await call(user, 'PUT', '/weekdays/3', { routine_id: null });
    expect(names(rested)).toEqual([null, null, null, null, 'Pull', null, null]);
    await call(user, 'PUT', '/weekdays/3', { routine_id: 'gone' }, 404);
    await call(user, 'PUT', '/weekdays/8', { routine_id: null }, 400);
  });

  it('is the same rows the app keeps', async () => {
    const { user, push, pull } = await lifter();
    await call(user, 'POST', '/moves', { from: WEDNESDAY, to: SATURDAY });
    const rows = await device(api, user).pullAll();
    expect(rows.week_plan_days?.map(({ id, data }) => [id, data])).toEqual([
      ['3', { routine_id: push }],
      ['5', { routine_id: pull }],
    ]);
    expect(rows.day_moves).toMatchObject([
      { id: expect.stringMatching(/^move-/), data: { from_day: WEDNESDAY, to_day: SATURDAY } },
    ]);
  });

  it('moves a workout this week only, trades two and puts the week back', async () => {
    itIs('2026-12-09T08:00:00Z');
    const { user } = await lifter();
    const traded = await call(user, 'POST', '/moves', { from: WEDNESDAY, to: FRIDAY });
    expect(names(traded)).toEqual([null, null, 'Pull', null, 'Push', null, null]);
    expect(traded.days[4]).toMatchObject({ moved_from: WEDNESDAY, moved_to: WEDNESDAY });
    const again = await call(user, 'POST', '/moves', { from: FRIDAY, to: SATURDAY });
    expect(names(again)).toEqual([null, null, 'Pull', null, null, 'Push', null]);
    expect(again.weekdays[2]?.routine_name).toBe('Push');

    itIs('2026-12-16T08:00:00Z');
    expect(names(await call(user, 'GET', ''))).toEqual([
      null,
      null,
      'Push',
      null,
      'Pull',
      null,
      null,
    ]);
    itIs('2026-12-09T09:00:00Z');
    const back = await call(user, 'DELETE', '/moves');
    expect(back.has_moves).toBe(false);
    expect(names(back)).toEqual([null, null, 'Push', null, 'Pull', null, null]);
  });

  it('forgets the moves of the weeks that are over with the next one', async () => {
    itIs('2026-12-09T08:00:00Z');
    const { user } = await lifter();
    await call(user, 'POST', '/moves', { from: WEDNESDAY, to: SATURDAY });
    itIs('2026-12-16T08:00:00Z');
    await call(user, 'POST', '/moves', { from: '2026-12-16', to: '2026-12-17' });
    const live = ((await device(api, user).pullAll()).day_moves ?? []).filter((r) => !r.deleted);
    expect(live.map(({ data }) => data?.['from_day'])).toEqual(['2026-12-16']);
  });

  it('moves nothing into the past, to another week, from a rest day or once it was trained', async () => {
    itIs('2026-12-09T08:00:00Z');
    const { user } = await lifter();
    const refused = [
      { from: WEDNESDAY, to: MONDAY },
      { from: WEDNESDAY, to: '2026-12-15' },
      { from: SATURDAY, to: WEDNESDAY },
      { from: WEDNESDAY, to: WEDNESDAY },
    ];
    for (const move of refused)
      expect((await call(user, 'POST', '/moves', move, 400)).code).toBe('move_not_allowed');
    const started_at = '2026-12-09T07:00:00.000000Z';
    await device(api, user).push({
      workouts: [{ id: 'w', updated_at: started_at, data: { started_at } }],
    });
    const week = await call(user, 'GET', '');
    expect(week.days[2]).toMatchObject({ is_trained: true, can_move_to: [] });
    // Nor does another workout come to a day that was trained on.
    expect(week.days[4]?.can_move_to).toEqual(['2026-12-10', SATURDAY, '2026-12-13']);
  });

  it('is only read while a coach manages the plan', async () => {
    const { coach, client } = await linkedPair();
    expect((await call(client, 'GET', '')).is_managed).toBe(true);
    const refused = await call(client, 'PUT', '/weekdays/1', { routine_id: null }, 403);
    expect(refused.code).toBe('managed_by_coach');
    expect((await as(coach, 'GET', '/v1/routine-week', undefined, client)).statusCode).toBe(200);
    const write = await as(coach, 'DELETE', '/v1/routine-week/moves', undefined, client);
    expect(write.json()).toMatchObject({ code: 'client_scope_not_allowed' });
  });
});
