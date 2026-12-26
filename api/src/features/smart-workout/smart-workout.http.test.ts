import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import type { SmartProposalJson, SmartWorkoutJson } from './smart-workout.schemas.js';

let api: TestApi;
let at = 0;
const itIs = (moment: string) => {
  at = Date.parse(moment);
};
const { as, linkedPair } = coachingClient(() => api);

const MONDAY = '2026-12-07';
const WEDNESDAY = '2026-12-09';
const FRIDAY = '2026-12-11';
const MORNING = `${WEDNESDAY}T08:00:00Z`;

beforeAll(async () => {
  itIs(MORNING);
  api = await startTestApi({ now: () => new Date(at++) });
});
afterAll(() => api.close());

const EQUIPMENT = ['barbell', 'dumbbell', 'flat-bench', 'squat-rack', 'cable-machine', 'treadmill'];

type Method = 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE';

async function call<T>(user: string, method: Method, url: string, body?: unknown, status = 200) {
  const response = await api.call(user, method, url, body);
  expect(response.statusCode, response.body).toBe(status);
  return (response.body === '' ? null : response.json()) as T;
}

/** A lifter with a goal and a gym, on a Wednesday morning. */
async function lifter(profile: Record<string, unknown> = {}): Promise<string> {
  itIs(MORNING);
  const user = await api.newUser();
  await call(user, 'PATCH', '/v1/training-profile', { goal: 'buildMuscle', ...profile });
  await call(user, 'POST', '/v1/gyms', { name: 'City', equipment: EQUIPMENT }, 201);
  return user;
}

const settings = (user: string, changes: Record<string, unknown>) =>
  call(user, 'PATCH', '/v1/settings', { changes });

const propose = (user: string, wish: Record<string, unknown> = {}) =>
  call<SmartProposalJson>(user, 'POST', '/v1/smart-workout', wish);
const made = async (user: string, wish: Record<string, unknown> = {}) =>
  (await propose(user, wish)).workout!;
const change = (user: string, { plan }: SmartWorkoutJson, body: Record<string, unknown>) =>
  call<SmartWorkoutJson>(user, 'POST', '/v1/smart-workout/changes', { plan, change: body });
const start = async (user: string, { plan }: SmartWorkoutJson, rest: object = {}) =>
  (
    await call<{ workout_id: string }>(
      ...([user, 'POST', '/v1/smart-workout/start', { plan, ...rest }, 201] as const),
    )
  ).workout_id;

const names = (workout: SmartWorkoutJson) => workout.lifts.map(({ exercise_id: id }) => id);

interface Workout {
  id: string;
  name: string;
  plan: { name: string; progression: string; slots: Record<string, unknown>[] };
  readiness: Record<string, unknown> | null;
  exercises: { slot_id: string; removed_sets: unknown }[];
}
const workout = (user: string, id: string) => call<Workout>(user, 'GET', `/v1/workouts/${id}`);

/** Logs a set of every exercise of the workout and finishes it an hour after it began. */
async function finish(user: string, id: string): Promise<void> {
  const { plan } = await workout(user, id);
  for (const slot of plan.slots.slice(0, 2)) {
    const set = { exercise_id: slot['exercise'], slot_id: slot['id'], type: 'working', reps: 8 };
    await call(user, 'POST', `/v1/workouts/${id}/sets`, { ...set, weight: 40 }, 201);
  }
  at += 3_600_000;
  await call(user, 'POST', `/v1/workouts/${id}/finish`, {});
}

