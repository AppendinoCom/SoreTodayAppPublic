import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import type { PlanCheckView } from './plan-check.schemas.js';

let api: TestApi;
const { as, linkedPair } = coachingClient(() => api);
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date('2026-12-09T08:00:00Z') });
});
afterAll(() => api.close());

type Method = Parameters<TestApi['call']>[1];
async function call<T>(user: string, method: Method, url: string, body?: unknown, status = 200) {
  const response = await api.call(user, method, url, body);
  expect(response.statusCode, response.body).toBe(status);
  return response.json() as T;
}
const check = (user: string, path: string, body?: unknown) =>
  call<PlanCheckView>(user, body === undefined ? 'GET' : 'POST', `/v1${path}`, body);
const current = async (user: string) =>
  (await call<{ check: PlanCheckView | null }>(user, 'GET', '/v1/plan-check')).check;

const own = (id: string, name: string, muscle: string) => ({
  ...{ id, name, primary_muscles: [muscle], equipment: ['barbell'] },
});
const slot = (exercise: string, count: number) => ({
  ...{ id: exercise, exercise, sets: [{ x: count, reps: '8-12', rest: 120 }] },
});
const push = { id: 'd1', name: 'Push', slots: [slot('press', 12), slot('raise', 3)] };
const legs = { id: 'd2', name: 'Legs', slots: [slot('squat', 5)] };
const program = { id: 'p', name: 'Split', days: [push, legs], weeks: [{}, {}] };

async function lifter(): Promise<string> {
  const user = await api.newUser();
  for (const exercise of [
    own('press', 'Bench Press', 'Chest'),
    own('raise', 'Lateral Raise', 'Side Delts'),
    own('squat', 'Squat', 'Quads'),
  ])
    await call(user, 'POST', '/v1/exercises', exercise, 201);
  return user;
}

const routine = async (user: string, name: string, slots: unknown[]) =>
  (await call<{ id: string }>(user, 'POST', '/v1/routines', { name, slots }, 201)).id;

const titles = (view: PlanCheckView) => view.findings.map((finding) => finding.title);

describe('the check of a saved program', () => {
  it('finds what the plan misses, says it in words and points at the exercise', async () => {
    const user = await lifter();
    await call(user, 'POST', '/v1/programs', { document: program }, 201);
    const view = await check(user, '/programs/p/check');
    expect(view.subject).toEqual({ kind: 'program', id: 'p', name: 'Split' });
    expect(view).toMatchObject({ is_empty: false, shown_week: 1 });
    // Until the lifter says what they train for, the app's defaults and no guess at their time.
    expect(view.checked_for).toEqual({
      ...{ goal: 'buildMuscle', level: 'intermediate', session_minutes: null },
    });
    expect(view.findings[0]).toMatchObject({
      check: 'muscle_volume',
      status: 'holding_back',
      title: 'Back: 0 sets a week',
      fix: 'Add about 10 sets for Back a week.',
      weeks: 'In every week',
    });
    const chest = view.findings.find((finding) => finding.check === 'session_muscle_sets');
    expect(chest).toMatchObject({
      ...{ title: 'Chest: 12 sets on Push', day_id: 'd1', week: 1 },
      causes: [{ day_id: 'd1', slot_id: 'press', exercise_id: 'press', sets: 12 }],
    });
    expect(view.exercise_names['press']).toBe('Bench Press');
    expect(titles(view)).toContain('No effort targets');
  });

  it('gives the numbers of every week, or none of them when only the findings are asked for', async () => {
    const user = await lifter();
    await call(user, 'POST', '/v1/programs', { document: program }, 201);
    const { weeks, counts } = await check(user, '/programs/p/check');
    expect(weeks).toHaveLength(2);
    expect(weeks[0]?.muscles.find(({ muscle }) => muscle === 'Chest')).toMatchObject({
      ...{ sets: 12, min: 10, max: 20, status: 'worth_a_look' },
    });
    expect(weeks[0]?.days.map(({ name, minutes_status }) => [name, minutes_status])).toEqual([
      ['Push', null],
      ['Legs', null],
    ]);
    const brief = await check(user, '/programs/p/check?detail=summary');
    expect(brief.weeks).toEqual([]);
    expect(brief.counts).toEqual(counts);
  });

  it('knows no program or routine that is not there', async () => {
    const user = await api.newUser();
    await call(user, 'GET', '/v1/programs/nothing/check', undefined, 404);
    await call(user, 'GET', '/v1/routines/nothing/check', undefined, 404);
  });
});

