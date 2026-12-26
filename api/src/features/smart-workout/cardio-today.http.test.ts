import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import type { CardioTodayJson } from './cardio-today.schemas.js';

interface LiveSheet {
  name: string | null;
  is_free: boolean;
  exercises: {
    exercise_id: string;
    guide: { parts: { kind: string }[]; goal: unknown } | null;
  }[];
}

let api: TestApi;
// Wednesday 9 December 2026: its week runs from Monday the 7th.
let at = Date.parse('2026-12-09T18:00:00Z');
const TODAY = '2026-12-09';

beforeAll(async () => {
  api = await startTestApi({ now: () => new Date(at++) });
});
afterAll(() => api.close());

type Method = 'GET' | 'POST' | 'PUT' | 'PATCH';
async function call<T>(user: string, method: Method, url: string, body?: unknown, status = 200) {
  const response = await api.call(user, method, url, body);
  expect(response.statusCode, response.body).toBe(status);
  return (response.body === '' ? null : response.json()) as T;
}
const today = (user: string, query = '') =>
  call<CardioTodayJson>(user, 'GET', `/v1/smart-workout/cardio${query}`);
const start = async (user: string, body: object, status = 201) =>
  (await call<{ id: string }>(user, 'POST', '/v1/workouts', body, status)).id;
const sheet = (user: string, id: string) =>
  call<LiveSheet>(user, 'GET', `/v1/workouts/${encodeURIComponent(id)}/sheet`);

async function lifter(goal = 'generalFitness'): Promise<string> {
  const user = await api.newUser();
  await call(user, 'PATCH', '/v1/training-profile', { goal });
  return user;
}
const ran = (user: string, started_at: string, seconds = 1800, meters = 5000) =>
  call(user, 'POST', '/v1/cardio/log', { activity: 'run', started_at, seconds, meters }, 201);
const planned = (user: string, document: object, day = TODAY) =>
  call(user, 'PUT', '/v1/planned-sessions/item', { day, kind: 'cardio', document }, 201);

