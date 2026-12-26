import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../../testing/coaching-client.js';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import { device, T } from '../../../testing/sync-client.js';
import type { LiveExercise, LiveWorkout } from './live.schemas.js';

/** What the sheet suggests; the rules themselves are in `testing/weight-tips.shared.test.ts`. */

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-22T09:00:00Z') });
});
afterAll(() => api.close());
const { as, linkedPair } = coachingClient(() => api);

const BENCH = 'lib.0025';

const slot = (more: object = {}) => ({
  ...{ id: 's1', exercise: BENCH, warmups: [{ reps: '5' }] },
  sets: [{ x: 2, reps: '6-8', rir: 1 }],
  ...more,
});

interface Before {
  /** Days before the workout. */
  days: number;
  /** Weight and reps of the working sets. */
  sets: [number | null, number, string?][];
  data?: object;
}

interface Setup {
  routine?: object;
  before?: Before[];
  settings?: Record<string, unknown>;
  gym?: object;
  workout?: object;
}

const DAY_MS = 24 * 60 * 60 * 1000;
const START = Date.parse('2026-12-22T08:30:00Z');

/** Rows of an earlier workout of the exercise. */
function earlier({ days, sets, data }: Before, at: number, exercise: string) {
  const started = new Date(START - days * DAY_MS);
  return {
    workout: { id: `w${at}`, updated_at: T(1), data: { started_at: started, ...data } },
    exercise: {
      id: `e${at}`,
      updated_at: T(1),
      data: { workout_id: `w${at}`, exercise_id: exercise, slot_id: 's1', position: 0 },
    },
    sets: sets.map(([weight, reps, text], index) => ({
      id: `l${at}.${index}`,
      updated_at: T(1),
      data: {
        ...{ workout_exercise_id: `e${at}`, set_index: index, type: 'working', weight, reps },
        ...{ weight_text: text ?? null, logged_at: new Date(started.getTime() + 60_000) },
      },
    })),
  };
}

/** A lifter in the middle of a workout planned by a routine of one exercise. */
async function training(setup: Setup = {}, user?: string): Promise<string> {
  const lifter = user ?? (await api.newUser());
  const plan = { id: 'r', name: 'Push', slots: [slot()], ...setup.routine };
  const exercise = (plan.slots[0] as { exercise: string }).exercise;
  const past = (setup.before ?? []).map((each, at) => earlier(each, at, exercise));
  const settings = { ...setup.settings, ...(setup.gym && { activeGym: 'g' }) };
  const now = { started_at: new Date(START), plan, ...setup.workout };
  const pushed = await device(api, lifter).push({
    workouts: [...past.map((each) => each.workout), { id: 'w', updated_at: T(1), data: now }],
    workout_exercises: past.map((each) => each.exercise),
    logged_sets: past.flatMap((each) => each.sets),
    settings: Object.entries(settings).map(([id, value]) => ({
      ...{ id, updated_at: T(1), data: { value } },
    })),
    ...(setup.gym && {
      gyms: [{ id: 'g', updated_at: T(1), data: { name: 'G', position: 0, ...setup.gym } }],
    }),
  });
  expect(pushed.rejected).toEqual([]);
  return lifter;
}

const read = async (user: string): Promise<LiveWorkout> => {
  const response = await api.call(user, 'GET', '/v1/workouts/w/sheet');
  expect(response.statusCode, response.body).toBe(200);
  return response.json();
};
const exerciseOf = async (user: string): Promise<LiveExercise> => (await read(user)).exercises[0]!;
const tipsOf = ({ lines }: LiveExercise) => lines.map((line) => line.tip);

const log = async (user: string, type: string, index: number, values: object) => {
  const change = { kind: 'log_set', exercise_id: BENCH, slot_id: 's1', type, set_index: index };
  const response = await api.call(user, 'POST', '/v1/workouts/w/sheet/changes', {
    changes: [{ ...change, values }],
  });
  expect(response.statusCode, response.body).toBe(200);
  return (response.json() as LiveWorkout).exercises[0]!;
};

