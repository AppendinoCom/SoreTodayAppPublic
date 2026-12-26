import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';

let api: TestApi;
const { as, linkedPair } = coachingClient(() => api);

// Wednesday 22 April 2026: its week runs from Monday the 20th.
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-04-22T18:00:00Z') });
});
afterAll(() => api.close());

/** The library's run. */
const RUN = 'lib.0685';
const AT = '2026-04-22T10:00:00.000000Z';
const row = (id: string, data: object) => ({ id, updated_at: AT, data });

interface Logged {
  day: string;
  exercise: string;
  weight?: number;
  reps?: number;
  seconds?: number;
  meters?: number;
  program?: { cycle: number; week: number; day: string };
}

/** A finished workout with three alike sets of one exercise. */
function rowsOf(log: Logged[]) {
  const workouts = log.map(({ day, program }, i) =>
    row(`w${i}`, {
      started_at: `${day}T12:00:00.000000Z`,
      completed_at: `${day}T13:00:00.000000Z`,
      ...(program && {
        program_id: 'block',
        cycle: program.cycle,
        week_number: program.week,
        day_id: program.day,
      }),
    }),
  );
  const exercises = log.map(({ exercise }, i) =>
    row(`e${i}`, { workout_id: `w${i}`, exercise_id: exercise, position: 0 }),
  );
  const sets = log.flatMap(({ day, weight, reps, seconds, meters }, i) =>
    [0, 1, 2].map((n) =>
      row(`s${i}-${n}`, {
        workout_exercise_id: `e${i}`,
        set_index: n,
        type: 'working',
        logged_at: `${day}T12:10:00.000000Z`,
        weight,
        reps,
        seconds,
        meters,
      }),
    ),
  );
  return { workouts, workout_exercises: exercises, logged_sets: sets };
}

const slot = (id: string, exercise: string) => ({ id, exercise, sets: [{ x: 4, reps: '5' }] });
const program = {
  id: 'block',
  name: 'Block',
  weeks: [{}, {}],
  days: [
    { id: 'a', name: 'A', slots: [slot('a1', 'press')] },
    { id: 'b', name: 'B', slots: [slot('b1', 'press')] },
  ],
};

async function lifter(): Promise<string> {
  const user = await api.newUser();
  await api.call(user, 'POST', '/v1/exercises', {
    id: 'press',
    name: 'Press',
    primary_muscles: ['Chest'],
    secondary_muscles: ['Triceps'],
  });
  await api.call(user, 'POST', '/v1/programs', { document: program });
  const block = (week: number, day: string) => ({ cycle: 1, week, day });
  const pushed = await api.call(user, 'POST', '/v1/sync/push', {
    rows: {
      ...rowsOf([
        { day: '2026-03-03', exercise: 'press', weight: 80, reps: 5 },
        { day: '2026-03-10', exercise: 'press', weight: 80, reps: 5 },
        { day: '2026-04-07', exercise: 'press', weight: 85, reps: 5, program: block(1, 'a') },
        { day: '2026-04-14', exercise: 'press', weight: 90, reps: 5, program: block(2, 'a') },
        { day: '2026-04-21', exercise: RUN, seconds: 600, meters: 2000 },
      ]),
      body_weights: [
        row('b1', { day: '2026-04-01', kilograms: 82 }),
        row('b2', { day: '2026-04-10', kilograms: 81 }),
        row('b3', { day: '2026-04-21', kilograms: 80 }),
      ],
      settings: [row('bodyWeightGoal', { value: 78 })],
    },
  });
  expect(pushed.statusCode, pushed.body).toBe(200);
  return user;
}

let user: string;
beforeAll(async () => {
  user = await lifter();
});
const get = async (path: string, who = user) => {
  const answer = await api.call(who, 'GET', path);
  expect(answer.statusCode, `${path}: ${answer.body}`).toBe(200);
  return answer.json();
};

