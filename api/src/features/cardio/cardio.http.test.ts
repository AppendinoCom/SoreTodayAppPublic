import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';

let api: TestApi;
type User = Awaited<ReturnType<TestApi['newUser']>>;

// Wednesday 9 December 2026: its week runs from Monday the 7th.
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-09T08:00:00Z') });
});
afterAll(() => api.close());

const get = async (user: User, path: string) => (await api.call(user, 'GET', path)).json();
const build = (user: User, body: object) => api.call(user, 'POST', '/v1/cardio/session', body);

describe('building a cardio session', () => {
  it('fills in a template, takes changes and gives what a slot stores', async () => {
    const user = await api.newUser();
    const session = (await build(user, { template: 'hiit' })).json();
    expect(session).toMatchObject({ template: 'hiit', type: 'hiit', can_run: true });
    expect(session.blocks.map((b: { type: string }) => b.type)).toEqual([
      'step',
      'intervals',
      'step',
    ]);
    expect(session.parts).toHaveLength(21);

    const added = (await build(user, { ...session, add: 'steady' })).json();
    expect(added.blocks[2]).toMatchObject({ type: 'step', total_seconds: 600 });
    expect(added.seconds).toBe(session.seconds + 600);
    const moved = (await build(user, { ...added, move: { from: 2, to: 1 } })).json();
    expect(moved.blocks[1]).toMatchObject({ type: 'step' });

    const reopened = (await build(user, { slot: moved.sets })).json();
    expect(reopened.blocks).toEqual(moved.blocks);
    const named = (await build(user, { slot: moved.sets, template: 'hiit' })).json();
    expect(named).toMatchObject({ template: 'hiit', blocks: moved.blocks });
  });

  it('shows what the phone starts a planned activity as', async () => {
    const user = await api.newUser();
    const easy = { activity: { type: 'run', modality: 'treadmill', effort: 'easy' }, minutes: 40 };
    expect((await build(user, easy)).json()).toMatchObject({
      type: 'easy',
      modality: 'treadmill',
      seconds: 2400,
    });
    const far = (await build(user, { activity: { type: 'ride', distanceKm: 40 } })).json();
    expect(far).toMatchObject({ type: 'long', modality: 'cycle', seconds: 6000 });
    const lifting = await build(user, { activity: { type: 'strength' } });
    expect(lifting.json().code).toBe('not_cardio');
    expect((await build(user, {})).statusCode).toBe(400);
  });
});

describe('the cardio settings', () => {
  it('start from the goal and are kept in the shape the app reads', async () => {
    const user = await api.newUser();
    await api.call(user, 'PATCH', '/v1/training-profile', { goal: 'loseFat' });
    expect(await get(user, '/v1/cardio/settings')).toMatchObject({
      goal: 'loseFat',
      weekly_minutes: 90,
      is_default: true,
      heart_zones: null,
    });
    const changed = await api.call(user, 'PATCH', '/v1/cardio/settings', {
      weekly_minutes: 150,
      standalone: { minutes: 45, activity: 'run' },
      skipped: ['swim'],
      heart_zones: [133, 146, 159, 172],
      birth_year: 1990,
    });
    expect(changed.json()).toMatchObject({
      weekly_minutes: 150,
      standalone: { on: true, minutes: 45, activity: 'run' },
      after_lifting: { on: true, minutes: 15, activity: null },
      heart_zones: [133, 146, 159, 172],
      is_default: false,
    });
    const { settings } = await get(user, '/v1/settings');
    const values = Object.fromEntries(
      settings.map(({ key, value }: { key: string; value: unknown }) => [key, value]),
    );
    expect(values).toMatchObject({
      heartZones: '133,146,159,172',
      birthYear: 1990,
      cardio: { weeklyMinutes: 150, days: 4, minutes: 45, favourite: 'run', skip: ['swim'] },
    });
  });

  it('stand in as the app has them until a goal is picked', async () => {
    const user = await api.newUser();
    expect(await get(user, '/v1/cardio/settings')).toMatchObject({
      goal: 'buildMuscle',
      weekly_minutes: 40,
      after_lifting: { on: false },
      is_default: true,
    });
  });

  it('forget a value set to null and refuse zones that do not rise', async () => {
    const user = await api.newUser();
    const patch = (body: object) => api.call(user, 'PATCH', '/v1/cardio/settings', body);
    await patch({ heart_zones: [120, 130, 140, 150], max_heart_rate: 190 });
    const cleared = (await patch({ heart_zones: null })).json();
    expect(cleared).toMatchObject({ heart_zones: null, max_heart_rate: 190, is_default: true });
    expect((await patch({ heart_zones: [120, 130, 125, 150] })).statusCode).toBe(400);
  });
});

