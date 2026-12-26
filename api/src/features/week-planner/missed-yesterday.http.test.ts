import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import type { WeekPlanView } from './week-planner.schemas.js';

/** Monday to Wednesday of one week. */
const [MONDAY, TUESDAY, WEDNESDAY] = ['2026-12-07', '2026-12-08', '2026-12-09'] as const;

let api: TestApi;
let at = 0;
const itIs = (day: string) => (at = Date.parse(`${day}T08:00:00Z`));

beforeAll(async () => {
  itIs(TUESDAY);
  api = await startTestApi({ now: () => new Date(at++) });
});
afterAll(() => api.close());

async function ok(...request: Parameters<TestApi['call']>): Promise<Record<string, unknown>> {
  const response = await api.call(...request);
  expect(response.statusCode, response.body).toBeLessThan(300);
  return response.json() as Record<string, unknown>;
}

async function missed(user: string, query = ''): Promise<WeekPlanView['missed_yesterday']> {
  const view = await ok(user, 'GET', `/v1/week-plan${query}`);
  return (view as unknown as WeekPlanView).missed_yesterday;
}

/** A finished workout of a day, with a set in it. */
async function train(user: string, day: string): Promise<void> {
  const now = at;
  itIs(day);
  const { id } = await ok(user, 'POST', '/v1/workouts', { name: 'Free' });
  const set = { exercise_id: 'lib.0025', type: 'working', reps: 8, weight: 60 };
  await ok(user, 'POST', `/v1/workouts/${String(id)}/sets`, set);
  await ok(user, 'POST', `/v1/workouts/${String(id)}/finish`, {});
  at = now;
}

const slots = [{ id: 's', exercise: 'lib.0025', sets: [{ x: 3, reps: '8' }] }];

async function follower(): Promise<string> {
  const user = await api.newUser();
  const days = ['a', 'b'].map((id) => ({ id, name: `Day ${id}`, slots }));
  const weeks = [{ number: 1 }, { number: 2 }];
  const schedule = [
    { weekday: 1, day: 'a' },
    { weekday: 7, day: 'b' },
  ];
  const document = { id: 'two', name: 'Two', days, weeks, schedule };
  await ok(user, 'POST', '/v1/programs', { document });
  await ok(user, 'POST', '/v1/program-runs', { program_id: 'two', start_day: MONDAY });
  return user;
}

describe('what yesterday left undone', () => {
  it("is the program's day of yesterday, until something is trained", async () => {
    itIs(TUESDAY);
    const user = await follower();
    expect(await missed(user)).toEqual([
      {
        kind: 'strength',
        document: {
          title: 'Day a',
          strength: { source: 'program', programId: 'two', weekNumber: 1, dayId: 'a' },
        },
      },
    ]);
    expect(await missed(user, `?day=2026-12-01&today=${TUESDAY}`)).toEqual([]);
    await train(user, TUESDAY);
    expect(await missed(user)).toEqual([]);
    itIs(WEDNESDAY);
    expect(await missed(user)).toEqual([]);
  });

  it('is none on a day after one that was trained, and Sunday counts on Monday', async () => {
    itIs(TUESDAY);
    const user = await follower();
    await train(user, MONDAY);
    expect(await missed(user)).toEqual([]);
    itIs('2026-12-14');
    expect(await missed(user)).toMatchObject([{ document: { title: 'Day b' } }]);
  });

  it('is the routine of the week, and what the lifter put there', async () => {
    itIs(TUESDAY);
    const user = await api.newUser();
    const { id } = await ok(user, 'POST', '/v1/routines', { name: 'Push', slots });
    await ok(user, 'PUT', '/v1/routine-week/weekdays/1', { routine_id: id });
    const activity = { type: 'ride', effort: 'easy', importance: 'routine' };
    const ride = { minutes: 60, reason: 'yourPlan', fixed: true, activity };
    const item = { day: MONDAY, kind: 'cardio', document: ride };
    await ok(user, 'PUT', '/v1/planned-sessions/ride', item);
    expect(await missed(user)).toMatchObject([
      { kind: 'strength', document: { strength: { source: 'routine', routineId: id } } },
      { kind: 'cardio', document: { minutes: 60 } },
    ]);
    // Nobody planned the week, so its lifting is the routines'.
    expect((await ok(user, 'GET', '/v1/week-plan')).totals).toMatchObject({
      lifting_days_done: 0,
      lifting_days: 1,
    });
  });
});