describe('training over a period', () => {
  it('gives the totals of the period, those before and a series of weeks', async () => {
    const view = await get('/v1/stats/training?weeks=4');
    expect(view.period).toMatchObject({ from: '2026-03-30', to: '2026-04-22', days: 24 });
    // Weight, estimate, as many reps with more weight and volume, twice.
    expect(view.totals).toMatchObject({ workouts: 3, sets: 9, median_seconds: 3600, records: 8 });
    // Two days of the first week, and the one done of the last week trained.
    expect(view.totals).toMatchObject({ planned: 3, done: 2 });
    expect(view.before).toMatchObject({ workouts: 2, planned: 0 });
    expect(view.series.map((week: { workouts: number }) => week.workouts)).toEqual([0, 1, 1, 1]);
    expect(view.program_weeks).toHaveLength(2);
    expect(view.first_day).toBe('2026-03-03');
  });

  it('splits the whole log by month when asked', async () => {
    const view = await get('/v1/stats/training?by=month');
    expect(view.before).toBeNull();
    expect(view.series.map((month: { from: string }) => month.from)).toEqual([
      '2026-03-02',
      '2026-04-01',
    ]);
  });

  it('answers an empty log', async () => {
    const nobody = await api.newUser();
    const paths = ['training', 'progress', 'activity', 'muscles', 'recovery', 'exercises'];
    for (const path of [...paths, 'muscles/Chest', 'exercises/press', 'record-events', 'cardio'])
      await get(`/v1/stats/${path}`, nobody);
    expect(await get('/v1/stats/workout-records', nobody)).toEqual({ workouts: [] });
    expect(await get('/v1/stats/progress', nobody)).toMatchObject({
      verdict: 'noData',
      insights: [],
    });
    expect((await get('/v1/body-weights/trend', nobody)).latest).toBeNull();
    expect((await get('/v1/body-measurements/trend', nobody)).series).toEqual([]);
  });

  it('refuses a period out of bounds and a muscle there is not', async () => {
    expect((await api.call(user, 'GET', '/v1/stats/training?weeks=0')).statusCode).toBe(400);
    expect((await api.call(user, 'GET', '/v1/stats/muscles/Elbow')).statusCode).toBe(404);
  });
});