describe('what a plan is checked for', () => {
  it('is the training profile, its time and whether effort is tracked', async () => {
    const user = await lifter();
    await call(user, 'POST', '/v1/programs', { document: program }, 201);
    const profile = { goal: 'getStronger', level: 'beginner', session_minutes: 30 };
    await call(user, 'PATCH', '/v1/training-profile', profile);
    await call(user, 'PATCH', '/v1/settings', { changes: { trackEffort: false } });
    const view = await check(user, '/programs/p/check');
    expect(view.checked_for).toEqual({
      ...{ goal: 'getStronger', level: 'beginner', session_minutes: 30 },
    });
    expect(titles(view)[0]).toBe('No deadlift');
    expect(titles(view)).toContain('Push: about 45 min');
    expect(titles(view)).not.toContain('No effort targets');
  });
});

describe('a plan nobody saved', () => {
  it('is checked as it is in the editor, and stays unsaved', async () => {
    const user = await lifter();
    const view = await check(user, '/plan-check', { program });
    expect(view.subject).toEqual({ kind: 'program', id: 'p', name: 'Split' });
    expect(view.counts.holding_back).toBeGreaterThan(0);
    await call(user, 'GET', '/v1/programs/p', undefined, 404);
  });

  it('says so when it has no exercise yet', async () => {
    const user = await api.newUser();
    const empty = { id: 'r', name: 'New routine', slots: [] };
    const view = await check(user, '/plan-check', { routine: empty });
    expect(view).toMatchObject({ is_empty: true, findings: [], on_target: [] });
    expect(view.counts).toEqual({ on_target: 0, worth_a_look: 0, holding_back: 0 });
  });
});

describe('routines without a program', () => {
  it('are checked one by one as a session, and together as the week', async () => {
    const user = await lifter();
    const id = await routine(user, 'Push', push.slots);
    const alone = await check(user, `/routines/${id}/check`);
    expect(alone.subject).toEqual({ kind: 'routine', id, name: 'Push' });
    expect(alone.on_target.map((each) => each.name)).toEqual(['Session size']);
    expect(titles(alone)).toEqual(['Chest: 12 sets on Push']);

    await call(user, 'PUT', '/v1/routine-week/weekdays/1', { routine_id: id });
    await call(user, 'PUT', '/v1/routine-week/weekdays/2', { routine_id: id });
    const week = await check(user, '/routine-week/check');
    expect(week.subject).toEqual({ kind: 'week', id: null, name: null });
    expect(titles(week)).toContain('Chest on Push, two days in a row');
    expect(week.weeks[0]?.days.map((day) => day.routine_id)).toEqual([id, id]);
    const chestOnMonday = week.weeks[0]?.days[0]?.muscles.find(({ muscle }) => muscle === 'Chest');
    expect(chestOnMonday).toEqual({ muscle: 'Chest', sets: 12, in_a_row: 'holding_back' });
  });
});

describe('the plan the lifter follows', () => {
  it('is nothing, then their week, then their program, and their week while that is paused', async () => {
    const user = await lifter();
    expect(await current(user)).toBeNull();
    const id = await routine(user, 'Push', push.slots);
    await call(user, 'PUT', '/v1/routine-week/weekdays/1', { routine_id: id });
    expect((await current(user))?.subject.kind).toBe('week');

    await call(user, 'POST', '/v1/programs', { document: program }, 201);
    await call(user, 'POST', '/v1/program-runs', { program_id: 'p', start_day: '2026-12-07' });
    expect((await current(user))?.subject).toMatchObject({ kind: 'program', id: 'p' });
    await call(user, 'PATCH', '/v1/program-runs/p', { paused: true });
    expect((await current(user))?.subject.kind).toBe('week');
  });

  it('is there to read for a lifter whose coach manages the plan', async () => {
    const { client } = await linkedPair();
    const own = await as(client, 'GET', '/v1/plan-check');
    expect(own.statusCode, own.body).toBe(200);
    expect(own.json()).toEqual({ check: null });
  });
});