describe('a proposed workout', () => {
  it('is made for the gym trained at, the goal and the usual time', async () => {
    const user = await lifter({ session_minutes: 50 });
    const view = await propose(user);
    expect(view).toMatchObject({
      today: WEDNESDAY,
      advice: { day: WEDNESDAY, reason: 'nothingYet', workout_id: null, done_today: [] },
      ...{ goal: 'buildMuscle', has_profile: true, gym: { name: 'City' }, minutes: 45 },
      ...{ minutes_choices: [20, 30, 45, 60, 75, 90], focus: null, muscles: [] },
      ahead: { change: null, planned: [] },
    });
    const { lifts, title, work_sets: sets, estimated_minutes: minutes, plan } = view.workout!;
    expect(title).toBe('Full body');
    expect(lifts.length).toBeGreaterThan(2);
    expect(sets).toBe(lifts.reduce((sum, lift) => sum + lift.work_sets, 0));
    expect(minutes).toBeLessThanOrEqual(46);
    expect(plan).toMatchObject({ day: WEDNESDAY, minutes: 45, readiness: null });
    for (const lift of lifts) {
      expect(lift.reps, lift.name).toMatch(/^\d+(-\d+)?$/);
      expect(lift.load?.source ?? 'starter', lift.name).toBe('starter');
    }
    expect(view.targets[0]).toMatchObject({ percent: 100, weekly_sets: 0, weekly_target: 12 });
  });

  it('stays the same until something else is asked for', async () => {
    const user = await lifter();
    const first = await made(user, { focus: 'upper', minutes: 60 });
    expect(first.title).toBe('Upper');
    expect(await made(user, { focus: 'upper', minutes: 60 })).toEqual(first);
    const other = await made(user, { focus: 'upper', minutes: 60, shuffles: 1 });
    expect(names(other)).not.toEqual(names(first));
    const arms = await propose(user, { muscles: ['Biceps', 'Triceps'], minutes: 30 });
    expect(arms).toMatchObject({ focus: null, muscles: ['Biceps', 'Triceps'], minutes: 30 });
    expect(arms.workout!.title).toBe('Biceps, Triceps');
    const both = { focus: 'upper', muscles: ['Biceps'] };
    await call(user, 'POST', '/v1/smart-workout', both, 400);
    await call(user, 'POST', '/v1/smart-workout', { gym_id: 'no-such-gym' }, 404);
  });

  it('chooses only what the gym has, and from everything without one', async () => {
    const user = await lifter();
    const bare = { name: 'Hotel', equipment: ['dumbbell'] };
    const { id } = await call<{ id: string }>(user, 'POST', '/v1/gyms', bare, 201);
    const hotel = await made(user, { gym_id: id, focus: 'upper' });
    expect(hotel.plan.gym_id).toBe(id);
    for (const { equipment, name } of hotel.lifts)
      expect(
        equipment.filter((item) => !['dumbbell', 'bodyweight'].includes(item)),
        name,
      ).toEqual([]);
    expect((await propose(user, { gym_id: null })).gym).toBeNull();
  });

  it('is changed one thing at a time, and only as it is sent back', async () => {
    const user = await lifter();
    const first = await made(user, { focus: 'upper' });
    const [bench, second] = first.lifts;
    const slot = { slot_id: bench!.slot_id };

    const more = await change(user, first, { kind: 'sets', ...slot, count: 5 });
    expect(more.lifts[0]).toMatchObject({ exercise_id: bench!.exercise_id, work_sets: 5 });
    expect(more.work_sets).toBe(first.work_sets - bench!.work_sets + 5);

    const moved = await change(user, more, { kind: 'move', ...slot, to: 1 });
    expect(names(moved).slice(0, 2)).toEqual([second!.exercise_id, bench!.exercise_id]);

    const body = { plan: moved.plan, ...slot };
    const { exercises } = await call<{ exercises: { exercise_id: string }[] }>(
      ...([user, 'POST', '/v1/smart-workout/substitutes', body] as const),
    );
    expect(exercises.length).toBeGreaterThan(2);
    expect(exercises.map(({ exercise_id: id }) => id)).not.toContain(bench!.exercise_id);
    const other = exercises[0]!.exercise_id;
    const swapped = await change(user, moved, { kind: 'replace', ...slot, exercise_id: other });
    expect(swapped.lifts[1]).toMatchObject({ ...slot, exercise_id: other, work_sets: 5 });

    const without = await change(user, swapped, { kind: 'remove', ...slot });
    expect(without.lifts.map(({ slot_id: id }) => id)).not.toContain(slot.slot_id);
    const again = await change(user, without, { kind: 'add', exercise_id: bench!.exercise_id });
    expect(names(again).at(-1)).toBe(bench!.exercise_id);
    const cardio = await change(user, again, { kind: 'cardio', choice: 'warmUp' });
    expect(cardio.cardio).toMatchObject({ placement: 'warmUp', name: expect.any(String) });
    expect((await change(user, cardio, { kind: 'cardio', choice: 'none' })).cardio).toBeNull();

    const url = '/v1/smart-workout/changes';
    const gone = { plan: without.plan, change: { kind: 'remove', ...slot } };
    await call(user, 'POST', url, gone, 404);
    const unknown = { kind: 'add', exercise_id: 'nobody-knows' };
    await call(user, 'POST', url, { plan: without.plan, change: unknown }, 404);
  });

  it('never hands over an exercise marked never', async () => {
    const user = await lifter();
    const first = await made(user, { focus: 'push' });
    const never = first.lifts[0]!.exercise_id;
    await settings(user, { [`exercisePreference.${never}`]: 'never' });
    expect(names(await made(user, { focus: 'push' }))).not.toContain(never);
  });
});

