import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import { device } from '../../../testing/sync-client.js';
import type { LiveWorkout } from './live.schemas.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-22T09:00:00Z') });
});
afterAll(() => api.close());

const BENCH = 'lib.0025';
const T = '2026-12-22T08:30:00.000Z';
const ANSWER = 'readinessPlan.2026-12-22';
const answer = { level: 'lighter', choice: 'lighter', score: 31, auto: true, applied: true };
const mark = { level: 'lighter', score: 31, removed: { a: [2] }, patched: ['a'] };

const lift = (rir: number) => ({ id: 'a', exercise: BENCH, sets: [{ x: 3, reps: '5', rir }] });

/** A workout the phone started and made lighter: a set out, the rest one rep further from failure. */
async function eased(workout: object): Promise<string> {
  const user = await api.newUser();
  const document = { id: 'p', name: 'P', days: [{ id: 'd', name: 'Upper', slots: [lift(2)] }] };
  await api.call(user, 'POST', '/v1/programs', { document });
  await api.call(user, 'POST', '/v1/program-runs', { program_id: 'p', start_day: '2026-12-21' });
  const data = { started_at: T, readiness: mark, ...workout };
  const exercise = { workout_id: 'w', position: 0, exercise_id: BENCH, slot_id: 'a' };
  const pushed = await device(api, user).push({
    workouts: [{ id: 'w', updated_at: T, data }],
    workout_exercises: [
      { id: 'e', updated_at: T, data: { ...exercise, removed_sets: { working: [1, 2] } } },
    ],
    settings: [{ id: ANSWER, updated_at: T, data: { value: answer } }],
  });
  expect(pushed.rejected).toEqual([]);
  return user;
}

async function undo(user: string): Promise<LiveWorkout> {
  const changes = [{ kind: 'undo_readiness' }];
  const response = await api.call(user, 'POST', '/v1/workouts/w/sheet/changes', { changes });
  expect(response.statusCode, response.body).toBe(200);
  return response.json();
}

const onDay = { program_id: 'p', cycle: 1, week_number: 1, day_id: 'd' };
const inPlan = { warmups: null, sets: [{ x: 3, reps: '5', rir: 3 }], extensions: null };

describe('Undo of what the day’s Readiness did to a workout', () => {
  it.each([
    ['a day of a program', { ...onDay, slot_patches: { a: inPlan } }],
    ['a workout with a plan of its own', { plan: { id: 'r', name: 'R', slots: [lift(3)] } }],
  ])('brings %s back', async (_, workout) => {
    const user = await eased(workout);
    const undone = await undo(user);
    expect(undone.readiness).toBeNull();
    // The set the lifter took out themself stays out.
    expect(undone.exercises[0]).toMatchObject({ removed_sets: { working: [1] } });
    expect(undone.exercises[0]?.lines.map(({ planned }) => planned?.['rir'])).toEqual([2, 2]);

    const rows = await device(api, user).pullAll();
    expect(rows.workouts?.[0]?.data).toMatchObject({ readiness: null, slot_patches: null });
    const stored = rows.settings?.find(({ id }) => id === ANSWER);
    expect(stored?.data).toMatchObject({
      value: { ...answer, choice: 'asPlanned', auto: false },
    });
    // Sent again after a lost answer it changes nothing.
    expect((await undo(user)).exercises).toEqual(undone.exercises);
  });
});
