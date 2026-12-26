import { readFileSync } from 'node:fs';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, T } from '../../testing/sync-client.js';

// Made-up values throughout; odd decimals so a leak into the log would be found.
const lines: string[] = [];
let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({
    now: () => new Date('2026-12-14T12:00:00Z'),
    config: { logLevel: 'trace' },
    dependencies: { logStream: { write: (line) => lines.push(line) } },
  });
});
afterAll(() => api.close());

const scores = {
  algorithm: 1,
  sleep: 77,
  sleepNeeded: 465,
  readiness: 63,
  readinessBand: 'moderate',
  bodySignalsOff: false,
};

/** A whole snapshot; the app's own test writes this file from its formulas. */
const wholeSnapshot = () =>
  JSON.parse(
    readFileSync(new URL('../../../../fixtures/wellness-snapshot.json', import.meta.url), 'utf8'),
  ) as Record<string, unknown>;

const dayRow = (day: string, minute: number, document: Record<string, unknown>) => ({
  id: day,
  updated_at: T(minute),
  data: { day, document },
});

const checkInRow = (day: string, minute: number) =>
  dayRow(day, minute, {
    soreness: 2,
    rested: 4,
    stress: 1,
    answeredAt: '2026-12-14T07:03:00.000Z',
    restingHr: 51,
  });

const planRow = (day: string, minute: number, value: unknown) => ({
  id: `readinessPlan.${day}`,
  updated_at: T(minute),
  data: { value },
});

const answer = {
  level: 'lighter',
  choice: 'lighter',
  band: 'low',
  score: 23,
  confidence: 'full',
  auto: false,
  at: '2026-12-13T07:42:00Z',
  applied: true,
};

async function readKey(user: string): Promise<string> {
  const made = await api.call(user, 'POST', '/v1/api-keys', { name: 'read', scopes: ['read'] });
  return made.json().key;
}

describe('wellness in sync', () => {
  it('pushes days and check-ins on one device and pulls them on another, unknown keys kept', async () => {
    const user = await api.newUser();
    const days = [
      dayRow('2026-12-13', 1, { hrv: 43.217, nightHr: 54.5, futureSignal: { a: 1 }, scores }),
    ];
    const checkIns = [checkInRow('2026-12-13', 2)];
    expect(
      await device(api, user).push({ wellness_days: days, wellness_check_ins: checkIns }),
    ).toMatchObject({ applied: 2, rejected: [] });
    const rows = await device(api, user).pullAll();
    expect(rows.wellness_days).toEqual(days.map((row) => ({ ...row, deleted: false })));
    expect(rows.wellness_check_ins).toEqual(checkIns.map((row) => ({ ...row, deleted: false })));
  });

  it('keeps one row a day: a later write of the day wins and a deletion reaches the read API', async () => {
    const user = await api.newUser();
    const phone = device(api, user);
    await phone.push({ wellness_days: [dayRow('2026-12-13', 1, { hrv: 40.5 })] });
    await phone.push({ wellness_days: [dayRow('2026-12-13', 5, { hrv: 41.5, scores })] });
    const stale = await phone.push({ wellness_days: [dayRow('2026-12-13', 3, { hrv: 1 })] });
    expect(stale.rejected).toEqual([expect.objectContaining({ reason: 'stale' })]);
    const read = await api.call(user, 'GET', '/v1/wellness/days?day=2026-12-13');
    expect(read.json().days).toEqual([
      expect.objectContaining({ values: { hrv: 41.5 }, scores, check_in: null }),
    ]);

    await phone.push({
      wellness_days: [{ id: '2026-12-13', updated_at: T(9), deleted: true }],
    });
    expect((await api.call(user, 'GET', '/v1/wellness/days?day=2026-12-13')).json().days).toEqual(
      [],
    );
  });

  it('refuses a row whose id is not its day, a bad answer and a snapshot without its algorithm', async () => {
    const user = await api.newUser();
    const push = (rows: Record<string, unknown[]>) =>
      api.call(user, 'POST', '/v1/sync/push', { rows });
    const other = { id: '2026-12-12', updated_at: T(1), data: { day: '2026-12-13', document: {} } };
    expect((await push({ wellness_days: [other] })).statusCode).toBe(400);
    const notADay = { id: 'x1', updated_at: T(1), data: { day: 'x1', document: {} } };
    expect((await push({ wellness_days: [notADay] })).statusCode).toBe(400);
    const badAnswer = dayRow('2026-12-13', 1, {
      soreness: 6,
      rested: 4,
      stress: 1,
      answeredAt: '2026-12-14T07:03:00.000Z',
    });
    expect((await push({ wellness_check_ins: [badAnswer] })).statusCode).toBe(400);
    const noAlgorithm = dayRow('2026-12-13', 1, { scores: { sleep: 70 } });
    expect((await push({ wellness_days: [noAlgorithm] })).statusCode).toBe(400);
  });
});

