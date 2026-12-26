import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';
import type { ReadinessToday } from './readiness.schemas.js';

/** What the day's Readiness asks, answered on the web, and what a workout started there takes. */

let api: TestApi;
let at = 0;
const itIs = (moment: string) => {
  at = Date.parse(moment);
};
const { as, linkedPair } = coachingClient(() => api);

const TUESDAY = '2026-12-22';
const ANSWER = `readinessPlan.${TUESDAY}`;
const T = '2026-12-22T06:00:00.000Z';
const BENCH = 'lib.0025';

beforeAll(async () => {
  api = await startTestApi({ now: () => new Date(at++) });
});
afterAll(() => api.close());

const LOW = { level: 'lighter', restFirst: false, confidence: 'checkInOnly' };
const HOLD = { level: 'hold', restFirst: false, confidence: 'checkInOnly' };

const DETAILS = { source: 'checkIn', parts: [], weighted: 31, warnings: [], warningPoints: 0 };

/** What the phone worked out of the day, as it sends it; null for a phone that says no level. */
const morning = (level: object | null) => ({
  id: TUESDAY,
  updated_at: T,
  data: {
    day: TUESDAY,
    document: {
      scores: {
        ...{ algorithm: 2, readiness: 31, readinessBand: 'low' },
        readinessDetails: level && { ...DETAILS, line: 'low', ...level },
      },
    },
  },
});

async function push(user: string, changes: Parameters<ReturnType<typeof device>['push']>[0]) {
  expect((await device(api, user).push(changes)).rejected).toEqual([]);
}

const upper = {
  id: 'p',
  name: 'P',
  days: [
    {
      id: 'd',
      name: 'Upper',
      slots: [{ id: 'a', exercise: BENCH, sets: [{ x: 3, reps: '5', rir: 2 }] }],
    },
  ],
  schedule: [{ weekday: 2, day: 'd' }],
};

/** On a program with a day today, on a morning the phone called low. */
async function lifter(details: object | null = LOW, settings: object = {}): Promise<string> {
  itIs(`${TUESDAY}T08:00:00Z`);
  const user = await api.newUser();
  await api.call(user, 'PATCH', '/v1/settings', {
    changes: { wellnessEnabled: true, ...settings },
  });
  await api.call(user, 'POST', '/v1/programs', { document: upper });
  await api.call(user, 'POST', '/v1/program-runs', { program_id: 'p', start_day: '2026-12-21' });
  await push(user, { wellness_days: [morning(details)] });
  return user;
}

async function readiness(user: string, query = ''): Promise<ReadinessToday> {
  const response = await api.call(user, 'GET', `/v1/wellness/readiness${query}`);
  expect(response.statusCode, response.body).toBe(200);
  return response.json();
}

async function answer(user: string, choice: string | null, status = 200, more: object = {}) {
  const body = { choice, ...more };
  const response = await api.call(user, 'PUT', '/v1/wellness/readiness/answer', body);
  expect(response.statusCode, response.body).toBe(status);
  return response.json() as ReadinessToday & { code: string };
}

/** The day's answer as the phone pulls it. */
async function stored(user: string) {
  const { settings } = await device(api, user).pullAll();
  return settings?.find(({ id }) => id === ANSWER);
}

interface Started {
  id: string;
  readiness: { level: string; removed?: object } | null;
  slot_patches: Record<string, unknown> | null;
  exercises: { slot_id: string; removed_sets: object }[];
}

async function start(user: string, body: object = { week_number: 1, day_id: 'd' }) {
  const response = await api.call(user, 'POST', '/v1/workouts', body);
  expect(response.statusCode, response.body).toBe(201);
  return response.json() as Started;
}

describe('the offer', () => {
  it('asks what the phone worked out, of what is still planned', async () => {
    const user = await lifter();
    expect(await readiness(user)).toEqual({
      day: TUESDAY,
      offer: {
        kind: 'lighter',
        confidence: 'checkInOnly',
        choices: ['lighter', 'move', 'asPlanned'],
      },
      ...{ answer: null, can_change: false, has_started: false },
      ...{ lifting: { name: 'Upper', item_id: null }, cardio: null },
    });
  });

  it('asks nothing without a level, with the adjusting off, or once a workout began', async () => {
    const silent = await lifter(null);
    expect((await readiness(silent)).offer).toBeNull();
    const off = await lifter(LOW, { readinessAdjusts: false });
    expect((await readiness(off)).offer).toBeNull();
    const user = await lifter();
    await start(user);
    expect(await readiness(user)).toMatchObject({ offer: null, has_started: true });
    expect((await answer(user, 'lighter', 409)).code).toBe('day_started');
  });

  it('asks before a Smart workout on a day with nothing planned', async () => {
    itIs(`${TUESDAY}T08:00:00Z`);
    const user = await api.newUser();
    const changes = { wellnessEnabled: true };
    await api.call(user, 'PATCH', '/v1/settings', { changes });
    await push(user, { wellness_days: [morning(LOW)] });
    expect((await readiness(user)).offer).toBeNull();
    // There is no session to move.
    const offer = { kind: 'lighter', choices: ['lighter', 'asPlanned'] };
    expect((await readiness(user, '?smart=true')).offer).toMatchObject(offer);
    await answer(user, 'lighter', 200, { smart: true });
    expect((await readiness(user, '?smart=true')).answer?.choice).toBe('lighter');
  });
});

