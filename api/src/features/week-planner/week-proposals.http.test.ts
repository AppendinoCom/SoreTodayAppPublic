import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import type { WeekPlanView } from './week-planner.schemas.js';

/** What an activity that matters asks of the days of the program, answered over the API. */

let api: TestApi;
let at = 0;
const itIs = (moment: string) => {
  at = Date.parse(moment);
};
const { linkedPair } = coachingClient(() => api);

const MONDAY = '2026-12-07';
const TUESDAY = '2026-12-08';
const WEDNESDAY = '2026-12-09';
const THURSDAY = '2026-12-10';
const BENCH = 'lib.0025';
const SQUAT = 'lib.0043';

const sets = (x: number) => [{ x, reps: '8' }];
const program = {
  id: 'p',
  name: 'Two a week',
  days: [
    { id: 'low', name: 'Lower', slots: [{ id: 'l', exercise: SQUAT, sets: sets(4) }] },
    { id: 'up', name: 'Upper', slots: [{ id: 'u', exercise: BENCH, sets: sets(3) }] },
  ],
  schedule: [
    { weekday: 2, day: 'low' },
    { weekday: 4, day: 'up' },
  ],
  weeks: [{}, {}],
};

beforeAll(async () => {
  itIs('2026-12-07T08:00:00Z');
  api = await startTestApi({ now: () => new Date(at++) });
});
afterAll(() => api.close());

async function send(
  user: string,
  method: 'GET' | 'POST',
  url: string,
  body?: unknown,
  status = 200,
) {
  const response = await api.call(user, method, url, body);
  expect(response.statusCode, response.body).toBe(status);
  return response.json() as WeekPlanView & { code?: string };
}
const week = (user: string) => send(user, 'GET', '/v1/week-plan');
const answer = (user: string, given: string, day: string, status = 200) =>
  send(
    user,
    'POST',
    '/v1/week-plan/proposals',
    { activity_id: 'ride', day, answer: given },
    status,
  );

/** The activity as every other client reads it. */
async function answersOf(user: string): Promise<unknown> {
  const url = `/v1/planned-sessions?from=${MONDAY}&to=2026-12-20`;
  const listed = (await api.call(user, 'GET', url)).json() as {
    sessions: { id: string; day: string; document: { activity: { proposals?: unknown } } }[];
  };
  return listed.sessions.find(({ id }) => id === 'ride')?.document.activity.proposals;
}

/** On a program with days, with a ride that matters planned. */
async function rider(day: string, importance = 'key'): Promise<string> {
  const user = await api.newUser();
  expect((await api.call(user, 'POST', '/v1/programs', { document: program })).statusCode).toBe(
    201,
  );
  await send(user, 'POST', '/v1/program-runs', { program_id: 'p', start_day: MONDAY });
  const document = {
    ...{ minutes: 90, reason: 'yourPlan', fixed: true },
    activity: { type: 'ride', effort: 'moderate', importance },
  };
  const ride = { day, kind: 'cardio', document };
  const put = await api.call(user, 'PUT', '/v1/planned-sessions/ride', ride);
  expect(put.statusCode, put.body).toBe(201);
  return user;
}