describe('GET /v1/wellness/days', () => {
  it('answers a range newest first from the stored values, snapshot and check-in, with a read key', async () => {
    const user = await api.newUser();
    await device(api, user).push({
      wellness_days: [
        dayRow('2026-12-10', 1, { steps: 4321 }),
        dayRow('2026-12-12', 2, { hrv: 38.25, scores }),
        dayRow('2026-12-14', 3, { nightHr: 57.5 }),
      ],
      wellness_check_ins: [checkInRow('2026-12-11', 4), checkInRow('2026-12-12', 6)],
    });
    const key = await readKey(user);
    const answer = await api.withKey(key, 'GET', '/v1/wellness/days?from=2026-12-11&to=2026-12-13');
    expect(answer.statusCode).toBe(200);
    expect(answer.json().days).toEqual([
      {
        day: '2026-12-12',
        values: { hrv: 38.25 },
        scores,
        check_in: expect.objectContaining({ soreness: 2, rested: 4, stress: 1, restingHr: 51 }),
        updated_at: T(6),
      },
      {
        day: '2026-12-11',
        values: {},
        scores: null,
        check_in: expect.objectContaining({ soreness: 2 }),
        updated_at: T(4),
      },
    ]);
    // Without a range: the week that ends today.
    const week = (await api.withKey(key, 'GET', '/v1/wellness/days')).json().days;
    expect(week.map((day: { day: string }) => day.day)).toEqual([
      '2026-12-14',
      '2026-12-12',
      '2026-12-11',
      '2026-12-10',
    ]);
  });

  it('keeps every lifter to their own days and refuses a range it cannot read', async () => {
    const alice = await api.newUser();
    const bob = await api.newUser();
    await device(api, alice).push({ wellness_days: [dayRow('2026-12-13', 1, { hrv: 50.5 })] });
    expect((await api.call(bob, 'GET', '/v1/wellness/days?day=2026-12-13')).json().days).toEqual(
      [],
    );
    const status = async (query: string) =>
      (await api.call(bob, 'GET', `/v1/wellness/days?${query}`)).statusCode;
    expect(await status('from=2026-12-01')).toBe(400);
    expect(await status('from=2026-12-02&to=2026-12-01')).toBe(400);
    expect(await status('from=2026-06-11&to=2026-12-14')).toBe(400);
    expect(await status('from=2026-06-12&to=2026-12-14')).toBe(200);
    expect((await api.anonymous('GET', '/v1/wellness/days')).statusCode).toBe(401);
  });

  it('takes a whole snapshot as the app writes it, and answers with the blocks asked for', async () => {
    const user = await api.newUser();
    const written = wholeSnapshot();
    const pushed = await device(api, user).push({
      wellness_days: [
        dayRow('2026-12-14', 1, { scores: { ...written, at: '2026-12-14T08:00:00.000Z' } }),
        // What a newer app adds or renames never holds a day up.
        dayRow('2026-12-13', 1, {
          scores: { algorithm: 9, load: { status: 'new', lifting: 1, cardio: 0, weeks: [] }, x: 1 },
        }),
      ],
    });
    expect(pushed).toMatchObject({ applied: 2, rejected: [] });

    const scoresFor = async (query: string) =>
      (await api.call(user, 'GET', `/v1/wellness/days?day=2026-12-14${query}`)).json().days[0]
        .scores as Record<string, unknown>;
    expect(await scoresFor('')).toEqual({ ...written, at: '2026-12-14T08:00:00.000Z' });
    const some = await scoresFor('&details=strain,markers');
    expect(some).toMatchObject({ readiness: written['readiness'], strain: written['strain'] });
    expect(some).toHaveProperty('markers');
    expect(some).not.toHaveProperty('readinessDetails');
    const none = await scoresFor('&details=none');
    expect(Object.keys(none).sort()).toEqual(
      ['algorithm', 'at', 'bodySignalsOff', 'checkInAt', 'readiness', 'readinessBand'].concat([
        'sleep',
        'sleepNeeded',
      ]),
    );
    const zones = await scoresFor('&details=heartZones');
    expect(zones['heartZones']).toEqual({ lowers: [131, 144, 157, 170], from: 'reserve' });
    expect(zones).not.toHaveProperty('sleepDetails');
    const unknown = await api.call(user, 'GET', '/v1/wellness/days?details=everything');
    expect(unknown.statusCode).toBe(400);
  });

  it('takes the snapshot of an older app, which says neither the nights nor the zones', async () => {
    const user = await api.newUser();
    const { sleepDetails, ...rest } = wholeSnapshot();
    const without = (from: unknown, key: string) =>
      Object.fromEntries(Object.entries(from as object).filter(([name]) => name !== key));
    const older = {
      ...without(rest, 'heartZones'),
      sleepDetails: without(sleepDetails, 'bankNights'),
    };
    const pushed = await device(api, user).push({
      wellness_days: [dayRow('2026-12-14', 1, { scores: older })],
    });
    expect(pushed).toMatchObject({ applied: 1, rejected: [] });
    const read = await api.call(user, 'GET', '/v1/wellness/days?day=2026-12-14');
    expect(read.json().days[0].scores).toEqual(older);
  });

  it("adds the day's Readiness answer as plan, and leaves it out without a row", async () => {
    const user = await api.newUser();
    await device(api, user).push({
      wellness_days: [dayRow('2026-12-12', 1, { scores }), dayRow('2026-12-13', 2, { scores })],
      settings: [planRow('2026-12-13', 7, answer), planRow('2026-12-09', 8, answer)],
    });
    const key = await readKey(user);
    const days = (
      await api.withKey(key, 'GET', '/v1/wellness/days?from=2026-12-01&to=2026-12-14')
    ).json().days;
    expect(days).toEqual([
      expect.objectContaining({
        day: '2026-12-13',
        plan: { choice: 'lighter', level: 'lighter', auto: false },
        updated_at: T(7),
      }),
      expect.not.objectContaining({ plan: expect.anything() }),
    ]);
    // The row's band and score are not copied into plan; the snapshot carries them.
    expect(days[0].plan).not.toHaveProperty('score');
  });

  it('answers a day whose answer row is malformed or deleted without plan, never an error', async () => {
    const user = await api.newUser();
    await device(api, user).push({
      wellness_days: [
        dayRow('2026-12-11', 1, { scores }),
        dayRow('2026-12-12', 1, { scores }),
        dayRow('2026-12-13', 1, { scores }),
      ],
      settings: [
        planRow('2026-12-11', 2, 'lighter'),
        planRow('2026-12-12', 2, { level: 'lighter', choice: 'skipIt' }),
        planRow('2026-12-13', 2, { choice: 'hold', level: 'hold', auto: true }),
      ],
    });
    await device(api, user).push({
      settings: [{ id: 'readinessPlan.2026-12-13', updated_at: T(5), deleted: true }],
    });
    const read = await api.call(user, 'GET', '/v1/wellness/days?from=2026-12-11&to=2026-12-13');
    expect(read.statusCode).toBe(200);
    expect(read.json().days).toHaveLength(3);
    for (const day of read.json().days) expect(day).not.toHaveProperty('plan');
  });

  it("never reads another lifter's answer", async () => {
    const alice = await api.newUser();
    const bob = await api.newUser();
    await device(api, alice).push({ settings: [planRow('2026-12-13', 1, answer)] });
    await device(api, bob).push({ wellness_days: [dayRow('2026-12-13', 1, { scores })] });
    const [day] = (await api.call(bob, 'GET', '/v1/wellness/days?day=2026-12-13')).json().days;
    expect(day).toMatchObject({ day: '2026-12-13' });
    expect(day).not.toHaveProperty('plan');
  });

  it('writes none of the values it syncs or serves to the log', async () => {
    const user = await api.newUser();
    lines.length = 0;
    await device(api, user).push({
      wellness_days: [dayRow('2026-12-13', 1, { hrv: 61.789, nightHr: 48.123, scores })],
      wellness_check_ins: [checkInRow('2026-12-13', 2)],
      settings: [planRow('2026-12-13', 3, { ...answer, score: 31.917 })],
    });
    await device(api, user).pullAll();
    await api.call(user, 'GET', '/v1/wellness/days?day=2026-12-13');
    const log = lines.join('\n');
    expect(log).toContain('/v1/wellness/days');
    for (const leak of [
      '61.789',
      '48.123',
      '31.917',
      'restingHr',
      'soreness',
      'readiness',
      'lighter',
    ]) {
      expect(log).not.toContain(leak);
    }
  });
});