describe('the plan with the answer in it', () => {
  const { slots } = upper.days[0]!;
  const eased = async (user: string, planned: object[] = slots) => {
    const body = { slots: planned };
    const response = await api.call(user, 'POST', '/v1/wellness/readiness/eased', body);
    expect(response.statusCode, response.body).toBe(200);
    return (response.json() as { slots: object[] | null }).slots;
  };
  const LIGHTER = [{ id: 'a', exercise: BENCH, sets: [{ x: 2, reps: '5', rir: 3 }] }];

  it('is what the workout then starts with, and reading it takes nothing', async () => {
    const user = await lifter();
    expect(await eased(user)).toBeNull();
    await answer(user, 'lighter');
    expect(await eased(user)).toEqual(LIGHTER);
    expect(await eased(user)).toEqual(LIGHTER);
    const workout = await start(user);
    expect(workout.readiness).toMatchObject({ level: 'lighter', removed: { a: [2] } });
    expect(workout.slot_patches).toMatchObject({ a: { sets: [{ x: 3, reps: '5', rir: 3 }] } });
    // The answer is used up: the next workout is as planned.
    expect(await eased(user)).toBeNull();
  });

  it('keeps an exercise with two sets at two, and warm-ups as they are', async () => {
    const user = await lifter();
    await answer(user, 'lighter');
    const two = { id: 'b', exercise: BENCH, sets: [{ x: 2, reps: '8' }] };
    const warm = { ...slots[0]!, warmups: [{ x: 2, reps: '5', percent: '50%' }] };
    expect(await eased(user, [two, warm])).toEqual([two, { ...LIGHTER[0], warmups: warm.warmups }]);
  });

  it('shows what is applied on its own once the score is sure, and nothing for held weights', async () => {
    const own = await lifter({ ...LOW, confidence: 'full' }, { readinessApplies: 'auto' });
    expect(await eased(own)).toEqual(LIGHTER);
    const held = await lifter(HOLD);
    await answer(held, 'hold');
    expect(await eased(held)).toBeNull();
  });
});

describe('the answer', () => {
  it('is stored as the app stores it, and taken back', async () => {
    const user = await lifter();
    expect(await answer(user, 'lighter')).toMatchObject({
      offer: null,
      answer: { choice: 'lighter', auto: false, cardio_only: false },
      can_change: true,
    });
    expect((await stored(user))?.data).toEqual({
      value: {
        ...{ level: 'lighter', choice: 'lighter', auto: false, confidence: 'checkInOnly' },
        ...{ band: 'low', score: 31, at: expect.stringMatching(/^2026-12-22T08:/) as string },
      },
    });
    expect((await answer(user, null)).offer?.kind).toBe('lighter');
    expect(await stored(user)).toMatchObject({ deleted: true });
    // Answered again it wins over the tombstone, on the phone too.
    await answer(user, 'asPlanned');
    expect((await stored(user))?.data).toMatchObject({ value: { choice: 'asPlanned' } });
  });

  it('takes only what was offered', async () => {
    const user = await lifter(HOLD);
    expect((await answer(user, 'lighter', 409)).code).toBe('not_offered');
    expect((await answer(user, 'hold')).answer?.choice).toBe('hold');
    // A stronger morning later asks again.
    await push(user, {
      wellness_days: [{ ...morning(LOW), updated_at: '2026-12-22T09:30:00.000Z' }],
    });
    expect(await readiness(user)).toMatchObject({ offer: { kind: 'lighter' }, answer: null });
  });

  it('moves the day of the program to tomorrow, and back', async () => {
    const user = await lifter();
    expect(await answer(user, 'move')).toMatchObject({
      ...{ offer: null, lifting: null, answer: { choice: 'move' } },
    });
    const week = () => api.call(user, 'GET', '/v1/routine-week');
    expect((await week()).json()).toMatchObject({ has_moves: true });
    expect(await answer(user, null)).toMatchObject({ lifting: { name: 'Upper' } });
    expect((await week()).json()).toMatchObject({ has_moves: false });
  });

  it('moves an item of the weekly plan itself, and only within its week', async () => {
    const user = await lifter();
    const run = { day: TUESDAY, kind: 'cardio', document: { title: 'Easy run', minutes: 40 } };
    const items = async () => {
      const url = `/v1/planned-sessions?from=2026-12-21&to=2026-12-27`;
      const { sessions } = (await api.call(user, 'GET', url)).json() as {
        sessions: { id: string; day: string }[];
      };
      return sessions.find(({ id }) => id === 'run')?.day;
    };
    expect((await api.call(user, 'PUT', '/v1/planned-sessions/run', run)).statusCode).toBe(201);
    // The accepted week stands for the program: only the run is planned today.
    expect(await readiness(user)).toMatchObject({
      offer: { kind: 'cardio' },
      cardio: { name: 'Easy run', item_id: 'run' },
    });
    expect((await answer(user, 'move')).answer).toMatchObject({ cardio_only: true });
    expect(await items()).toBe('2026-12-23');
    await answer(user, null);
    expect(await items()).toBe(TUESDAY);
  });

  it('is not a coach’s to see, and a managed plan is not moved', async () => {
    const { coach, client } = await linkedPair();
    const seen = await as(coach, 'GET', '/v1/wellness/readiness', undefined, client);
    expect(seen.statusCode).toBe(400);
    await api.call(client, 'PATCH', '/v1/settings', { changes: { wellnessEnabled: true } });
    await as(coach, 'POST', '/v1/programs', { document: upper }, client);
    const run = { program_id: 'p', start_day: '2026-12-21' };
    await as(coach, 'POST', '/v1/program-runs', run, client);
    await push(client, { wellness_days: [morning(LOW)] });
    expect((await readiness(client)).offer?.choices).toEqual(['lighter', 'asPlanned']);
    expect((await answer(client, 'move', 409)).code).toBe('not_offered');
  });
});