describe('what to do in the sets of a workout', () => {
  it('says nothing about an exercise never trained', async () => {
    const exercise = await exerciseOf(await training());
    expect(tipsOf(exercise)).toEqual([null, null, null]);
    expect(exercise).toMatchObject({ easy_week: null, break_days: null, progression: null });
  });

  it('goes by last time, and by the sets of today once there are any', async () => {
    const user = await training({
      before: [
        {
          days: 3,
          sets: [
            [80, 8],
            [80, 7],
          ],
        },
      ],
    });
    const exercise = await exerciseOf(user);
    expect(tipsOf(exercise)).toMatchObject([
      { reason: 'warmup', weight: 47.5, reps_min: 5, factor: 0.6 },
      { reason: 'historyIncrease', trend: 'up', weight: 82.5, reps_min: 6, reps_max: 8 },
      { reason: 'aimHigher', trend: 'steady', weight: 80, reps_min: 8, base_reps: 7 },
    ]);
    // The reps of last time in the range; what was done then stays beside them.
    expect(exercise.lines[1]).toMatchObject({
      tip: { values: { weight: 82.5, reps: 8, rir: null }, base_weight: 80 },
      ...{ previous: { weight: 80, reps: 8 }, suggested: { weight: 80, reps: 8 } },
    });

    const after = await log(user, 'working', 0, { weight: 82.5, reps: 4, rir: 0 });
    expect(after.lines[2]?.tip).toMatchObject({ reason: 'sessionDecrease', base_weight: 82.5 });
    expect(after.lines[2]?.tip?.weight).toBeLessThan(82.5);
  });

  it('says since when the workouts of an exercise count', async () => {
    const user = await training({ before: [{ days: 3, sets: [[80, 8]] }] });
    expect((await exerciseOf(user)).counts_from).toBeNull();
    const from = '2026-12-22T08:40:00.000Z';
    const url = `/v1/exercises/${BENCH}/reference`;
    expect((await api.call(user, 'PUT', url, { counts_from: from })).statusCode).toBeLessThan(300);
    const exercise = await exerciseOf(user);
    expect(Date.parse(exercise.counts_from ?? '')).toBe(Date.parse(from));
  });

  it('rounds to what the gym has, in the unit of the lifter', async () => {
    const before = [
      {
        days: 3,
        sets: [
          [60, 8],
          [60, 7],
        ] as Before['sets'],
      },
    ];
    const plates = { bar: 20, plates: [20, 10, 5] };
    const gym = { equipment: ['barbell', 'bench'], weights: { plates } };
    const coarse = await exerciseOf(await training({ before, gym }));
    expect(coarse.lines[1]?.tip).toMatchObject({ reason: 'historyIncrease', weight: 70 });
    const settings = { weightUnit: 'lb', showPlatesCalculator: false };
    const pounds = await exerciseOf(await training({ before, settings }));
    const inPounds = (pounds.lines[1]?.tip?.weight ?? 0) * 2.20462;
    expect(inPounds).toBeCloseTo(135, 1);
  });

  it('follows the rule of the routine and says its next step', async () => {
    const exercise = await exerciseOf(
      await training({
        routine: { progression: 'linear', slots: [slot({ sets: [{ x: 2, reps: '5' }] })] },
        before: [
          {
            days: 3,
            sets: [
              [100, 5],
              [100, 5],
            ],
          },
        ],
      }),
    );
    expect(exercise.progression).toMatchObject({
      ...{ rule: 'linear', outcome: 'up', weight: 102.5, base_weight: 100, reached: 5 },
    });
    expect(exercise.lines[1]?.tip).toMatchObject({ reason: 'rule', trend: 'up', weight: 102.5 });
  });

  it('adds no weight after a break or when the workout is kept for Readiness', async () => {
    const sets: Before['sets'] = [
      [80, 8],
      [80, 8],
    ];
    const back = await exerciseOf(await training({ before: [{ days: 14, sets }] }));
    expect(back.break_days).toBe(14);
    expect(back.lines[1]?.tip).toMatchObject({ reason: 'afterBreak', weight: 80 });

    const workout = { readiness: { level: 'hold', score: 41 } };
    const held = await read(await training({ before: [{ days: 3, sets }], workout }));
    const eased = { level: 'hold', score: 41, cardio_only: false, cardio_change: null };
    expect(held.readiness).toEqual(eased);
    expect(held.exercises[0]?.lines[1]?.tip).toMatchObject({ reason: 'readinessHold', weight: 80 });
  });

  it('leaves out the effort of a workout that does not track it', async () => {
    const sets: Before['sets'] = [
      [80, 7],
      [80, 7],
    ];
    const before = [{ days: 3, sets }];
    const drop = slot({ extensions: [{ type: 'drop' }] });
    const tracked = await exerciseOf(await training({ before, routine: { slots: [drop] } }));
    expect(tracked.lines.at(-1)?.tip).toMatchObject({ reason: 'derived', factor: 0.75, rir: 0 });
    const hidden = { slots: [drop], effort: 'off' };
    const plain = await exerciseOf(await training({ before, routine: hidden }));
    expect(plain.lines.at(-1)?.tip).toMatchObject({ reason: 'derived', rir: null });
  });

  it('says nothing with the suggestions off and in a finished workout', async () => {
    const before = [{ days: 3, sets: [[80, 8]] as Before['sets'] }];
    const off = await exerciseOf(await training({ before, settings: { showProgressTips: false } }));
    expect(tipsOf(off)).toEqual([null, null, null]);
    expect(off.lines[1]?.suggested).toMatchObject({ weight: 80, reps: 8 });
    const workout = { completed_at: new Date(START + 60_000) };
    const done = await exerciseOf(await training({ before, workout }));
    expect(tipsOf(done)).toEqual([null, null, null]);
  });

  it('offers the next band once the top of the range was reached', async () => {
    const routine = {
      slots: [{ id: 's1', exercise: 'own.fly', sets: [{ x: 2, reps: '10-15' }] }],
    };
    const user = await api.newUser();
    const own = await api.call(user, 'POST', '/v1/exercises', {
      ...{ id: 'own.fly', name: 'Band Fly', equipment: ['band'], primary_muscles: ['chest'] },
    });
    expect(own.statusCode, own.body).toBe(201);
    const before = [
      {
        days: 3,
        sets: [
          [null, 15, 'Yellow'],
          [null, 12, 'Yellow'],
        ] as Before['sets'],
      },
    ];
    const exercise = await exerciseOf(await training({ routine, before }, user));
    expect(tipsOf(exercise)).toMatchObject([
      {
        ...{ reason: 'harderChoice', weight_text: 'Red', base_weight_text: 'Yellow' },
        values: { weight_text: 'Red', reps: 15 },
      },
      null,
    ]);
  });

  it('tells a coach nothing of the Readiness behind it', async () => {
    const { coach, client } = await linkedPair();
    const sets: Before['sets'] = [[80, 8]];
    const workout = { readiness: { level: 'hold', score: 41 } };
    await training({ before: [{ days: 3, sets }], workout }, client);
    const seen = await as(coach, 'GET', '/v1/workouts/w/sheet', undefined, client);
    expect(seen.statusCode, seen.body).toBe(200);
    expect(seen.json().readiness).toBeNull();
    expect(seen.body).not.toContain('readinessHold');
    // Nor can a coach take it back: that is the lifter's own.
    const undo = { changes: [{ kind: 'undo_readiness' }] };
    const refused = await as(coach, 'POST', '/v1/workouts/w/sheet/changes', undo, client);
    expect(refused.statusCode).toBe(403);
    expect(JSON.stringify(await read(client))).toContain('readinessHold');
  });
});