describe('muscles over a period', () => {
  it('compares with the weeks of the program that are behind', async () => {
    const view = await get('/v1/stats/muscles?weeks=4');
    const chest = view.muscles.find((entry: { muscle: string }) => entry.muscle === 'Chest');
    expect(chest).toMatchObject({
      now: { sets: 6 },
      series: [0, 3, 3, 0],
      last_trained_on: '2026-04-14',
      days_since: 8,
      recovery: { freshness: 1, is_ready: true, ready_at: null },
    });
    const { muscles } = await get('/v1/stats/progress?weeks=4');
    const { muscle, ...stands } = muscles.find(
      (entry: { muscle: string }) => entry.muscle === 'Chest',
    );
    expect(muscle).toBe('Chest');
    expect(stands.lifts[0]).toMatchObject({ exercise_name: 'Press' });
    expect(chest.progress).toEqual(stands);
    expect(view.plan).toEqual({
      weeks: 1,
      muscles: [
        { muscle: 'Chest', planned: 8, done: 3 },
        { muscle: 'Triceps', planned: 4, done: 1.5 },
      ],
    });
  });

  it('says when the legs, the pushing and the pulling muscles are ready', async () => {
    const pusher = await api.newUser();
    await api.call(pusher, 'POST', '/v1/exercises', {
      ...{ id: 'press', name: 'Press', primary_muscles: ['Chest'] },
    });
    const rows = rowsOf([{ day: '2026-04-22', exercise: 'press', weight: 80, reps: 5 }]);
    await api.call(pusher, 'POST', '/v1/sync/push', { rows });
    const { parts, tired } = await get('/v1/stats/recovery', pusher);
    expect(parts).toMatchObject([
      { part: 'legs', freshness: 1, ready_on: null },
      { part: 'push', ready_on: '2026-04-23' },
      { part: 'pull', freshness: 1, ready_at: null },
    ]);
    expect(parts[1].freshness).toBeLessThan(1);
    expect(tired).toMatchObject([{ muscle: 'Chest', ready_on: '2026-04-23' }]);
  });

  it('names the muscles that still recover, the most tired first', async () => {
    const pusher = await api.newUser();
    const press = { name: 'Press', primary_muscles: ['Chest'], secondary_muscles: ['Triceps'] };
    await api.call(pusher, 'POST', '/v1/exercises', { id: 'press', ...press });
    const set = { day: '2026-04-22', exercise: 'press', weight: 80, reps: 5 };
    const rows = rowsOf(Array.from({ length: 8 }, () => set));
    await api.call(pusher, 'POST', '/v1/sync/push', { rows });
    const { tired } = await get('/v1/stats/recovery', pusher);
    expect(tired[0]).toMatchObject({ muscle: 'Chest', ready_on: expect.any(String) as string });
    expect(tired.map(({ freshness }: { freshness: number }) => freshness)).toEqual(
      tired.map(({ freshness }: { freshness: number }) => freshness).toSorted(),
    );
  });

  it('judges the whole weeks against the range of the goal and level', async () => {
    const chestOf = async () => {
      const view = await get('/v1/stats/muscles?weeks=4');
      const chest = view.muscles.find((entry: { muscle: string }) => entry.muscle === 'Chest');
      return { aim: view.aim, chest };
    };
    const usual = await chestOf();
    expect(usual.aim).toEqual({
      goal: 'buildMuscle',
      level: 'intermediate',
      is_goal_set: false,
      is_level_set: false,
    });
    expect(usual.chest).toMatchObject({
      graded_as: 'Chest',
      range: [10, 20],
      load: { state: 'farBelow', sets_per_week: 2, weeks: 3 },
      recent: { sets_per_week: 1.5, load: 'farBelow', outlook: 'under' },
    });
    const profile = (value: unknown) =>
      api.call(user, 'PATCH', '/v1/settings', { changes: { trainingProfile: value } });
    await profile({ goal: 'getStronger', level: 'beginner' });
    const stronger = await chestOf();
    expect(stronger.aim).toMatchObject({ goal: 'getStronger', is_goal_set: true });
    expect(stronger.chest).toMatchObject({ range: [4, 14], load: { state: 'below' } });
    await profile(null);
  });

  it('looks at the week that is over, or at days picked by hand, day by day', async () => {
    const chestOf = async (query: string) => {
      const view = await get(`/v1/stats/muscles?${query}`);
      const chest = view.muscles.find((entry: { muscle: string }) => entry.muscle === 'Chest');
      return { ...view, chest };
    };
    const last = await chestOf('past=true&by=day');
    expect(last.period).toMatchObject({ from: '2026-04-13', to: '2026-04-19', weeks: 1 });
    expect(last.buckets).toHaveLength(7);
    expect(last.chest.series.reduce((sum: number, sets: number) => sum + sets, 0)).toBe(
      last.chest.now.sets,
    );
    expect(last.chest.load).toMatchObject({ weeks: 1 });
    const picked = await chestOf('from=2026-04-13&to=2026-04-19&by=day');
    expect([picked.period, picked.buckets]).toEqual([last.period, last.buckets]);
    expect(picked.chest.now).toEqual(last.chest.now);
    const one = await get('/v1/stats/muscles/chest?from=2026-04-01&to=2026-04-14');
    expect(one.period).toMatchObject({ days: 14, weeks: 2 });
    for (const query of ['from=2026-04-13', 'from=2026-04-19&to=2026-04-13'])
      expect((await api.call(user, 'GET', `/v1/stats/muscles?${query}`)).statusCode).toBe(400);
  });

  it('names what a muscle was fed by', async () => {
    const view = await get('/v1/stats/muscles/chest?weeks=8');
    expect(view.exercises).toMatchObject([
      { exercise_id: 'press', exercise_name: 'Press', is_primary: true, sets: 12, workouts: 4 },
    ]);
    expect(view.workouts.map((workout: { sets: number }) => workout.sets)).toEqual([3, 3, 3, 3]);
    expect(view.workouts[0].name).toBe('A');
  });
});