describe('a workout started on the web', () => {
  it('is made lighter once: the next one of the day is as planned', async () => {
    const user = await lifter();
    await answer(user, 'lighter');
    const first = await start(user);
    expect(first.readiness).toMatchObject({ level: 'lighter', removed: { a: [2] } });
    expect(first.slot_patches).toMatchObject({ a: { sets: [{ x: 3, reps: '5', rir: 3 }] } });
    expect(first.exercises).toMatchObject([{ slot_id: 'a', removed_sets: { working: [2] } }]);
    expect((await stored(user))?.data).toMatchObject({ value: { applied: true } });

    // Another device writes the answer over without knowing it was applied.
    await api.call(user, 'POST', `/v1/workouts/${first.id}/finish`, {});
    const value = { level: 'lighter', choice: 'lighter', auto: false };
    await push(user, {
      settings: [{ id: ANSWER, updated_at: '2026-12-22T11:00:00.000Z', data: { value } }],
    });
    itIs('2026-12-22T12:00:00Z');
    const second = await start(user);
    expect(second.id).not.toBe(first.id);
    expect(second.readiness).toBeNull();
  });

  it('gives the answer back when it is thrown away', async () => {
    const user = await lifter();
    await answer(user, 'lighter');
    const first = await start(user);
    expect((await stored(user))?.data).toMatchObject({ value: { appliedTo: first.id } });
    await api.call(user, 'DELETE', `/v1/workouts/${first.id}`);
    const again = await start(user);
    expect(again.readiness).toMatchObject({ level: 'lighter', removed: { a: [2] } });
    await api.call(user, 'POST', `/v1/workouts/${again.id}/finish`, {});
    expect((await start(user)).readiness).toBeNull();
  });

  it('keeps the weights without changing a set', async () => {
    const user = await lifter(HOLD);
    await answer(user, 'hold');
    const { readiness: mark, slot_patches, exercises } = await start(user);
    expect(mark).toEqual({ level: 'hold', band: 'low', score: 31 });
    expect({ slot_patches, exercises }).toEqual({ slot_patches: null, exercises: [] });
  });

  it('waits for a workout with something in it', async () => {
    const user = await lifter();
    await answer(user, 'lighter');
    expect((await start(user, {})).readiness).toBeNull();
    expect((await stored(user))?.data).not.toMatchObject({ value: { applied: true } });
  });

  it('eases the planned cardio on a day without lifting, and no lift for it', async () => {
    const user = await lifter();
    const segments = [{ seconds: 2400, cardio: { kind: 'steady', effort: 7 } }];
    const document = { activity: { type: 'run' }, cardio: { segments } };
    const item = { day: TUESDAY, kind: 'cardio', document };
    await api.call(user, 'PUT', '/v1/planned-sessions/run', item);
    await answer(user, 'lighter');
    expect((await start(user)).readiness).toBeNull();
    const run = await start(user, { planned_session_id: 'run' });
    expect(run.readiness).toMatchObject({ level: 'lighter' });
    expect(run).toMatchObject({
      plan: { slots: [{ sets: [{ seconds: 1800, cardio: { effort: 5 } }] }] },
    });
  });

  it('is eased on its own when that is chosen and the score is sure', async () => {
    const user = await lifter({ ...LOW, confidence: 'full' }, { readinessApplies: 'auto' });
    expect((await start(user)).readiness).toMatchObject({ level: 'lighter' });
    expect((await stored(user))?.data).toMatchObject({
      value: { choice: 'lighter', auto: true, applied: true },
    });
  });

  it('is left alone when it is logged afterwards', async () => {
    const user = await lifter();
    await answer(user, 'lighter');
    const { readiness: mark } = await start(user, {
      ...{ week_number: 1, day_id: 'd' },
      ...{ started_at: '2026-12-22T06:00:00.000Z', completed_at: '2026-12-22T07:00:00.000Z' },
    });
    expect(mark).toBeNull();
  });
});
