import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';
import type { WeekPlanView } from './week-planner.schemas.js';

let api: TestApi;
let at = 0;
/** The lifter's clock stands at a moment and moves on a millisecond with each look at it. */
const itIs = (moment: string) => {
  at = Date.parse(moment);
};
const { as, linkedPair } = coachingClient(() => api);

const MONDAY = '2026-12-07';
const TUESDAY = '2026-12-08';
const WEDNESDAY = '2026-12-09';
const FRIDAY = '2026-12-11';
const SUNDAY = '2026-12-13';

beforeAll(async () => {
  itIs('2026-12-07T08:00:00Z');
  api = await startTestApi({ now: () => new Date(at++) });
});
afterAll(() => api.close());

type Item = WeekPlanView['days'][number]['items'][number];

async function send(user: string, url: string, body: unknown, status = 200) {
  const response = await api.call(user, 'POST', url, body);
  expect(response.statusCode, response.body).toBe(status);
  return response.json() as WeekPlanView & { code?: string };
}

const accept = (user: string) => send(user, '/v1/week-plan/accept', {});
const change = (user: string, body: Record<string, unknown>, status = 200) =>
  send(user, '/v1/week-plan/changes', { change: body }, status);

async function week(user: string, query = ''): Promise<WeekPlanView> {
  const response = await api.call(user, 'GET', `/v1/week-plan${query}`);
  expect(response.statusCode, response.body).toBe(200);
  return response.json() as WeekPlanView;
}

const itemsOf = (view: WeekPlanView): Item[] => view.days.flatMap(({ items }) => items);
const on = (view: WeekPlanView, day: string): Item[] =>
  view.days.find((candidate) => candidate.day === day)?.items ?? [];
const kinds = (view: WeekPlanView) => view.days.map(({ items }) => items.map(({ kind }) => kind));

/** What the rows of the week are, as every other client reads them. */
async function stored(user: string) {
  const url = `/v1/planned-sessions?from=${MONDAY}&to=${SUNDAY}`;
  const listed = await api.call(user, 'GET', url);
  return (listed.json() as { sessions: { id: string; day: string; kind: string }[] }).sessions;
}

/** A lifter who trains three days a week and has set the planner up. */
async function lifter(minRestDays = 1): Promise<string> {
  const user = await api.newUser();
  const profile = { goal: 'buildMuscle', days_per_week: 3 };
  const answered = await api.call(user, 'PATCH', '/v1/training-profile', profile);
  expect(answered.statusCode, answered.body).toBe(200);
  const changes = { weekPlanner: { minRestDays } };
  expect((await api.call(user, 'PATCH', '/v1/settings', { changes })).statusCode).toBe(200);
  return user;
}

const ride = {
  kind: 'cardio',
  document: {
    minutes: 90,
    reason: 'yourPlan',
    fixed: true,
    activity: { type: 'ride', effort: 'moderate', importance: 'key' },
  },
};

const plan = async (user: string, id: string, day: string, over: Record<string, unknown> = {}) => {
  const document = { ...ride.document, ...over };
  const body = { ...ride, day, document };
  const put = await api.call(user, 'PUT', `/v1/planned-sessions/${id}`, body);
  expect(put.statusCode, put.body).toBe(201);
};

