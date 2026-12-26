import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import type { LiveWorkout } from './live.schemas.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-22T09:00:00Z') });
});
afterAll(() => api.close());

const ROWING = 'lib.cardio-rowing';
const place = { exercise_id: ROWING, slot_id: 's1' };
const work = { kind: 'work', effort: 8, block: 1 };
const rest = { kind: 'recovery', effort: 2, block: 1 };
const routine = {
  id: 'r',
  name: 'Row',
  slots: [
    {
      id: 's1',
      exercise: ROWING,
      input: 'distance',
      warmups: [{ seconds: 300, cardio: { kind: 'warmup', effort: 3 } }],
      sets: [
        { seconds: 60, cardio: work },
        { seconds: 60, cardio: rest },
        { seconds: 60, cardio: work },
      ],
    },
    { id: 's2', exercise: 'lib.0025', sets: [{ x: 2, reps: '8' }] },
  ],
};

const log = (type: string, set_index: number, values: object) => ({
  ...{ kind: 'log_set', type, set_index, values },
  ...place,
});

async function started(): Promise<{ user: string; sheet: LiveWorkout }> {
  const user = await api.newUser();
  await api.call(user, 'POST', '/v1/routines', routine);
  await api.call(user, 'POST', '/v1/workouts', { id: 'w', routine_id: 'r' });
  return { user, sheet: (await api.call(user, 'GET', '/v1/workouts/w/sheet')).json() };
}

const change = async (user: string, ...changes: object[]): Promise<LiveWorkout> => {
  const response = await api.call(user, 'POST', '/v1/workouts/w/sheet/changes', { changes });
  expect(response.statusCode, response.body).toBe(200);
  return response.json();
};

describe('cardio in a workout in progress', () => {
  it('says how a session is led, and nothing of the kind for lifting', async () => {
    const { sheet } = await started();
    const [row, bench] = sheet.exercises;
    expect(bench?.guide).toBeNull();
    expect(row?.guide).toMatchObject({ run_walk: false, goal: null });
    expect(row?.guide?.parts).toHaveLength(row?.lines.length ?? 0);
    expect(row?.guide?.parts[1]).toMatchObject({
      ...{ kind: 'work', seconds: 60, zone_from: 4, zone_to: 4 },
      round: { at: 1, of: 2 },
    });
  });

  it('logs a part with its heart rate and keeps what is not said again', async () => {
    const { user } = await started();
    const first = await change(user, log('working', 0, { seconds: 60, cardio: { hr: 151 } }));
    const logged = (sheet: LiveWorkout) => sheet.exercises[0]?.lines[1]?.logged;
    expect(logged(first)).toMatchObject({ seconds: 60, meters: null, cardio: { hr: 151 } });
    // Without a word on the details they stay; the same again changes nothing.
    const longer = await change(user, log('working', 0, { seconds: 60, meters: 250 }));
    expect(logged(longer)).toMatchObject({ meters: 250, cardio: { hr: 151 } });
    const again = await change(
      user,
      log('working', 0, { seconds: 60, meters: 250, cardio: { hr: 151 } }),
    );
    expect(logged(again)).toEqual(logged(longer));
    const bare = await change(
      user,
      log('working', 0, { seconds: 60, meters: 250, cardio: { hr: null } }),
    );
    expect(logged(bare)?.cardio).toBeNull();
  });
});
