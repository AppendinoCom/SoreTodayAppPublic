import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';

type TestUser = Awaited<ReturnType<TestApi['newUser']>>;

let api: TestApi;

beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-09T08:00:00Z') });
});
afterAll(() => api.close());

const DAY = '2026-12-09';
const plan = (user: TestUser, id: string, kind: string, document: object, day = DAY) =>
  api.call(user, 'PUT', `/v1/planned-sessions/${id}`, { day, kind, document });
const start = (user: TestUser, body: object) => api.call(user, 'POST', '/v1/workouts', body);
const item = async (user: TestUser, id: string) =>
  (await api.call(user, 'GET', `/v1/planned-sessions?day=${DAY}`))
    .json()
    .sessions.find((session: { id: string }) => session.id === id);

describe('starting an item of the weekly plan', () => {
  it('starts cardio as the session it stands for and says which workout it became', async () => {
    const user = await api.newUser();
    await plan(user, 'c', 'cardio', { minutes: 40, cardio: { type: 'easy', modality: 'rowing' } });
    const started = await start(user, { planned_session_id: 'c', name: 'Row 40 min' });
    expect(started.statusCode).toBe(201);
    const workout = started.json();
    expect(workout.name).toBe('Row 40 min');
    expect(workout.plan.slots).toEqual([
      expect.objectContaining({
        exercise: 'lib.cardio-rowing',
        input: 'distance',
        warmups: [{ seconds: 300, cardio: { kind: 'warmup', effort: 3 } }],
        sets: [{ seconds: 2100, cardio: { kind: 'steady', effort: 4 } }],
      }),
    ]);
    expect((await item(user, 'c')).document.workoutId).toBe(workout.id);
    // Begun, it is gone on with.
    expect((await start(user, { planned_session_id: 'c' })).json().id).toBe(workout.id);
    // Discarded, the item is to be done again.
    await api.call(user, 'DELETE', `/v1/workouts/${workout.id}`);
    expect((await item(user, 'c')).document).not.toHaveProperty('workoutId');
    const again = (await start(user, { planned_session_id: 'c' })).json();
    expect(again.id).not.toBe(workout.id);
    expect(again.name).toBe('Rowing machine');
  });

  it('starts the parts an item was built from, and a block after lifting without a warm-up', async () => {
    const user = await api.newUser();
    const segments = [
      { seconds: 240, cardio: { kind: 'steady', effort: 7 } },
      { seconds: 60, cardio: { kind: 'recovery', effort: 2 } },
    ];
    await plan(user, 'built', 'cardio', { activity: { type: 'run' }, cardio: { segments } });
    const built = (await start(user, { planned_session_id: 'built' })).json();
    expect(built.plan.slots[0]).toMatchObject({ exercise: 'lib.0685', sets: segments });
    const cardio = { type: 'easy', modality: 'bike', afterLifting: true };
    await plan(user, 'after', 'cardio', { minutes: 15, cardio });
    const after = (await start(user, { planned_session_id: 'after' })).json();
    expect(after.plan.slots[0]).not.toHaveProperty('warmups');
  });

  it('starts one week of a series and leaves the others planned', async () => {
    const user = await api.newUser();
    const activity = { type: 'run', repeat: { every: 'week' } };
    await plan(user, 'weekly', 'cardio', { minutes: 30, activity }, '2026-12-02');
    const id = `weekly@${DAY}`;
    const workout = (await start(user, { planned_session_id: id })).json();
    expect((await item(user, id)).document).toMatchObject({
      seriesId: 'weekly',
      workoutId: workout.id,
    });
    const next = await api.call(user, 'GET', '/v1/planned-sessions?day=2026-12-16');
    expect(next.json().sessions[0].document).not.toHaveProperty('workoutId');
    const missing = await start(user, { planned_session_id: 'weekly@2026-12-10' });
    expect(missing.statusCode).toBe(404);
  });

  it('starts lifting by its routine, or empty, and refuses what it cannot start', async () => {
    const user = await api.newUser();
    const slots = [{ id: 's', exercise: 'lib.0025', sets: [{ reps: '5' }] }];
    const routine = (await api.call(user, 'POST', '/v1/routines', { name: 'Push', slots })).json();
    const strength = { source: 'routine', routineId: routine.id };
    await plan(user, 'lift', 'strength', { strength });
    const lift = (await start(user, { planned_session_id: 'lift' })).json();
    expect(lift).toMatchObject({ name: 'Push', routine_id: routine.id });
    expect((await item(user, 'lift')).document).not.toHaveProperty('workoutId');
    await plan(user, 'free', 'strength', { activity: { type: 'strength' } });
    expect((await start(user, { planned_session_id: 'free' })).json().plan).toBeNull();

    await plan(user, 'smart', 'strength', { strength: { source: 'smart' } });
    await plan(user, 'rest', 'rest', {});
    const codes = ['smart', 'rest'].map(async (id) =>
      (await start(user, { planned_session_id: id })).json(),
    );
    expect((await Promise.all(codes)).map(({ code }) => code)).toEqual([
      'made_in_app',
      'nothing_to_start',
    ]);
    const two = await start(user, { planned_session_id: 'free', routine_id: routine.id });
    expect(two.statusCode).toBe(400);
  });
});