const run = {
  activity: 'run',
  started_at: '2026-12-08T07:00:00.000Z',
  seconds: 1800,
  meters: 5000,
  details: { hr: 150 },
};
const log = (user: User, body: object) => api.call(user, 'POST', '/v1/cardio/log', body);

describe('cardio logged after the fact', () => {
  it('is a finished workout of one set, with the plan the app gives it', async () => {
    const user = await api.newUser();
    const { workout_id: id } = (await log(user, run)).json();
    const workout = await get(user, `/v1/workouts/${id}`);
    expect(workout).toMatchObject({
      name: 'Run outside',
      completed_at: '2026-12-08T07:30:00.000000Z',
      plan: { id, slots: [{ id: `${id}-cardio`, exercise: 'lib.0685', input: 'distance' }] },
      exercises: [
        {
          exercise_id: 'lib.0685',
          slot_id: `${id}-cardio`,
          sets: [{ seconds: 1800, meters: 5000, cardio: { hr: 150 } }],
        },
      ],
    });
  });

  it('needs a name for another activity', async () => {
    const user = await api.newUser();
    expect((await log(user, { ...run, activity: 'other' })).json().code).toBe('name_missing');
    const named = await log(user, { ...run, activity: 'other', name: 'Tennis', meters: null });
    const workout = await get(user, `/v1/workouts/${named.json().workout_id}`);
    expect(workout.name).toBe('Tennis');
    expect(workout.exercises[0].sets[0].meters).toBe(0);
  });

  it('takes details later and keeps those it has', async () => {
    const user = await api.newUser();
    const { workout_id: id } = (await log(user, run)).json();
    const [exercise] = (await get(user, `/v1/workouts/${id}`)).exercises;
    const path = `/v1/workout-exercises/${exercise.id}/cardio`;
    const second = { exercise_id: 'lib.0685', slot_id: exercise.slot_id, seconds: 600 };
    await api.call(user, 'POST', `/v1/workouts/${id}/sets`, second);
    const details = { kcal: 400, cadence: 170 };
    expect((await api.call(user, 'PATCH', path, { details })).statusCode).toBe(204);
    const after = await get(user, `/v1/workouts/${id}`);
    expect(after.exercises[0].sets.map((s: { cardio: unknown }) => s.cardio)).toEqual([
      { hr: 150, cadence: 170 },
      { kcal: 400, cadence: 170 },
    ]);
    const only = { set_id: after.exercises[0].sets[0].id, details: { hr: 155 } };
    await api.call(user, 'PATCH', path, only);
    const last = await get(user, `/v1/workouts/${id}`);
    expect(last.exercises[0].sets[0].cardio).toEqual({ hr: 155, cadence: 170 });
    const missing = await api.call(user, 'PATCH', '/v1/workout-exercises/nope/cardio', { details });
    expect(missing.statusCode).toBe(404);
  });

  it('takes a detail off again, but not what a watch measured', async () => {
    const user = await api.newUser();
    const details = { hr: 150, kcal: 300, zones: [0, 1800, 0, 0, 0] };
    const { workout_id: id } = (await log(user, { ...run, details })).json();
    const [exercise] = (await get(user, `/v1/workouts/${id}`)).exercises;
    const patch = (change: object) =>
      api.call(user, 'PATCH', `/v1/workout-exercises/${exercise.id}/cardio`, {
        set_id: exercise.sets[0].id,
        details: change,
      });
    expect((await patch({ kcal: null })).statusCode).toBe(204);
    expect((await patch({ zones: null })).statusCode).toBe(400);
    const after = await get(user, `/v1/workouts/${id}`);
    expect(after.exercises[0].sets[0].cardio).toEqual({ hr: 150, zones: details.zones });
  });

  it('adds up to the distance and the heart rate of the workout', async () => {
    const user = await api.newUser();
    const { workout_id: id } = (await log(user, run)).json();
    const { totals } = await get(user, `/v1/workouts/${id}`);
    expect(totals).toMatchObject({ cardio_meters: 5000, cardio_heart_rate: 150 });
  });
});