describe('starting a proposed workout', () => {
  it('writes what was proposed, once, with the notes of the first weights', async () => {
    const user = await lifter();
    const first = await made(user, { focus: 'upper' });
    const id = await start(user, first, { id: 'smart-1' });
    expect(id).toBe('smart-1');
    expect(await start(user, first, { id: 'smart-1' })).toBe('smart-1');
    const started = await workout(user, id);
    expect(started).toMatchObject({ name: 'Smart · Upper', readiness: null });
    expect(started.plan).toMatchObject({ name: 'Smart · Upper', progression: 'double' });
    const lifted = started.plan.slots.filter(({ id: slot }) => slot !== 'conditioning');
    expect(lifted.map(({ exercise }) => exercise)).toEqual(names(first));
    const weighed = first.lifts.findIndex(({ load }) => load !== null);
    expect(lifted[weighed]!['note']).toMatch(/^First time: start around [\d.]+ kg and find/);
    // While it runs there is nothing to propose.
    const now = await propose(user);
    expect(now.workout).toBeNull();
    expect(now.advice).toMatchObject({ reason: 'inProgress', workout_id: id });
  });

  it('comes next on the plan’s next lifting day, or again today when asked', async () => {
    const user = await lifter();
    const document = {
      ...{ minutes: 60, reason: 'splitRotation' },
      strength: { source: 'smart', focus: 'lower', legHeavy: true },
    };
    const item = { kind: 'strength', day: FRIDAY, document };
    await call(user, 'PUT', '/v1/planned-sessions/friday', item, 201);
    await finish(user, await start(user, await made(user, { focus: 'upper' })));

    const next = await propose(user);
    expect(next.advice).toMatchObject({
      ...{ day: FRIDAY, reason: 'doneToday', from_week_plan: true, planned: { id: 'friday' } },
      done_today: [{ kind: 'lifting', name: 'Smart · Upper', minutes: 60 }],
    });
    expect(next).toMatchObject({ focus: 'lower', again_today: false });
    expect(next.workout!.plan.day).toBe(FRIDAY);
    const again = await propose(user, { again_today: true });
    expect(again).toMatchObject({ again_today: true, workout: { plan: { day: WEDNESDAY } } });
  });

  it('is done in the week by its day, and a later day’s item by being begun early', async () => {
    const user = await lifter();
    const plan = (id: string, day: string, focus: string) =>
      call(
        ...([user, 'PUT', `/v1/planned-sessions/${id}`] as const),
        {
          ...{ kind: 'strength', day },
          document: { minutes: 45, reason: 'splitRotation', strength: { source: 'smart', focus } },
        },
        201,
      );
    await plan('today', WEDNESDAY, 'upper');
    await plan('friday', FRIDAY, 'lower');
    const statuses = async () => {
      const url = `/v1/week-plan?day=${MONDAY}`;
      const { days } = await call<{ days: { items: { id: string; status: string }[] }[] }>(
        ...([user, 'GET', url] as const),
      );
      return Object.fromEntries(days.flatMap(({ items }) => items.map((i) => [i.id, i.status])));
    };
    expect((await propose(user)).advice.reason).toBe('plannedToday');
    const todays = await made(user, { focus: 'upper', minutes: 45 });
    const first = await start(user, todays, { planned_session_id: 'today' });
    expect(await statuses()).toMatchObject({ today: 'today', friday: 'upcoming' });
    await finish(user, first);
    expect(await statuses()).toMatchObject({ today: 'done', friday: 'upcoming' });
    const early = await made(user, { again_today: true, focus: 'lower' });
    await start(user, early, { planned_session_id: 'friday' });
    expect(await statuses()).toMatchObject({ today: 'done', friday: 'done' });
  });

  it('leaves out what the day’s Readiness answer took, once', async () => {
    const user = await lifter();
    const answer = { level: 'lighter', choice: 'lighter', band: 'low', score: 28, auto: false };
    const key = `readinessPlan.${WEDNESDAY}`;
    await settings(user, { wellnessEnabled: true, [key]: answer });
    const eased = await made(user, { focus: 'upper', minutes: 60 });
    expect(eased.plan.readiness).toMatchObject({ level: 'lighter', band: 'low', score: 28 });
    expect(eased.work_sets).toBeLessThan(eased.work_sets_before);
    const started = await workout(user, await start(user, eased));
    expect(started.readiness).toMatchObject({ level: 'lighter', score: 28 });
    const cut = eased.work_sets_before - eased.work_sets;
    const removed = started.exercises.map(
      ({ removed_sets: sets }) => (sets as { working: number[] }).working.length,
    );
    expect(removed.reduce((a, b) => a + b, 0)).toBe(cut);
    const listed = await call<{ settings: { key: string; value: unknown }[] }>(
      ...([user, 'GET', '/v1/settings'] as const),
    );
    expect(listed.settings.find((row) => row.key === key)?.value).toEqual({
      ...answer,
      ...{ applied: true, appliedTo: started.id },
    });
  });

  it('is kept as a routine with exercises of its own', async () => {
    const user = await lifter();
    const first = await made(user, { focus: 'legs' });
    const { routine_id: id } = await call<{ routine_id: string }>(
      ...([user, 'POST', '/v1/smart-workout/routine', { plan: first.plan }, 201] as const),
    );
    const { document } = await call<{ document: { name: string; slots: { exercise: string }[] } }>(
      ...([user, 'GET', `/v1/routines/${id}`] as const),
    );
    expect(document.name).toBe('Legs');
    expect(document.slots.map(({ exercise }) => exercise)).toEqual(
      expect.arrayContaining(names(first)),
    );
  });

  it('is the lifter’s own: not the coach’s, and no way around who manages the plan', async () => {
    itIs(MORNING);
    const { coach, client } = await linkedPair();
    expect((await as(coach, 'POST', '/v1/smart-workout', {}, client)).statusCode).toBe(400);
    const workoutOfClient = await made(client);
    const body = { plan: workoutOfClient.plan };
    const url = '/v1/smart-workout/routine';
    expect(await call(client, 'POST', url, body, 403)).toMatchObject({ code: 'managed_by_coach' });
    await start(client, workoutOfClient);
  });
});