describe('GET /v1/wellness/tonight', () => {
  const night = (day: string, minute: number, bedtime: string, wakeTime: string) =>
    dayRow(day, minute, {
      ...{ soreness: 2, rested: 4, stress: 1, answeredAt: '2026-12-14T07:03:00.000Z' },
      ...{ bedtime, wakeTime },
    });
  const setting = (id: string, value: unknown) => ({ id, updated_at: T(1), data: { value } });

  it('tells the bedtime from the nights, the goal and the training of the day', async () => {
    const user = await api.newUser();
    await device(api, user).push({
      wellness_check_ins: ['2026-12-12', '2026-12-13', '2026-12-14'].map((day, i) =>
        night(day, i + 1, '23:30', '07:00'),
      ),
      settings: [setting('sleepGoalMinutes', 450), setting('calendar.utcOffsetMinutes', 60)],
    });
    const read = async (query = '') =>
      (await api.call(user, 'GET', `/v1/wellness/tonight${query}`)).json();
    const rested = { day: '2026-12-14', sleep_goal_minutes: 450, debt_minutes: 0 };
    expect(await read()).toEqual({ ...rested, needed_minutes: 450, bedtime: '23:30' });

    // Eight hard sets started at 00:30 on the lifter's clock, the evening before in UTC.
    const workout = await api.call(user, 'POST', '/v1/workouts', {
      name: 'Late',
      started_at: '2026-12-13T23:30:00Z',
    });
    const id = workout.json().id as string;
    for (let i = 0; i < 8; i++) {
      const set = { exercise_id: 'lib.0025', reps: 5, weight: 100, rir: 1 };
      expect((await api.call(user, 'POST', `/v1/workouts/${id}/sets`, set)).statusCode).toBe(201);
    }
    expect(await read()).toEqual({ ...rested, needed_minutes: 456, bedtime: '23:25' });
    expect(await read('?day=2026-12-13')).toMatchObject({ needed_minutes: 450, bedtime: null });
  });

  it('answers with the usual goal when nothing is known, and refuses a day that is none', async () => {
    const user = await api.newUser();
    const answer = await api.call(user, 'GET', '/v1/wellness/tonight?day=2026-12-01');
    expect(answer.json()).toEqual({
      ...{ day: '2026-12-01', sleep_goal_minutes: 480, needed_minutes: 480 },
      ...{ debt_minutes: 0, bedtime: null },
    });
    const wrong = await api.call(user, 'GET', '/v1/wellness/tonight?day=tonight');
    expect(wrong.statusCode).toBe(400);
  });
});