describe('the week the planner offers', () => {
  it('offers nothing before the planner is set up, then a whole week with its reasons', async () => {
    itIs('2026-12-07T08:00:00Z');
    const user = await api.newUser();
    const before = await week(user);
    expect(before.setup).toMatchObject({ is_done: false, has_profile: false, min_rest_days: 1 });
    expect(itemsOf(before)).toEqual([]);

    const view = await week(await lifter());
    expect(view).toMatchObject({
      week_start: MONDAY,
      today: MONDAY,
      is_current: true,
      is_managed: false,
      is_accepted: false,
      lifting_from: 'smart',
      setup: { is_done: true, has_profile: true, goal: 'buildMuscle', days_per_week: 3 },
    });
    expect(view.totals).toMatchObject({ lifting_days_done: 0, lifting_days: 3, work_sets: 0 });
    const { cardio_minutes_target: target, cardio_minutes_ahead: ahead } = view.totals;
    expect(view.totals.cardio_minutes_left).toBe(Math.max(0, Number(target) - ahead));
    // Before the setup nothing is planned, so the whole target is left.
    expect(before.totals.cardio_minutes_left).toBe(before.totals.cardio_minutes_target);
    expect(kinds(view).every((day) => day.length > 0)).toBe(true);
    expect(kinds(view).flat()).toContain('rest');
    for (const item of itemsOf(view)) {
      expect(item.document['reason'], item.id).toEqual(expect.any(String));
      expect(item).toMatchObject({ is_proposed: true, is_own: false, added_minutes: 0 });
    }
    // Nobody knows how the days gone by would have been: the forecast starts tomorrow.
    expect(view.days.map(({ forecast }) => forecast !== null)).toEqual([
      false,
      ...Array.from({ length: 6 }, () => true),
    ]);
  });

  it('is only looked at until it is accepted', async () => {
    const user = await lifter();
    await week(user);
    expect(await stored(user)).toEqual([]);
    const accepted = await accept(user);
    expect(accepted.is_accepted).toBe(true);
    const rows = await stored(user);
    expect(itemsOf(accepted).map(({ id }) => id)).toEqual(rows.map(({ id }) => id));
    expect(itemsOf(accepted).some((item) => item.is_proposed)).toBe(false);
    expect(new Set(rows.map(({ id }) => id)).size).toBe(rows.length);
  });

  it('plans around what the lifter put there and never touches it', async () => {
    const user = await lifter();
    await plan(user, 'my-ride', WEDNESDAY);
    const offered = await week(user);
    expect(on(offered, WEDNESDAY)).toMatchObject([
      { id: 'my-ride', is_own: true, is_proposed: false },
    ]);
    // An activity alone is not a plan: the rest of the week is still offered.
    expect(offered.is_accepted).toBe(false);
    const first = await accept(user);
    const again = await accept(user);
    for (const view of [first, again])
      expect(on(view, WEDNESDAY).map(({ id }) => id)).toEqual(['my-ride']);
    expect(kinds(again)).toEqual(kinds(first));
    const rows = await stored(user);
    expect(rows.filter(({ id }) => id === 'my-ride')).toHaveLength(1);
    expect(rows).toHaveLength(itemsOf(again).length);
  });

  it('shows another week as it is kept and plans nothing for it', async () => {
    const user = await lifter();
    await plan(user, 'next-ride', '2026-12-16');
    const view = await week(user, '?day=2026-12-18');
    expect(view).toMatchObject({ week_start: '2026-12-14', is_current: false, is_accepted: false });
    expect(itemsOf(view).map(({ id }) => id)).toEqual(['next-ride']);
    expect(view.days.every(({ forecast }) => forecast === null)).toBe(true);
  });

  it('takes the day from a client whose clock is ahead, and none that is wrong', async () => {
    const user = await lifter();
    expect((await week(user, `?today=${TUESDAY}`)).today).toBe(TUESDAY);
    const wrong = await api.call(user, 'GET', `/v1/week-plan?today=${WEDNESDAY}`);
    expect(wrong.statusCode).toBe(400);
    expect(wrong.json()).toMatchObject({ code: 'not_today' });
  });
});