describe('the cardio of today', () => {
  it('suggests a session with a beginner’s paces, then with the lifter’s own', async () => {
    const user = await lifter();
    const first = await today(user);
    expect(first).toMatchObject({
      advice: { day: TODAY, reason: 'nothingYet', workout_id: null, easy_only: false },
      suggestion: { type: 'easy', activity: 'run', reason: 'easyDue', paces: 'beginner' },
      ...{ more_today: null, next: null },
    });
    expect(first.suggestion?.parts.map(({ kind }) => kind)).toEqual(['warmup', 'steady']);
    await ran(user, '2026-12-02T07:00:00Z');
    const { suggestion, activities } = await today(user);
    expect(suggestion?.paces).toBe('own');
    // What was done last leads what needs no equipment.
    expect(activities.find(({ group }) => group === 'no_equipment')?.activity).toBe('run');
  });

  it('lays the session out for an activity picked by hand', async () => {
    const user = await lifter();
    const { suggestion } = await today(user, '?activity=rowing');
    expect(suggestion).toMatchObject({ activity: 'rowing', type: 'easy' });
    await call(user, 'POST', '/v1/gyms', { name: 'Hotel', equipment: ['dumbbell'] }, 201);
    // No rower there: the suggestion chooses again.
    const there = await today(user, '?activity=rowing');
    expect(there.suggestion?.activity).not.toBe('rowing');
    expect(there.activities.find(({ activity }) => activity === 'rowing')).toMatchObject({
      ...{ group: 'elsewhere', can_suggest: false },
    });
  });

  it('takes the plan of today at the lifter’s paces, or as it was built', async () => {
    const user = await lifter();
    await ran(user, '2026-12-02T07:00:00Z');
    await planned(user, { minutes: 40, cardio: { type: 'easy', modality: 'run' } });
    const plan = await today(user);
    expect(plan).toMatchObject({
      advice: { reason: 'plannedToday' },
      suggestion: { reason: 'planned', activity: 'run', minutes: 40, paces: 'own' },
    });
    const built = await lifter();
    const part = (seconds: number, kind: string, effort: number) => ({
      ...{ seconds, cardio: { kind, effort } },
    });
    const segments = [part(300, 'warmup', 2), part(900, 'work', 7), part(300, 'cooldown', 2)];
    await planned(built, { cardio: { type: 'tempo', modality: 'bike', segments } });
    const { suggestion } = await today(built);
    expect(suggestion).toMatchObject({ type: 'tempo', activity: 'bike', paces: null, segments });
  });

  it('has the next day and what more would be once today is covered', async () => {
    const user = await lifter();
    await ran(user, '2026-12-09T07:00:00Z');
    await planned(user, { minutes: 30, cardio: { type: 'easy', modality: 'run' } }, '2026-12-11');
    const covered = await today(user);
    expect(covered).toMatchObject({
      advice: { day: '2026-12-11', reason: 'doneToday', planned: { day: '2026-12-11' } },
      ...{ suggestion: null, more_today: { day: TODAY }, next: { day: '2026-12-11' } },
    });
    expect(covered.advice.done_today).toMatchObject([{ kind: 'cardio', minutes: 30 }]);
  });

  it('counts the plan of today as done once a session of its kind was done', async () => {
    const user = await lifter();
    await planned(user, { minutes: 40, cardio: { type: 'tempo', modality: 'run' } });
    const lifting = { day: TODAY, kind: 'strength', document: { strength: { source: 'smart' } } };
    await call(user, 'PUT', '/v1/planned-sessions/lifting', lifting, 201);
    await ran(user, `${TODAY}T07:00:00Z`);
    expect((await today(user)).advice).toMatchObject({ reason: 'doneToday' });
    // The run does not stand for the lifting that is still to do.
    const smart = await call<object>(user, 'POST', '/v1/smart-workout', { today: TODAY });
    expect(smart).toMatchObject({ advice: { day: TODAY, reason: 'plannedToday' } });
  });

  it.each(['skipped', 'done'])('leaves out lifting of today marked as %s', async (mark) => {
    const user = await lifter();
    const activity = { type: 'strength', [mark]: true };
    const lifting = { day: TODAY, kind: 'strength', document: { activity } };
    await call(user, 'PUT', '/v1/planned-sessions/lifting', lifting, 201);
    const smart = await call<{ advice: { reason: string } }>(user, 'POST', '/v1/smart-workout', {
      today: TODAY,
    });
    expect(smart.advice.reason).not.toBe('plannedToday');
  });

  it('is easy on a day answered Go lighter, and as usual without an answer', async () => {
    const user = await lifter();
    await call(user, 'PATCH', '/v1/cardio/settings', { focus: 'fiveK', weekly_minutes: 120 });
    await ran(user, '2026-12-02T07:00:00Z');
    expect((await today(user)).suggestion).toMatchObject({ type: 'intervals', reason: 'hardDue' });
    const answer = { choice: 'lighter', level: 'lighter' };
    const changes = { wellnessEnabled: true, [`readinessPlan.${TODAY}`]: answer };
    await call(user, 'PATCH', '/v1/settings', { changes });
    const eased = await today(user);
    expect(eased.advice).toMatchObject({ easy_only: true, for_readiness: true });
    expect(eased.suggestion).toMatchObject({ type: 'easy', reason: 'easyForReadiness' });
  });
});

describe('starting cardio', () => {
  it('trains the suggested session part by part', async () => {
    const user = await lifter();
    const { suggestion } = await today(user);
    const { activity, segments } = suggestion!;
    const body = { name: 'Easy · Run', cardio: { activity, segments } };
    const id = await start(user, body);
    const live = await sheet(user, id);
    expect(live).toMatchObject({ name: 'Easy · Run', is_free: true });
    expect(live.exercises[0]?.guide?.parts).toHaveLength(segments.length);
  });

  it('starts freely, towards a time, a distance or nothing', async () => {
    const user = await lifter();
    const goalOf = async (cardio: object) => {
      const { name, exercises } = await sheet(user, await start(user, { cardio }));
      return { name, goal: exercises[0]?.guide?.goal };
    };
    const goal = { kind: 'distance', value: 5000 };
    expect(await goalOf({ activity: 'rowing', goal })).toEqual({ name: 'Rowing machine', goal });
    const none = { kind: 'none', value: null };
    expect((await goalOf({ activity: 'run' })).goal).toEqual(none);
    const both = { activity: 'run', goal, segments: [{ seconds: 60, cardio: {} }] };
    await start(user, { cardio: both }, 400);
    await start(user, { cardio: { activity: 'run', goal: { kind: 'time' } } }, 400);
    await start(user, { cardio: { activity: 'run' }, program_day: true }, 400);
  });
});