describe('the cardio week and progress', () => {
  it('counts what is done, planned and left', async () => {
    const user = await api.newUser();
    await api.call(user, 'PATCH', '/v1/cardio/settings', {
      weekly_minutes: 150,
      after_lifting: { on: false },
      standalone: { minutes: 30, activity: 'bike' },
    });
    await log(user, run);
    const plan = (id: string, day: string, kind: string, document: object) =>
      api.call(user, 'PUT', `/v1/planned-sessions/${id}`, { day, kind, document });
    await plan('past', '2026-12-08', 'cardio', { minutes: 60, activity: { type: 'run' } });
    await plan('ride', '2026-12-10', 'cardio', { minutes: 40, activity: { type: 'ride' } });
    await plan('off', '2026-12-11', 'cardio', {
      minutes: 40,
      activity: { type: 'ride', skipped: true },
    });
    const { segments } = (await build(user, { template: 'intervals', minutes: 30 })).json();
    await plan('built', '2026-12-12', 'cardio', {
      activity: { type: 'ride', modality: 'bike', effort: 'hard' },
      cardio: { segments },
    });
    expect(await get(user, '/v1/cardio/week?day=2026-12-09')).toMatchObject({
      week_start: '2026-12-07',
      target_minutes: 150,
      done_minutes: 30,
      done_meters: 5000,
      weeks_in_a_row: 0,
      planned_minutes: 70,
      left_minutes: 50,
      easy_done: 1,
      is_easy_start: true,
      suggestion: { activity: 'bike', minutes: 30, effort: 'easy' },
    });
  });

  it('stores the session a planned activity starts as, as the app does', async () => {
    const user = await api.newUser();
    const put = (document: object) =>
      api.call(user, 'PUT', '/v1/planned-sessions/a', {
        day: '2026-12-10',
        kind: 'cardio',
        document,
      });
    const long = await put({ activity: { type: 'run', distanceKm: 12, effort: 'easy' } });
    expect(long.json().document.cardio).toEqual({ type: 'long', modality: 'run' });
    const own = await put({
      activity: { type: 'run' },
      cardio: { type: 'hills', modality: 'run' },
    });
    expect(own.json().document.cardio.type).toBe('hills');
  });

  it('keeps the blocks of a planned session in every week of its series', async () => {
    const user = await api.newUser();
    const { segments } = (await build(user, { template: 'hiit' })).json();
    const repeat = { every: 'week' };
    const put = (id: string, document: object) =>
      api.call(user, 'PUT', `/v1/planned-sessions/${id}`, {
        day: '2026-12-10',
        kind: 'cardio',
        document,
      });
    await put('s', { activity: { type: 'run', repeat }, cardio: { segments } });
    const { sessions } = await get(user, '/v1/planned-sessions?from=2026-12-14&to=2026-12-20');
    expect(sessions).toMatchObject([
      {
        id: 's@2026-12-17',
        document: { minutes: 17, cardio: { type: 'intervals', modality: 'run', segments } },
      },
    ]);
    const { blocks } = (await build(user, { slot: { sets: segments } })).json();
    expect(blocks.map((block: { type: string }) => block.type)).toEqual([
      'step',
      'intervals',
      'step',
    ]);
    const refused = await put('bad', { cardio: { segments: [{ cardio: { kind: 'steady' } }] } });
    expect(refused.statusCode).toBe(400);
  });
});