describe('changing the week', () => {
  it('accepts a proposal with the item moved', async () => {
    itIs('2026-12-07T08:00:00Z');
    const user = await lifter();
    const lifting = itemsOf(await week(user)).find(({ kind }) => kind === 'strength');
    const to = lifting?.day === SUNDAY ? FRIDAY : SUNDAY;
    const moved = await change(user, { type: 'move', id: lifting?.id, to });
    expect(moved.is_accepted).toBe(true);
    expect(on(moved, to).map(({ document }) => document)).toContainEqual(lifting?.document);
    expect(on(moved, lifting?.day ?? '').some(({ kind }) => kind === 'strength')).toBe(false);
    // A day left empty rests, so that the week never has a hole nobody planned.
    expect(kinds(moved).every((day) => day.length > 0)).toBe(true);
  });

  it('moves one item of the lifter alone and leaves the proposal a proposal', async () => {
    const user = await lifter();
    await plan(user, 'my-ride', WEDNESDAY);
    const moved = await change(user, { type: 'move', id: 'my-ride', to: FRIDAY });
    expect(moved.is_accepted).toBe(false);
    expect(await stored(user)).toMatchObject([{ id: 'my-ride', day: FRIDAY }]);
    expect(on(moved, FRIDAY)).toContainEqual(expect.objectContaining({ id: 'my-ride' }));
  });

  it('trades two days and takes an item out', async () => {
    const user = await lifter();
    const first = await accept(user);
    const swapped = await change(user, { type: 'swap', day: TUESDAY, with: SUNDAY });
    const documents = (view: WeekPlanView, day: string) => on(view, day).map((i) => i.document);
    expect(documents(swapped, TUESDAY)).toEqual(documents(first, SUNDAY));
    expect(documents(swapped, SUNDAY)).toEqual(documents(first, TUESDAY));

    const cardio = itemsOf(swapped).find(({ kind }) => kind === 'cardio');
    const without = await change(user, { type: 'remove', id: cardio?.id });
    expect(itemsOf(without).map(({ id }) => id)).not.toContain(cardio?.id);
    expect((await stored(user)).map(({ id }) => id)).not.toContain(cardio?.id);
  });

  it('changes only what the lifter planned before the planner is set up', async () => {
    const user = await api.newUser();
    await plan(user, 'my-ride', WEDNESDAY);
    const swapped = await change(user, { type: 'swap', day: WEDNESDAY, with: FRIDAY });
    expect(swapped.is_accepted).toBe(false);
    expect(await stored(user)).toMatchObject([{ id: 'my-ride', day: FRIDAY }]);
  });

  it('refuses a day gone by, a rest day and an item that is not there', async () => {
    itIs('2026-12-07T08:00:00Z');
    const user = await lifter();
    const accepted = await accept(user);
    const find = (kind: string) => itemsOf(accepted).find((item) => item.kind === kind)?.id;
    itIs('2026-12-09T08:00:00Z');
    const past = await change(user, { type: 'move', id: find('strength'), to: MONDAY }, 400);
    expect(past.code).toBe('move_not_allowed');
    const swap = await change(user, { type: 'swap', day: TUESDAY, with: FRIDAY }, 400);
    expect(swap.code).toBe('swap_not_allowed');
    expect((await change(user, { type: 'remove', id: find('rest') }, 400)).code).toBe('rest_day');
    expect((await change(user, { type: 'remove', id: 'gone' }, 404)).code).toBe('item_not_found');
  });

  it('skips one week of a series and keeps the series', async () => {
    itIs('2026-12-07T08:00:00Z');
    const user = await lifter();
    const activity = { ...ride.document.activity, repeat: { every: 'week' } };
    await plan(user, 'rides', WEDNESDAY, { activity });
    const accepted = await accept(user);
    expect(on(accepted, WEDNESDAY).map(({ id }) => id)).toEqual([`rides@${WEDNESDAY}`]);
    const without = await change(user, { type: 'remove', id: `rides@${WEDNESDAY}` });
    expect(on(without, WEDNESDAY)).toContainEqual(
      expect.objectContaining({ id: `rides@${WEDNESDAY}`, status: 'skipped' }),
    );
    expect(itemsOf(await week(user, '?day=2026-12-16')).map(({ id }) => id)).toEqual([
      'rides@2026-12-16',
    ]);
  });

  it('sets the rest days right after an item was planned elsewhere', async () => {
    const user = await lifter();
    const accepted = await accept(user);
    const rest = itemsOf(accepted).find(({ kind }) => kind === 'rest');
    await plan(user, 'my-ride', rest?.day ?? '');
    const after = await change(user, { type: 'rest_days' });
    expect(on(after, rest?.day ?? '').map(({ kind }) => kind)).toEqual(['cardio']);
    // An account without an accepted week has none to set right.
    const other = await lifter();
    await change(other, { type: 'rest_days' });
    expect(await stored(other)).toEqual([]);
  });
});