describe('the week of the program', () => {
  it('goes lighter in a deload week and says how hard it may be', async () => {
    const user = await api.newUser();
    const day = {
      id: 'd',
      name: 'Upper',
      slots: [slot({ sets: [{ x: 2, reps: '6-8', rir: 3 }] })],
    };
    const document = { id: 'p', name: 'P', days: [day], weeks: [{}, { kind: 'deload' }] };
    const post = (url: string, body: object) => api.call(user, 'POST', url, body);
    expect((await post('/v1/programs', { document })).statusCode).toBe(201);
    const run = { program_id: 'p', start_day: '2026-12-14' };
    expect((await post('/v1/program-runs', run)).statusCode).toBe(200);
    const position = { program_id: 'p', cycle: 1, day_id: 'd', plan: null };
    await training(
      {
        before: [{ days: 3, sets: [[100, 7]], data: { ...position, week_number: 1 } }],
        workout: { ...position, week_number: 2 },
      },
      user,
    );
    const exercise = await exerciseOf(user);
    expect(exercise).toMatchObject({ easy_week: 'deload', effort_limit: 3, break_days: null });
    const { tip } = exercise.lines[1]!;
    expect(tip).toMatchObject({ reason: 'deload', trend: 'down', base_weight: 100 });
    expect(tip?.weight).toBeLessThan(100);
  });
});
