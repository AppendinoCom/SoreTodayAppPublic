import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { formerExercisesOf } from '../../../engine/plan-update/former-exercises.js';
import type { JsonRecord } from '../../../engine/plan/program-day.js';
import { offerOfEntry, planCatalogOf } from '../../../library/plan-catalog.js';
import { coachingClient } from '../../../testing/coaching-client.js';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import { device, T } from '../../../testing/sync-client.js';

/** Version 1 of a program and what became of it in version 2: other effort, one hang for two. */
const slot = (id: string, exercise: string, sets: JsonRecord[], more: JsonRecord = {}) => ({
  ...{ id, exercise, sets },
  ...more,
});
const OLD = {
  ...{ schema: 3, id: 'wave', name: 'Wave', version: '2026-12-01' },
  days: [
    {
      ...{ id: 'd1', name: 'Pull' },
      slots: [
        slot('d1.row', 'row', [{ reps: '8-10', rir: 1 }]),
        slot('d1.hang-2', 'hang-2', [{ reps: '10', rir: 0 }]),
      ],
    },
  ],
  weeks: [{}, {}],
};
const NEW = {
  ...OLD,
  version: '2026-12-20',
  exercises: [
    { id: 'row', name: 'Cable Row', muscles: ['Lats'], video: 'https://example.test/new' },
    { id: 'hang', name: 'Dead Hang', muscles: ['Forearms'], note: 'Relax the shoulders.' },
    { id: 'curl', name: 'Curl', muscles: ['Biceps'] },
  ],
  days: [
    {
      ...{ id: 'd1', name: 'Pull' },
      slots: [
        slot('d1.row', 'row', [{ reps: '8-10', rir: 2 }]),
        slot('d1.hang', 'hang', [{ reps: '10', rir: 0 }]),
        slot('d1.curl', 'curl', [{ reps: '12', rir: 1 }]),
      ],
    },
  ],
};
const FORMER = formerExercisesOf([
  { row: { name: ['Row'], video: ['https://example.test/old'] }, hang: { ids: ['hang-2'] } },
]);
const catalog = planCatalogOf(
  [
    offerOfEntry(
      {
        ...{ id: 'wave', name: 'Wave', file: 'wave.json', summary: '', version: '2026-12-20' },
        ...{ daysPerWeek: 1, weeks: 2, cycleDays: null, formerIds: ['old-wave'], publicCopy: null },
        ...{ type: 'program', levels: [], audience: 'all', goals: [], split: [], equipment: [] },
        visibility: 'everyone',
      },
      NEW,
    ),
  ],
  { everyone: FORMER, owner: FORMER },
);

let api: TestApi;
const coaching = coachingClient(() => api);

beforeAll(async () => {
  api = await startTestApi({ now: tickingClock(), dependencies: { planCatalog: catalog } });
});
afterAll(() => api.close());

const get = async (user: string, url: string) => {
  const answer = await api.call(user, 'GET', url);
  expect(answer.statusCode, answer.body).toBe(200);
  return answer.json();
};
const updatesOf = async (user: string) => (await get(user, '/v1/catalog/updates')).updates;
const update = (user: string, body: unknown, id = 'wave') =>
  api.call(user, 'POST', `/v1/programs/${id}/update`, body);

const row = (id: string, data: unknown, minute = 0) => ({ id, updated_at: T(minute), data });
const exercise = (id: string, name: string, data: JsonRecord = {}) =>
  row(id, { name, primary_muscles: [], equipment: [], source: 'program', ...data });

/** A lifter with version 1, as their phone synced it, and what they did with it. */
async function lifter(document: JsonRecord = OLD, original: JsonRecord | null = OLD) {
  const user = await api.newUser();
  const phone = device(api, user);
  const id = String(document['id']);
  const pushed = await phone.push({
    exercises: [
      exercise('row', 'Row', { video_url: 'https://example.test/old' }),
      exercise('hang-2', 'Dead Hang (optional)', { note: 'Hang.' }),
      exercise('dip', 'Dip', { substitution_ids: ['hang-2'] }),
    ],
    programs: [row(id, { name: document['name'], document, original })],
    program_runs: [
      row(id, {
        ...{ cycle: 1, is_active: true, started_at: T(0) },
        ...{ next_week_number: 2, next_day_id: 'd1', next_set_at: T(1) },
      }),
    ],
  });
  expect(pushed.rejected).toEqual([]);
  return { user, phone };
}