describe('the rest of the week after what happened', () => {
  it('gives the minutes of a missed session to the cardio still to come', async () => {
    itIs('2026-12-07T08:00:00Z');
    const user = await lifter();
    const accepted = await accept(user);
    const cardio = itemsOf(accepted).filter(({ kind }) => kind === 'cardio');
    expect(cardio.length).toBeGreaterThan(1);
    const [first] = cardio;
    itIs(`${first?.day ?? ''}T08:00:00Z`);
    at += 24 * 3600 * 1000;
    const later = await week(user);
    expect(itemsOf(later).find(({ id }) => id === first?.id)?.status).toBe('missed');
    const added = itemsOf(later).map((item) => item.added_minutes);
    expect(added.reduce((sum, minutes) => sum + minutes, 0)).toBeGreaterThan(0);
    // The rows stay as they were accepted: the plan is worked out again on every read.
    const url = `/v1/planned-sessions?from=${MONDAY}&to=${SUNDAY}`;
    const rows = (await api.call(user, 'GET', url)).json() as {
      sessions: { id: string; document: { minutes?: number } }[];
    };
    const kept = new Map(rows.sessions.map((row) => [row.id, row.document.minutes]));
    for (const item of cardio) expect(kept.get(item.id)).toBe(item.document['minutes']);
  });

  it('counts what was trained and when', async () => {
    itIs('2026-12-07T18:00:00Z');
    const user = await lifter();
    await accept(user);
    await device(api, user).push({
      workouts: [
        {
          id: 'w1',
          updated_at: '2026-12-07T17:00:00.000000Z',
          data: {
            started_at: '2026-12-07T16:00:00.000000Z',
            completed_at: '2026-12-07T17:00:00.000000Z',
          },
        },
      ],
      workout_exercises: [
        {
          id: 'w1-e1',
          updated_at: '2026-12-07T17:00:00.000000Z',
          data: { workout_id: 'w1', exercise_id: 'lib.0002', position: 0 },
        },
      ],
      logged_sets: [0, 1, 2].map((index) => ({
        id: `w1-s${index}`,
        updated_at: '2026-12-07T17:00:00.000000Z',
        data: {
          workout_exercise_id: 'w1-e1',
          type: 'working',
          set_index: index,
          reps: 8,
          weight: 60,
          logged_at: '2026-12-07T16:30:00.000000Z',
        },
      })),
    });
    const view = await week(user);
    expect(view.totals).toMatchObject({ lifting_days_done: 1, work_sets: 3 });
    expect(view.days[0]?.did).toEqual({ lifting: true, work_sets: 3, cardio_minutes: 0 });
  });
});

describe('where the lifting comes from', () => {
  const slots = (id: string, exercise: string) => [
    { id: `${id}.a`, exercise, sets: [{ x: 3, reps: '8' }] },
  ];

  it('takes the days of the program the lifter follows', async () => {
    itIs('2026-12-07T08:00:00Z');
    const user = await lifter();
    const document = {
      id: 'p',
      name: 'Two a week',
      days: [
        { id: 'd1', name: 'Lower', slots: slots('d1', 'lib.0002') },
        { id: 'd2', name: 'Upper', slots: slots('d2', 'lib.0002') },
      ],
      weeks: [{ kind: 'deload' }, {}],
    };
    expect((await api.call(user, 'POST', '/v1/programs', { document })).statusCode).toBe(201);
    const run = { program_id: 'p', start_day: MONDAY };
    expect((await api.call(user, 'POST', '/v1/program-runs', run)).statusCode).toBe(200);
    const view = await week(user);
    expect(view).toMatchObject({ lifting_from: 'program', week_kind: 'deload' });
    const lifting = itemsOf(view).filter(({ kind }) => kind === 'strength');
    expect(lifting.map(({ document: { strength } }) => strength)).toMatchObject([
      { source: 'program', programId: 'p', weekNumber: 1, dayId: 'd1' },
      { source: 'program', programId: 'p', weekNumber: 1, dayId: 'd2' },
    ]);
  });

  it('takes the routines of the week the lifter keeps, moved days too', async () => {
    const user = await lifter();
    const routine = { name: 'Push', document: { slots: slots('r', 'lib.0002') } };
    const made = await api.call(user, 'POST', '/v1/routines', routine);
    expect(made.statusCode, made.body).toBe(201);
    const { id } = made.json() as { id: string };
    const put = await api.call(user, 'PUT', '/v1/routine-week/weekdays/2', { routine_id: id });
    expect(put.statusCode, put.body).toBe(200);
    const move = { from: TUESDAY, to: FRIDAY };
    expect((await api.call(user, 'POST', '/v1/routine-week/moves', move)).statusCode).toBe(200);
    const view = await week(user);
    expect(view.lifting_from).toBe('routines');
    expect(itemsOf(view).filter(({ kind }) => kind === 'strength')).toMatchObject([
      { day: FRIDAY, document: { reason: 'routinePlan', strength: { routineId: id } } },
    ]);
  });
});

describe('a week a coach plans', () => {
  it('is read by both and changed by neither here', async () => {
    itIs('2026-12-07T08:00:00Z');
    const { coach, client } = await linkedPair();
    const own = await week(client);
    expect(own).toMatchObject({ is_managed: true, is_accepted: false });
    expect(itemsOf(own)).toEqual([]);
    const refused = await api.call(client, 'POST', '/v1/week-plan/accept', {});
    expect(refused.statusCode).toBe(403);
    expect(refused.json()).toMatchObject({ code: 'managed_by_coach' });
    const seen = await as(coach, 'GET', '/v1/week-plan', undefined, client);
    expect(seen.statusCode, seen.body).toBe(200);
    expect((await as(coach, 'POST', '/v1/week-plan/accept', {}, client)).json()).toMatchObject({
      code: 'client_scope_not_allowed',
    });
  });
});

