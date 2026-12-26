import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import shared from '../../../../../fixtures/web-workouts.json' with { type: 'json' };
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import { device } from '../../../testing/sync-client.js';
import type { LiveWorkout } from './live.schemas.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-22T12:00:00Z') });
});
afterAll(() => api.close());

interface Row {
  id: string;
  deleted?: boolean;
  data: Record<string, unknown>;
}
type Rows = Record<'workouts' | 'workout_exercises' | 'logged_sets', Row[]>;

const post = async (user: string, url: string, body: unknown = {}) => {
  const response = await api.call(user, 'POST', url, body);
  expect(response.statusCode, `${url} ${response.body}`).toBeLessThan(300);
  return response.json();
};

/** The rows with ids that say what they are: `<slot>/<exercise>/<type><index>`. */
function named(rows: Partial<Rows>): Rows {
  const live = (some: Row[] | undefined) => (some ?? []).filter((row) => row.deleted !== true);
  const names = new Map<unknown, string>();
  const exercises = live(rows.workout_exercises).map(({ id, data }) => {
    const name = `${String(data['slot_id'] ?? '')}/${String(data['exercise_id'])}`;
    names.set(id, name);
    return { id: name, data };
  });
  const sets = live(rows.logged_sets).map(({ data }) => {
    const parent = names.get(data['workout_exercise_id']) ?? '?';
    return {
      id: `${parent}/${String(data['type'])}${String(data['set_index'])}`,
      data: { ...data, workout_exercise_id: parent },
    };
  });
  const byId = (a: Row, b: Row) => (a.id < b.id ? -1 : 1);
  return {
    workouts: live(rows.workouts).map(({ id, data }) => ({ id, data })),
    workout_exercises: exercises.sort(byId),
    logged_sets: sets.sort(byId),
  };
}

/** What the changes left in the lifter's plans: routines as they read now, changes of a program. */
function plansOf(rows: Record<string, Row[]>) {
  const { routines = [], slot_changes = [] } = rows;
  return {
    ...(routines.length > 0 && { routines: routines.map(({ data }) => data['document']) }),
    ...(slot_changes.length > 0 && { slot_changes: slot_changes.map(({ data }) => data) }),
  };
}

const sheetsOf = (workout: LiveWorkout) =>
  workout.exercises.map((exercise) => [
    exercise.key,
    exercise.lines
      .map(
        (line) =>
          `${line.extra ? '+' : ''}${line.type}${line.set_index}${line.logged === null ? '' : '*'}`,
      )
      .join(' '),
  ]);

/** What the web sends leaves the rows the app reads (`fixtures/web-workouts.json`). */
describe('a workout trained on the web', () => {
  for (const each of shared.cases) {
    it(each.name, async () => {
      const user = await api.newUser();
      await post(user, '/v1/routines', shared.routine);
      await post(user, '/v1/programs', { document: shared.program });
      await post(user, '/v1/program-runs', { program_id: 'p1', start_day: '2026-12-14' });
      const phone = device(api, user);
      await phone.pullAll();
      if (each.start !== undefined) await post(user, '/v1/workouts', each.start);
      const updated_at = '2026-12-22T09:07:00.000000Z';
      if (each.app !== undefined)
        await phone.push(
          Object.fromEntries(
            Object.entries(each.app).map(([collection, rows]) => [
              collection,
              rows.map((row) => ({ ...row, updated_at })),
            ]),
          ),
        );
      const [workout] = each.rows.workouts;
      const url = `/v1/workouts/${workout!.id}`;
      const sheet = await post(user, `${url}/sheet/changes`, { changes: each.changes });
      expect(sheetsOf(sheet)).toEqual(each.sheets);
      await post(user, `${url}/finish`, { completed_at: each.finish });
      const rows = await phone.pullAll();
      expect(named(rows as Partial<Rows>)).toEqual(each.rows);
      expect(plansOf(rows as Record<string, Row[]>)).toEqual(each.plans ?? {});
    });
  }
});
