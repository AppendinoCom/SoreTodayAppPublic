import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { backupToBatch } from '../../engine/backup/backup-to-rows.js';
import { SAMPLE_BACKUP } from '../../engine/backup/sample-backup.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
let user: string;
const deletedUsers: string[] = [];
beforeAll(async () => {
  api = await startTestApi({
    now: () => new Date('2026-12-06T09:00:00Z'),
    dependencies: {
      authAdmin: {
        deleteUser: async (id) => {
          deletedUsers.push(id);
          return 'deleted';
        },
      },
    },
  });
  user = await api.newUser();
  expect((await device(api, user).push(backupToBatch(SAMPLE_BACKUP))).rejected).toEqual([]);
});
afterAll(() => api.close());

describe('backup export', () => {
  it("gives back the app's backup the server was filled from", async () => {
    const response = await api.call(user, 'GET', '/v1/backup');
    expect(response.headers['content-disposition']).toContain('soretoday-backup-2026-12-06.json');
    expect(response.json()).toEqual({ ...SAMPLE_BACKUP, exportedAt: '2026-12-06T09:00:00.000Z' });
  });
});

describe('plan of the day', () => {
  it('finds the program day up next with the week and the changes applied', async () => {
    const today = (await api.call(user, 'GET', '/v1/plan/today?day=2026-11-30')).json();
    expect(today.program).toMatchObject({
      program_id: 'own.two-day',
      cycle: 1,
      week_number: 2,
      day_id: 'd1',
      paused: false,
      has_next_day: true,
      week_kind: 'normal',
    });
    expect(today.program.slots).toEqual([
      {
        slot_id: 'd1.bench',
        exercise_id: 'lib.bench-press',
        exercise_name: 'Bench Press',
        slot: expect.objectContaining({ sets: [{ x: 3, reps: '5', rir: 1 }] }),
      },
    ]);
    expect(today.week_plan).toMatchObject({ routine_id: 'routine-b', routine_name: 'Quick Pull' });
    expect(today.week_plan.week.map((d: { routine_id: string | null }) => d.routine_id)).toEqual([
      'routine-b',
      null,
      null,
      'routine-a',
      null,
      null,
      null,
    ]);
  });

  it('starts the program day up next as a workout', async () => {
    const started = await api.call(user, 'POST', '/v1/workouts', {
      id: 'w-next',
      program_day: true,
    });
    expect(started.json()).toMatchObject({
      program_id: 'own.two-day',
      week_number: 2,
      day_id: 'd1',
      plan: null,
    });
    expect((await api.call(user, 'DELETE', '/v1/workouts/w-next')).statusCode).toBe(204);
  });
});