describe('a followed program in a week nobody planned', () => {
  const slots = [{ id: 's', exercise: 'lib.0025', sets: [{ x: 3, reps: '8' }] }];
  const program = {
    id: 'three',
    name: 'Three days',
    days: ['a', 'b', 'c'].map((id) => ({ id, name: `Day ${id}`, slots })),
    weeks: [{}, {}],
  };
  const days = (view: WeekPlanView) =>
    view.days.flatMap(({ day, program_day: at }) => (at ? [[day, at.day_id]] : []));

  async function follower(document: Record<string, unknown> = program): Promise<string> {
    const user = await api.newUser();
    const made = await api.call(user, 'POST', '/v1/programs', { document });
    expect(made.statusCode, made.body).toBe(201);
    const run = { program_id: 'three', start_day: MONDAY };
    const started = await api.call(user, 'POST', '/v1/program-runs', run);
    expect(started.statusCode, started.body).toBe(200);
    return user;
  }

  it('has the day up next today, and counts the days of the program’s week', async () => {
    itIs('2026-12-09T08:00:00Z');
    const user = await follower();
    const before = await week(user);
    expect(before.days.find(({ day }) => day === WEDNESDAY)?.program_day).toEqual({
      ...{ program_id: 'three', week_number: 1, day_id: 'a', name: 'Day a' },
    });
    expect(days(before)).toHaveLength(1);
    const none = { lifting_days_done: 0, lifting_days: 3, program_week: 1 };
    expect(before.totals).toMatchObject(none);
    // A session of cardio another client put there plans none of the lifting.
    const hiit = { day: TUESDAY, kind: 'cardio', document: { cardio: { type: 'hiit' } } };
    await api.call(user, 'PUT', '/v1/planned-sessions/hiit', hiit);
    expect(days(await week(user))).toEqual([[WEDNESDAY, 'a']]);

    // Begun it is still today's; finished, the next one waits for another day.
    const begun = await api.call(user, 'POST', '/v1/workouts', { program_day: true });
    const { id } = begun.json() as { id: string };
    expect(days(await week(user))).toEqual([[WEDNESDAY, 'a']]);
    await api.call(user, 'POST', `/v1/workouts/${id}/finish`, {});
    const after = await week(user);
    expect(days(after)).toEqual([]);
    expect(after.totals).toMatchObject({ lifting_days_done: 1, lifting_days: 3 });
  });

  it('plans nothing of a program that begins on a later day', async () => {
    itIs('2026-12-09T08:00:00Z');
    const user = await follower();
    const later = { program_id: 'three', start_day: '2026-12-14', restart: true };
    const moved = await api.call(user, 'POST', '/v1/program-runs', later);
    expect(moved.statusCode, moved.body).toBe(200);
    const before = await week(user);
    expect(days(before)).toEqual([]);
    expect(before.totals.program_week).toBeNull();
    const routines = await api.call(user, 'GET', '/v1/routine-week');
    expect(routines.json()).toMatchObject({ follows_program: false });
    // On that day it runs.
    itIs('2026-12-14T08:00:00Z');
    expect(days(await week(user))).toEqual([['2026-12-14', 'a']]);
  });

  it('puts the days on the weekdays of the program', async () => {
    itIs('2026-12-09T08:00:00Z');
    const schedule = [
      { weekday: 1, day: 'a' },
      { weekday: 3, day: 'b' },
      { weekday: 5, day: 'c' },
    ];
    const user = await follower({ ...program, schedule });
    // Monday's was missed, so it comes first.
    expect(days(await week(user))).toEqual([
      [WEDNESDAY, 'a'],
      [FRIDAY, 'b'],
    ]);
  });

  it('leaves it to the plan once the planner makes one', async () => {
    itIs('2026-12-09T08:00:00Z');
    const user = await follower();
    const changes = { weekPlanner: { minRestDays: 1 } };
    await api.call(user, 'PATCH', '/v1/settings', { changes });
    const view = await week(user);
    expect(days(view)).toEqual([]);
    expect(itemsOf(view).some(({ is_proposed }) => is_proposed)).toBe(true);
  });
});