describe('exercises over a period', () => {
  it('lists every one with its best set and change', async () => {
    const { exercises } = await get('/v1/stats/exercises?weeks=8');
    expect(exercises).toMatchObject([
      { exercise_id: RUN, is_cardio: true, meters: 6000, pace: 300 },
      { exercise_id: 'press', sessions: 4, top: { weight: 90 }, measure: 'oneRepMax' },
    ]);
    expect(exercises[1].change).toBeCloseTo(90 / 80 - 1);
  });

  it('gives an exercise whole: sessions with sets, records and what they beat', async () => {
    const view = await get('/v1/stats/exercises/press');
    expect(view).toMatchObject({ name: 'Press', is_cardio: false, stalled: null });
    expect(view.sessions).toHaveLength(4);
    expect(view.sessions[0]).toMatchObject({
      program: { program_id: 'block', name: 'Block', week_number: 2 },
      records: expect.arrayContaining(['weight', 'oneRepMax', 'volume']),
      sets: [{ weight: 90 }, { weight: 90 }, { weight: 90 }],
    });
    expect(view.rep_records[0]).toMatchObject({ weight: 90, set_reps: 5 });
    const short = await get('/v1/stats/exercises/press?weeks=2');
    expect(short.summary).toMatchObject({ exercise_id: 'press', sessions_ever: 4 });
    expect(short.sessions).toHaveLength(4);
    expect(
      short.sessions.filter((session: { is_in_period: boolean }) => session.is_in_period),
    ).toHaveLength(short.summary.sessions);
    expect(short.summary.sessions).toBeLessThan(4);
    const perWorkout = (await get('/v1/stats/workout-records')).workouts;
    const all = (await get('/v1/stats/record-events')).events;
    expect(perWorkout.length).toBeGreaterThan(0);
    for (const { workout_id: id, records } of perWorkout)
      expect(all.filter((event: { workout_id: string }) => event.workout_id === id)).toHaveLength(
        records,
      );
    const { events, before } = await get('/v1/stats/record-events?weeks=4');
    expect(before).toBe(0);
    expect(events[0]).toMatchObject({ exercise_name: 'Press', muscles: ['Chest'] });
    expect(events.find((event: { kind: string }) => event.kind === 'weight')).toMatchObject({
      value: 90,
      previous: 85,
      previous_weight: 85,
    });
  });
});

describe('an exercise whose load is a band', () => {
  const banded = (id: string, day: string, ...sets: [string, number][]) => ({
    workouts: [row(id, { started_at: `${day}T12:00:00.000000Z` })],
    workout_exercises: [row(`e-${id}`, { workout_id: id, exercise_id: 'pull', position: 0 })],
    logged_sets: sets.map(([weight_text, reps], set_index) =>
      row(`${id}-${set_index}`, {
        ...{ workout_exercise_id: `e-${id}`, set_index, type: 'working', weight_text, reps },
        logged_at: `${day}T12:10:00.000000Z`,
      }),
    ),
  });
  const trained = async (name: string, equipment: string[], more: object = {}) => {
    const who = await api.newUser();
    await api.call(who, 'POST', '/v1/exercises', { id: 'pull', name, equipment });
    const bands = [
      { color: '#F9D648', minKg: 5, maxKg: 15 },
      { color: '#D94141', name: 'Strong', minKg: 20, maxKg: 30 },
    ];
    const gym = row('g', { name: 'G', position: 0, equipment: ['band'], weights: { bands } });
    for (const rows of [
      { gyms: [gym], settings: [row('activeGym', { value: 'g' })], ...more },
      banded('b1', '2026-04-07', ['Red', 8], ['Yellow', 12]),
      banded('b2', '2026-04-14', ['Strong', 10], ['yellow', 15], ['Own', 30]),
    ]) {
      const pushed = await api.call(who, 'POST', '/v1/sync/push', { rows });
      expect(pushed.statusCode, pushed.body).toBe(200);
    }
    return (await get('/v1/stats/exercises/pull', who)).list_records;
  };

  it('has its hardest value with what it is estimated to load, and the most reps at each', async () => {
    const strong = { label: 'Strong', color: '#D94141', reps: 10, workout_id: 'b2' };
    expect(await trained('Band Fly', ['band'])).toMatchObject({
      hardest: { ...strong, estimated_weight: 25 },
      most_reps: [strong, { label: 'Yellow', reps: 15, workout_id: 'b2' }],
      // The hardest value of each workout; one that is on no list has no place among the steps.
      steps: {
        values: [{ label: 'Yellow' }, { label: 'Strong', color: '#D94141' }],
        points: [
          { value: 1, reps: 8, workout_id: 'b1' },
          { value: 1, reps: 10, workout_id: 'b2' },
        ],
      },
    });
  });

  it('takes the band off the body where it helps, once the body was weighed', async () => {
    const assisted = ['Assisted Pull-Up', ['band', 'pull-up-bar']] as const;
    const yellow = { label: 'Yellow', reps: 15 };
    expect((await trained(assisted[0], [...assisted[1]])).hardest).toMatchObject({
      ...{ ...yellow, estimated_weight: null },
    });
    const body_weights = [
      row('w1', { day: '2026-04-01', kilograms: 82 }),
      row('w2', { day: '2026-04-20', kilograms: 80 }),
    ];
    expect((await trained(assisted[0], [...assisted[1]], { body_weights })).hardest).toMatchObject({
      ...{ ...yellow, estimated_weight: 70 },
    });
  });

  it('has none where the load is typed', async () => {
    expect((await get('/v1/stats/exercises/press')).list_records).toBeNull();
  });
});

