import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device, T } from '../../testing/sync-client.js';

let api: TestApi;
// Wednesday 23 December 2026: the week starts on Monday the 21st.
let clock = Date.parse('2026-12-23T12:00:00Z');
const nextClock = () => new Date(clock++);
const { as, linkedPair } = coachingClient(() => api);

beforeAll(async () => {
  api = await startTestApi({ now: nextClock });
});
afterAll(() => api.close());

const set = (id: string, exercise: string, weight: number, at: string) => ({
  id,
  updated_at: T(1),
  data: {
    workout_exercise_id: exercise,
    set_index: 0,
    type: 'working',
    weight,
    reps: 5,
    logged_at: at,
  },
});

/** Bench at 80 kg on the 14th, at 85 kg on Tuesday the 22nd; a planned session missed on Monday. */
async function clientWithWeek() {
  const pair = await linkedPair();
  const workout = (id: string, day: string) => ({
    id,
    updated_at: T(1),
    data: {
      started_at: `${day}T08:00:00.000Z`,
      completed_at: `${day}T09:00:00.000Z`,
      name: `Bench ${day}`,
    },
  });
  const exercise = (id: string, workoutId: string) => ({
    id,
    updated_at: T(1),
    data: { workout_id: workoutId, exercise_id: 'lib.bench-press', position: 0 },
  });
  const pushed = await device(api, pair.client).push({
    workouts: [workout('w-old', '2026-12-14'), workout('w-new', '2026-12-22')],
    workout_exercises: [exercise('we-old', 'w-old'), exercise('we-new', 'w-new')],
    logged_sets: [
      set('s-old', 'we-old', 80, '2026-12-14T08:10:00.000Z'),
      set('s-new', 'we-new', 85, '2026-12-22T08:10:00.000Z'),
    ],
  });
  expect(pushed.rejected, JSON.stringify(pushed.rejected)).toEqual([]);
  // A managed client's plan is the coach's to write.
  for (const [id, day] of [
    ['p-mon', '2026-12-21'],
    ['p-tue', '2026-12-22'],
    ['p-fri', '2026-12-25'],
  ]) {
    const put = await as(
      pair.coach,
      'PUT',
      `/v1/planned-sessions/${id}`,
      { day, kind: 'strength', document: { title: 'Upper' } },
      pair.client,
    );
    expect(put.statusCode, put.body).toBeLessThan(300);
  }
  return pair;
}