describe('the newer version of a program', () => {
  it('is offered for an older copy, also one under a former id, until it is taken', async () => {
    const { user } = await lifter();
    expect(await updatesOf(user)).toEqual([
      { program_id: 'wave', plan_id: 'wave', version: '2026-12-20', is_kept: false },
    ]);
    const renamed = await lifter({ ...OLD, id: 'old-wave' }, { ...OLD, id: 'old-wave' });
    expect(await updatesOf(renamed.user)).toMatchObject([{ program_id: 'old-wave' }]);
    expect((await update(user, { agreed: 'plain' })).json()).toEqual({
      ...{ program_id: 'wave', name: 'Wave' },
    });
    expect(await updatesOf(user)).toEqual([]);
    expect((await update(user, { agreed: 'plain' })).statusCode).toBe(404);
    expect((await api.call(user, 'GET', '/v1/programs/wave/update')).statusCode).toBe(404);
  });

  it('is marked once the lifter keeps theirs, on the web or the phone', async () => {
    const { user } = await lifter();
    const kept = async (version: string) => {
      const changes = { 'programUpdates.kept': { wave: version } };
      await api.call(user, 'PATCH', '/v1/settings', { changes });
      return (await updatesOf(user))[0].is_kept as boolean;
    };
    expect(await kept('2026-12-20')).toBe(true);
    expect(await kept('2026-12-10')).toBe(false);
  });

  it('is told before anything is written', async () => {
    const { user } = await lifter();
    const told = await get(user, '/v1/programs/wave/update');
    expect(told).toMatchObject({
      ...{ name: 'Wave', from_version: '2026-12-01', version: '2026-12-20', kind: 'plain' },
      ...{ can_choose: true, weeks: { from: 2, to: 2 }, own: [], new_videos: 1 },
      renames: [
        { from: 'Row', to: 'Cable Row' },
        { from: 'Dead Hang (optional)', to: 'Dead Hang' },
      ],
    });
    expect(told.changes).toEqual([
      {
        ...{ field: 'effort', slot_id: 'd1.row', day_name: 'Pull', exercise: 'Cable Row' },
        ...{ weeks: [1, 2], from: [1], to: [2] },
      },
      {
        ...{ field: 'note', slot_id: 'd1.hang', day_name: 'Pull', exercise: 'Dead Hang' },
        ...{ weeks: [1, 2], from: ['Hang.'], to: ['Relax the shoulders.'] },
      },
      {
        ...{ field: 'added', slot_id: 'd1.curl', day_name: 'Pull', exercise: 'Curl' },
        ...{ weeks: [1, 2], from: [], to: [] },
      },
    ]);
    expect((await get(user, '/v1/programs/wave')).document.version).toBe('2026-12-01');
  });

  it('comes with what is taken of it; the run and the version to go back to follow', async () => {
    const { user } = await lifter();
    await update(user, { agreed: 'plain', left: ['d1.curl'] });
    const program = await get(user, '/v1/programs/wave');
    const slots = (document: typeof NEW) => document.days[0]!.slots.map(({ id }) => id);
    expect(slots(program.document)).toEqual(['d1.row', 'd1.hang']);
    expect(slots(program.original)).toEqual(['d1.row', 'd1.hang', 'd1.curl']);
    expect(program.document).not.toHaveProperty('exercises');
    expect(program.run).toMatchObject({ next_week_number: 2, next_day_id: 'd1' });
    expect(await get(user, '/v1/exercises/row')).toMatchObject({
      ...{ name: 'Cable Row', video_url: 'https://example.test/new' },
    });
  });

  it('does not take edits the lifter was not told about', async () => {
    const longer = { ...OLD, weeks: [{}, {}, {}] };
    const { user } = await lifter(longer);
    expect((await get(user, '/v1/programs/wave/update')).kind).toBe('losesEdits');
    const refused = await update(user, { agreed: 'plain' });
    expect([refused.statusCode, refused.json().code]).toEqual([409, 'loses_edits']);
    expect((await get(user, '/v1/programs/wave')).document.weeks).toHaveLength(3);
    expect((await update(user, { agreed: 'losesEdits' })).statusCode).toBe(200);
    expect((await get(user, '/v1/programs/wave')).document.weeks).toHaveLength(2);
  });

  it('comes from the coach while a coach manages the plan', async () => {
    const { coach, client } = await coaching.linkedPair();
    await coaching.as(coach, 'POST', '/v1/programs', { document: OLD }, client);
    const own = await update(client, { agreed: 'losesEdits' });
    expect([own.statusCode, own.json().code]).toEqual([403, 'managed_by_coach']);
    const path = '/v1/programs/wave/update';
    const byCoach = await coaching.as(coach, 'POST', path, { agreed: 'losesEdits' }, client);
    expect(byCoach.statusCode, byCoach.body).toBe(200);
  });
});