describe('moving a program day out of the way', () => {
  it('trades the days for this week, and back', async () => {
    itIs('2026-12-07T08:00:00Z');
    const user = await rider(WEDNESDAY);
    const offered = await week(user);
    expect(offered.proposals).toMatchObject([
      {
        ...{ day: TUESDAY, title: 'Lower', kind: 'swap', part: 'legs', fewer_sets_percent: null },
        with: { day: THURSDAY, title: 'Upper' },
        activity: { id: 'ride', day: WEDNESDAY },
      },
    ]);
    expect((await answer(user, 'accept', TUESDAY)).proposals).toEqual([]);
    expect(await answersOf(user)).toEqual({ [`day:${TUESDAY}`]: 'swapped' });
    const moves = await api.call(user, 'GET', '/v1/routine-week');
    expect(moves.json()).toMatchObject({ has_moves: true });

    expect((await answer(user, 'undo', TUESDAY)).proposals).toHaveLength(1);
    expect(await answersOf(user)).toBeUndefined();
    expect((await api.call(user, 'GET', '/v1/routine-week')).json()).toMatchObject({
      has_moves: false,
    });
  });

  it('takes the items of an accepted week along and leaves the activity on its day', async () => {
    itIs('2026-12-07T08:00:00Z');
    const user = await rider(WEDNESDAY);
    const changes = { weekPlanner: { minRestDays: 1 } };
    expect((await api.call(user, 'PATCH', '/v1/settings', { changes })).statusCode).toBe(200);
    await send(user, 'POST', '/v1/week-plan/accept', {});
    const lifting = (view: WeekPlanView) =>
      view.days.flatMap(({ day, items }) =>
        items.flatMap(({ document: { strength } }) => (strength ? [[day, strength.dayId]] : [])),
      );
    const before = lifting(await week(user));
    const [offer] = (await week(user)).proposals;
    expect(offer).toMatchObject({ day: TUESDAY, with: { day: THURSDAY } });
    const traded = await answer(user, 'accept', TUESDAY);
    expect(lifting(traded)).toEqual([
      [TUESDAY, 'up'],
      [THURSDAY, 'low'],
    ]);
    const rideDay = traded.days.find(({ items }) => items.some(({ id }) => id === 'ride'))?.day;
    expect(rideDay).toBe(WEDNESDAY);
    expect(lifting(await answer(user, 'undo', TUESDAY))).toEqual(before);
  });

  it('never offers a declined one again, unless that is taken back', async () => {
    itIs('2026-12-07T08:00:00Z');
    const user = await rider(WEDNESDAY);
    expect((await answer(user, 'decline', TUESDAY)).proposals).toEqual([]);
    expect(await answer(user, 'accept', TUESDAY, 404)).toMatchObject({
      code: 'proposal_not_found',
    });
    expect((await answer(user, 'undo', TUESDAY)).proposals).toHaveLength(1);
    expect(await answer(user, 'undo', TUESDAY, 404)).toMatchObject({ code: 'proposal_not_found' });
  });
});

describe('a lighter program day', () => {
  const race = '2026-12-17';
  const start = async (user: string, id: string, dayId: string) => {
    const from = { id, week_number: 1, day_id: dayId };
    const started = await api.call(user, 'POST', '/v1/workouts', from);
    expect(started.statusCode, started.body).toBe(201);
    const sheet = await api.call(user, 'GET', `/v1/workouts/${id}/sheet`);
    const { exercises } = sheet.json() as { exercises: { lines: unknown[] }[] };
    return exercises.map(({ lines }) => lines.length);
  };

  it('takes the agreed sets out once the workout is started, and only once', async () => {
    itIs('2026-12-08T08:00:00Z');
    const user = await rider(race, 'race');
    const [offer] = (await week(user)).proposals;
    expect(offer).toMatchObject({
      day: TUESDAY,
      kind: 'taper',
      fewer_sets_percent: 40,
      with: null,
    });
    await answer(user, 'accept', TUESDAY);
    expect(await answersOf(user)).toEqual({ [`day:${TUESDAY}`]: 'lighter' });

    // Sixty per cent of four sets.
    expect(await start(user, 'w1', 'low')).toEqual([2]);
    expect(await answersOf(user)).toEqual({ [`day:${TUESDAY}`]: 'applied' });
    expect(await answer(user, 'undo', TUESDAY, 409)).toMatchObject({ code: 'already_applied' });
    expect(await start(user, 'w2', 'up')).toEqual([3]);
  });

  it('leaves a day that was not agreed on as it is planned', async () => {
    itIs('2026-12-08T08:00:00Z');
    const user = await rider(race, 'race');
    expect(await start(user, 'w', 'low')).toEqual([4]);
    expect(await answersOf(user)).toBeUndefined();
  });
});

it('offers nothing about a week a coach plans', async () => {
  itIs('2026-12-07T08:00:00Z');
  const { client } = await linkedPair();
  expect((await week(client)).proposals).toEqual([]);
  expect(await answer(client, 'accept', TUESDAY, 403)).toMatchObject({ code: 'managed_by_coach' });
});