describe("a coach's overview of clients", () => {
  it('counts the week, the records and the last workout with the app rules', async () => {
    const { coach, client } = await clientWithWeek();
    const answer = await api.call(coach, 'GET', '/v1/coach/overview');
    expect(answer.statusCode, answer.body).toBe(200);
    const [summary] = answer.json().clients;
    expect(summary.client.user_id).toBe(client);
    expect(summary.last_workout).toMatchObject({
      id: 'w-new',
      title: 'Bench 2026-12-22',
      records: 4,
    });
    expect(summary.week).toEqual({ start: '2026-12-21', done: 1, planned: 3, records: 4 });
    const kinds = answer
      .json()
      .feed.map((event: { kind: string; day: string | null }) => [event.kind, event.day]);
    expect(kinds).toContainEqual(['planned_missed', '2026-12-21']);
    expect(kinds).not.toContainEqual(['planned_missed', '2026-12-22']);
  });

  it('says an activity left out on purpose was skipped, not missed', async () => {
    const { coach, client } = await linkedPair();
    const activity = { type: 'swim', effort: 'easy', importance: 'routine', skipped: true };
    const session = { day: '2026-12-21', kind: 'cardio', document: { activity } };
    const put = await as(coach, 'PUT', '/v1/planned-sessions/swim', session, client);
    expect(put.statusCode, put.body).toBeLessThan(300);
    const overview = await api.call(coach, 'GET', '/v1/coach/overview');
    expect(overview.json().feed).toEqual([]);
    const url = `/v1/coach/clients/${client}/calendar?from=2026-12-21&to=2026-12-21`;
    const [planned] = (await api.call(coach, 'GET', url)).json().planned;
    expect(planned).toMatchObject({ id: 'swim', status: 'skipped' });
  });

  it('tells a run still to come by its first day, and puts skipped days in the feed', async () => {
    const { coach, client } = await clientWithWeek();
    const document = {
      id: 'prog',
      name: 'Base',
      days: ['d1', 'd2'].map((id) => ({
        id,
        name: `Day ${id.slice(1)}`,
        slots: [{ id: `${id}.a`, exercise: 'lib.0002' }],
      })),
      weeks: [{}, {}, {}, {}],
    };
    await as(coach, 'POST', '/v1/programs', { document }, client);
    const later = { program_id: 'prog', start_day: '2026-12-28' };
    await as(coach, 'POST', '/v1/program-runs', later, client);
    const waiting = (await api.call(coach, 'GET', '/v1/coach/overview')).json().clients[0];
    expect(waiting.program).toMatchObject({ week: 1, weeks: 4, starts_on: '2026-12-28' });

    const now = { program_id: 'prog', start_day: '2026-12-21', restart: true };
    await as(coach, 'POST', '/v1/program-runs', now, client);
    const skip = { week_number: 1, day_id: 'd1' };
    expect((await api.call(client, 'POST', '/v1/program-runs/prog/skip', skip)).statusCode).toBe(
      200,
    );
    const overview = (await api.call(coach, 'GET', '/v1/coach/overview')).json();
    expect(overview.clients[0].program).toMatchObject({ week: 1, starts_on: null });
    expect(overview.feed).toContainEqual(
      expect.objectContaining({
        kind: 'day_skipped',
        title: 'Day 1',
        program_name: 'Base',
        week_number: 1,
      }),
    );
  });

  it("files the client's events after the link as notifications, once", async () => {
    const { coach, client } = await clientWithWeek();
    await device(api, client).push({
      workouts: [
        {
          id: 'w-after',
          updated_at: T(30, 13),
          data: {
            started_at: '2026-12-23T13:00:00.000Z',
            completed_at: '2026-12-23T13:30:00.000Z',
          },
        },
      ],
    });
    const training = (body: {
      notifications: { kind: string; payload: { workout_id?: string } }[];
    }) =>
      body.notifications
        .filter((n) => n.kind === 'workout_finished' || n.kind === 'planned_missed')
        .map((n) => [n.kind, n.payload.workout_id]);
    const first = await api.call(coach, 'GET', '/v1/coach/notifications');
    expect(training(first.json())).toEqual([['workout_finished', 'w-after']]);
    await api.call(coach, 'GET', '/v1/coach/overview');
    const again = await api.call(coach, 'GET', '/v1/coach/notifications');
    expect(training(again.json())).toEqual([['workout_finished', 'w-after']]);
  });

  it('shows a client calendar with workouts, plan and notes, and refuses another coach', async () => {
    const { coach, client } = await clientWithWeek();
    await as(coach, 'PUT', '/v1/day-notes/n1', { day: '2026-12-25', body: 'Easy day.' }, client);
    const calendar = await api.call(
      coach,
      'GET',
      `/v1/coach/clients/${client}/calendar?from=2026-12-01&to=2026-12-31`,
    );
    expect(calendar.statusCode, calendar.body).toBe(200);
    expect(calendar.json().workouts.map((w: { id: string }) => w.id)).toEqual(['w-old', 'w-new']);
    const standing = calendar
      .json()
      .planned.map(({ id, status }: { id: string; status: string }) => [id, status]);
    // Monday passed without a workout, as the feed says; Tuesday has one.
    expect(standing.sort()).toEqual([
      ['p-fri', 'upcoming'],
      ['p-mon', 'missed'],
      ['p-tue', 'done'],
    ]);
    expect(calendar.json().notes.map((n: { body: string }) => n.body)).toEqual(['Easy day.']);
    const stranger = await api.newUser();
    const refused = await api.call(
      stranger,
      'GET',
      `/v1/coach/clients/${client}/calendar?from=2026-12-01&to=2026-12-31`,
    );
    expect(refused.statusCode).toBe(404);
  });
});

describe("a coach's private notes about a client", () => {
  it('are kept, changed and deleted by the coach, and nobody else reaches them', async () => {
    const { coach, client } = await linkedPair();
    const url = `/v1/coach/clients/${client}/notes`;
    const added = await api.call(coach, 'POST', url, { body: 'Knee hurts on deep squats.' });
    expect(added.statusCode, added.body).toBe(201);
    const id = added.json().id as string;
    const changed = await api.call(coach, 'PATCH', `${url}/${id}`, { body: 'Knee better.' });
    expect(changed.json().body).toBe('Knee better.');
    expect((await api.call(coach, 'GET', url)).json().notes).toHaveLength(1);
    expect((await api.call(client, 'GET', `/v1/coach/clients/${coach}/notes`)).statusCode).toBe(
      404,
    );
    expect((await api.call(coach, 'DELETE', `${url}/${id}`)).statusCode).toBe(204);
    expect((await api.call(coach, 'GET', url)).json().notes).toEqual([]);
  });
});

describe('coach mode', () => {
  it('is on with the setting or with an active client, off otherwise', async () => {
    const lifter = await api.newUser();
    expect((await api.call(lifter, 'GET', '/v1/coach/profile')).json().coach_mode).toBe(false);
    await api.call(lifter, 'PATCH', '/v1/settings', { changes: { 'coaching.coachMode': true } });
    expect((await api.call(lifter, 'GET', '/v1/coach/profile')).json().coach_mode).toBe(true);
    const { coach } = await linkedPair();
    expect((await api.call(coach, 'GET', '/v1/coach/profile')).json()).toMatchObject({
      coach_mode: true,
      clients: 1,
    });
  });
});