describe('statistics', () => {
  it('shows the records and sessions of an exercise, warm-ups left out', async () => {
    const history = (await api.call(user, 'GET', '/v1/exercises/lib.bench-press/history')).json();
    expect(history.exercise).toEqual({ id: 'lib.bench-press', name: 'Bench Press' });
    expect(history.session_count).toBe(1);
    expect(history.records.heaviestWeight).toMatchObject({ value: 82.5, workoutId: 'w-program' });
    expect(history.records.bestOneRepMax.value).toBeCloseTo(104.5);
    expect(history.repRecords[0]).toMatchObject({ reps: 1, weight: 82.5, setReps: 8 });
    expect(history.repRecords).toHaveLength(8);
    const all = (await api.call(user, 'GET', '/v1/stats/records')).json();
    expect(
      all.exercises.find((e: { exerciseId: string }) => e.exerciseId === 'lib.bench-press'),
    ).toMatchObject({
      name: 'Bench Press',
      sessionCount: 1,
      records: { heaviestWeight: { value: 82.5 } },
    });
    expect(history.sessions[0]).toMatchObject({
      workSets: 2,
      topWeight: 82.5,
      topReps: 8,
      volume: 1237.5,
    });
    const rowing = (await api.call(user, 'GET', '/v1/exercises/own.row-erg/history')).json();
    expect(rowing.records.longestMeters.value).toBe(1250);
    expect(rowing.exercise.name).toBeNull();
  });

  it('sums up the last days of training, both ends included', async () => {
    const recent = async (query: string) =>
      (await api.call(user, 'GET', `/v1/stats/recent?${query}`)).json();
    const history = (await api.call(user, 'GET', '/v1/exercises/lib.bench-press/history')).json();
    const day = history.sessions[0].startedAt.slice(0, 10);
    const summary = await recent(`day=${day}&days=1`);
    expect(summary).toMatchObject({ from: day, to: day });
    expect(summary.workouts).toBeGreaterThan(0);
    expect(summary.work_sets).toBeGreaterThanOrEqual(2);
    // Every exercise of the sample was done once: nothing to beat yet.
    expect(summary.latest_records.map((r: { exercise_id: string }) => r.exercise_id)).not.toContain(
      'lib.bench-press',
    );
    expect(await recent('day=2020-01-07')).toEqual({
      from: '2020-01-01',
      to: '2020-01-07',
      workouts: 0,
      work_sets: 0,
      records: 0,
      latest_records: [],
    });
  });

  it('counts the sets a draft asks for and stores nothing', async () => {
    const before = (await api.call(user, 'GET', '/v1/programs')).json();
    const document = {
      id: 'draft',
      name: 'Draft',
      days: [
        {
          id: 'd1',
          name: 'Push',
          slots: [{ id: 's', exercise: 'lib.0025', sets: [{ x: 3, reps: '8', rest: 120 }] }],
        },
      ],
      weeks: [{}, { patches: { s: { sets: [{ reps: '8', rest: 120 }] } } }],
    };
    const { weeks } = (await api.call(user, 'POST', '/v1/stats/plan-volume', { document })).json();
    expect(weeks).toHaveLength(2);
    expect(weeks[0]).toMatchObject({
      week_number: 1,
      kind: 'normal',
      work_sets: 3,
      days: [{ day_id: 'd1', exercises: 1, work_sets: 3, minutes: 10 }],
      drops: [],
    });
    expect(weeks[0].muscles[0].sets).toBe(3);
    expect(weeks[1].muscles[0].sets).toBe(1);
    expect((await api.call(user, 'GET', '/v1/programs')).json()).toEqual(before);
  });

  it('counts sets per muscle and week as the app does, a timed plank among them', async () => {
    const volume = (
      await api.call(user, 'GET', '/v1/stats/weekly-volume?weeks=2&day=2026-12-04')
    ).json();
    // `Upper Back` is no muscle of the app's vocabulary, so it counts for nothing, as in the app.
    // The work sets: bench press 2, band pull-apart 1, plank 1, row erg 1.
    expect(volume.weeks).toEqual([
      { weekStart: '2026-11-23', workSets: 0, muscles: [] },
      {
        weekStart: '2026-11-30',
        workSets: 5,
        muscles: [
          { muscle: 'Abs', sets: 1, directSets: 1, indirectSets: 0 },
          { muscle: 'Rear Delts', sets: 1, directSets: 1, indirectSets: 0 },
        ],
      },
    ]);
  });

  it('gives the current week even before anything is logged in it', async () => {
    const day = '2026-12-09';
    const volume = (
      await api.call(user, 'GET', `/v1/stats/weekly-volume?weeks=2&day=${day}`)
    ).json();
    expect(volume.weeks.at(-1)).toEqual({ weekStart: '2026-12-07', workSets: 0, muscles: [] });
    expect(volume.weeks.map((week: { weekStart: string }) => week.weekStart)).toEqual([
      '2026-11-30',
      '2026-12-07',
    ]);
    const cardio = (
      await api.call(user, 'GET', `/v1/stats/weekly-cardio?weeks=2&day=${day}`)
    ).json();
    expect(cardio.weeks.at(-1)).toEqual({
      weekStart: '2026-12-07',
      seconds: 0,
      meters: 0,
      exercises: [],
    });
  });

  it("counts weeks from the lifter's first weekday, as the app synced it", async () => {
    await api.call(user, 'PATCH', '/v1/settings', {
      changes: { 'calendar.firstWeekday': 7, 'calendar.utcOffsetMinutes': 60 },
    });
    const volume = (
      await api.call(user, 'GET', '/v1/stats/weekly-volume?weeks=2&day=2026-12-04')
    ).json();
    expect(volume.weeks.map((week: { weekStart: string }) => week.weekStart)).toEqual([
      '2026-11-22',
      '2026-11-29',
    ]);
    await api.call(user, 'PATCH', '/v1/settings', {
      changes: { 'calendar.firstWeekday': null, 'calendar.utcOffsetMinutes': null },
    });
  });

  it('adds up cardio time and distance per week, apart from muscle volume', async () => {
    const cardio = (
      await api.call(user, 'GET', '/v1/stats/weekly-cardio?weeks=2&day=2026-12-04')
    ).json();
    expect(cardio.weeks).toEqual([
      { weekStart: '2026-11-23', seconds: 0, meters: 0, exercises: [] },
      {
        weekStart: '2026-11-30',
        seconds: 300,
        meters: 1250,
        exercises: [{ exerciseId: 'own.row-erg', sessions: 1, seconds: 300, meters: 1250 }],
      },
    ]);
  });

  it("finds exercises among the lifter's and the library's", async () => {
    const found = (
      await api.call(user, 'GET', '/v1/exercises/search?q=bench%20press&limit=5')
    ).json();
    expect(found.exercises[0]).toMatchObject({
      id: 'lib.bench-press',
      name: 'Bench Press',
      source: 'library',
    });
    expect(found.exercises.length).toBeGreaterThan(1);
    expect(found.exercises.slice(1).every((e: { id: string }) => /^lib\.\d+$/.test(e.id))).toBe(
      true,
    );
    const archived = (await api.call(user, 'GET', '/v1/exercises/search?q=plank')).json();
    expect(archived.exercises.map((e: { id: string }) => e.id)).not.toContain('plank-hold');
  });
});

describe('account deletion', () => {
  it("removes every row of the lifter and the sign-in, and nobody else's", async () => {
    const other = await api.newUser();
    await api.call(other, 'POST', '/v1/body-weights', { day: '2026-12-01', kilograms: 70 });
    await api.call(user, 'POST', '/v1/api-keys', { name: 'mcp' });
    const deleted = await api.call(user, 'DELETE', '/v1/account');
    expect(deleted.json()).toMatchObject({ auth_user: 'deleted' });
    expect(deleted.json().deleted_rows).toBeGreaterThan(30);
    expect(deletedUsers).toEqual([user]);
    expect((await api.call(user, 'GET', '/v1/workouts')).json().workouts).toEqual([]);
    expect((await api.call(user, 'GET', '/v1/api-keys')).json().api_keys).toEqual([]);
    expect((await device(api, user).pullAll()).workouts).toBeUndefined();
    expect((await api.call(other, 'GET', '/v1/body-weights')).json().weigh_ins).toHaveLength(1);
  });
});