describe('cardio, activity and body over time', () => {
  it('sums cardio by week and activity', async () => {
    const view = await get('/v1/stats/cardio?weeks=4');
    expect(view.now).toMatchObject({ seconds: 1800, meters: 6000, sessions: 1 });
    expect(view.series.at(-1)).toMatchObject({ seconds: 1800 });
    expect(view.modalities).toHaveLength(1);
  });

  it('has the zones and the bests of each activity', async () => {
    const own = await api.newUser();
    const log = (body: object) =>
      api.call(own, 'POST', '/v1/cardio/log', { activity: 'run', seconds: 1800, ...body });
    await log({
      started_at: '2026-04-21T07:00:00.000Z',
      meters: 5000,
      details: { zones: [60, 1200, 540, 0, 0], hrMax: 171 },
    });
    await log({ activity: 'swim', started_at: '2026-04-14T07:00:00.000Z' });
    const view = (await api.call(own, 'GET', '/v1/stats/cardio?weeks=4')).json();
    expect(view.series.slice(-2)).toMatchObject([
      { from: '2026-04-13', seconds: 1800, modalities: [{ modality: 'swim', sessions: 1 }] },
      { from: '2026-04-20', meters: 5000, zone_seconds: [60, 1200, 540, 0, 0] },
    ]);
    expect(view.on_target).toBeCloseTo(1200 / 1800);
    const run = view.modalities.find((each: { modality: string }) => each.modality === 'run');
    expect(run).toMatchObject({
      zone_seconds: [60, 1200, 540, 0, 0],
      best: [
        { meters: 1000, seconds: 360 },
        { meters: 5000, seconds: 1800 },
      ],
      longest: { seconds: 1800 },
    });
  });

  it('shades the days of a year', async () => {
    const view = await get('/v1/stats/activity?year=2026');
    expect(view).toMatchObject({ workouts: 5, training_days: 5, longest_run: 3, current_run: 3 });
    expect(view.counts).toEqual({ week: 1, month: 3, total: 5 });
    expect(view.days[0]).toMatchObject({ day: '2026-03-03', sets: 3, workout_ids: ['w0'] });
  });

  it('follows the weight to the goal of the settings', async () => {
    const view = await get('/v1/body-weights/trend?weeks=4');
    expect(view).toMatchObject({ latest: { kilograms: 80 }, goal: { goal: 78, left: -2 } });
    expect(view.rate.kilograms_per_week).toBeLessThan(0);
  });

  it('gives each measurement its series and the composition of days with a weight', async () => {
    const log = (day: string, kind: string, value: number) =>
      api.call(user, 'POST', '/v1/body-measurements', { day, kind, value });
    await log('2026-04-01', 'waist', 90);
    await log('2026-04-21', 'waist', 88);
    await log('2026-04-21', 'body_fat', 20);
    const view = await get('/v1/body-measurements/trend?weeks=8');
    expect(view.series.map((entry: { kind: string }) => entry.kind)).toEqual(['body_fat', 'waist']);
    expect(view.series[1]).toMatchObject({ since_start: { change: -2, since: '2026-04-01' } });
    expect(view.composition).toEqual([
      { day: '2026-04-21', kilograms: 80, body_fat: 20, fat_mass: 16, lean_mass: 64 },
    ]);
  });
});

describe('a coach looking at a client', () => {
  it('sees the training and nobody else does', async () => {
    const { coach, client } = await linkedPair();
    const seen = await as(coach, 'GET', '/v1/stats/training?weeks=4', undefined, client);
    expect(seen.statusCode, seen.body).toBe(200);
    const stranger = await as(user, 'GET', '/v1/stats/training?weeks=4', undefined, client);
    expect(stranger.statusCode).toBe(403);
    expect((await api.anonymous('GET', '/v1/stats/training')).statusCode).toBe(401);
  });
});