describe('an exercise that had another id', () => {
  /** The rows by collection and id as another device has them after the update. */
  async function joined() {
    const { user, phone } = await lifter();
    const place = { program_id: 'wave', cycle: 1, week_number: 1, day_id: 'd1' };
    const pushed = await phone.push({
      slot_changes: [
        row('s1', { ...place, slot_id: 'd1.row', patch: { exercise: 'hang-2' } }),
        row('s2', { ...place, slot_id: 'd1.hang-2', patch: { exercise: 'dip' } }),
      ],
      workouts: [
        row('w1', {
          ...{ started_at: T(1), completed_at: T(30), ...place },
          plan: OLD.days[0],
          exercise_order: ['d1.hang-2', 'd1.row'],
        }),
        row('w2', { started_at: T(40), completed_at: T(50) }),
      ],
      workout_exercises: [
        row('e1', { workout_id: 'w1', position: 0, exercise_id: 'hang-2', slot_id: 'd1.hang-2' }),
        row('e2', { workout_id: 'w2', position: 0, exercise_id: 'row' }),
      ],
      exercise_notes: [
        row('hang-2@2026-12-05T10:05:00.000Z', {
          ...{ exercise_id: 'hang-2', body: 'Straps on.', created_at: T(5) },
        }),
      ],
      progress_resets: [row('hang-2', { reset_at: T(6) })],
      routines: [
        row('r1', {
          ...{ name: 'Grip', created_at: T(0), edited_at: T(0) },
          document: { id: 'r1', name: 'Grip', slots: [slot('g', 'hang-2', [{ reps: '5' }])] },
        }),
      ],
    });
    expect(pushed.rejected).toEqual([]);
    await phone.pullAll();
    expect((await update(user, { agreed: 'plain' })).statusCode).toBe(200);
    const rows = await phone.pullAll();
    return { user, rows };
  }

  it('is one from now on, wherever it was logged, planned or written about', async () => {
    const { user, rows } = await joined();
    const dataOf = (collection: keyof typeof rows, id: string) =>
      rows[collection]?.find((each) => each.id === id)?.data as JsonRecord;
    expect(dataOf('workout_exercises', 'e1')).toMatchObject({
      ...{ exercise_id: 'hang', slot_id: 'd1.hang' },
    });
    expect(dataOf('workouts', 'w1')).toMatchObject({ exercise_order: ['d1.hang', 'd1.row'] });
    expect(dataOf('slot_changes', 's1')).toMatchObject({ patch: { exercise: 'hang' } });
    expect(dataOf('slot_changes', 's2')).toMatchObject({ slot_id: 'd1.hang' });
    expect(dataOf('progress_resets', 'hang')).toEqual({ reset_at: T(6) });
    expect(dataOf('exercises', 'hang-2')).toMatchObject({ is_archived: true });
    expect(dataOf('exercises', 'dip')).toMatchObject({ substitution_ids: ['hang'] });
    // The routine is no part of the update: it says what the former exercise said.
    expect(dataOf('routines', 'r1')).toMatchObject({
      document: { slots: [{ exercise: 'hang', note: 'Hang.' }] },
    });
    const { notes } = await get(user, '/v1/exercises/hang/notes');
    expect(notes).toMatchObject([{ text: 'Straps on.', created_at: T(5) }]);
    // What does not name it is not written again.
    expect(rows.workouts?.map(({ id }) => id)).toEqual(['w1']);
    expect(rows.workout_exercises?.map(({ id }) => id)).toEqual(['e1']);
  });

  it('is one, too, when the program is only added now', async () => {
    const user = await api.newUser();
    const phone = device(api, user);
    await phone.push({
      exercises: [exercise('hang-2', 'Dead Hang (optional)')],
      workouts: [row('w1', { started_at: T(1), completed_at: T(30) })],
      workout_exercises: [row('e1', { workout_id: 'w1', position: 0, exercise_id: 'hang-2' })],
    });
    expect((await api.call(user, 'POST', '/v1/catalog/plans/wave/add')).statusCode).toBe(201);
    const { workout_exercises: logged } = await phone.pullAll();
    expect(logged?.at(-1)?.data).toMatchObject({ exercise_id: 'hang' });
  });

  it("stays when it is the lifter's own under that id", async () => {
    const { user, phone } = await lifter();
    await phone.push({
      exercises: [{ ...exercise('hang-2', 'My hang', { source: 'own' }), updated_at: T(9) }],
    });
    await update(user, { agreed: 'plain' });
    expect(await get(user, '/v1/exercises/hang-2')).toMatchObject({
      ...{ name: 'My hang', is_archived: false },
    });
  });
});
