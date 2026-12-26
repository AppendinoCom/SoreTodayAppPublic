import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../../testing/http-harness.js';
import { device } from '../../../testing/sync-client.js';
import type { WorkoutSummary } from '../summary/summary.schemas.js';
import type { LiveWorkout } from './live.schemas.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-22T09:00:00Z') });
});
afterAll(() => api.close());

const BENCH = 'lib.0025';
type Notes = { notes: { id: string; text: string; edited_at: string | null }[] };

const post = async (user: string, url: string, body: unknown = {}) => {
  const response = await api.call(user, 'POST', url, body);
  expect(response.statusCode, `${url} ${response.body}`).toBeLessThan(300);
  return response.json();
};
const change = (user: string, id: string, ...changes: object[]): Promise<LiveWorkout> =>
  post(user, `/v1/workouts/${id}/sheet/changes`, { changes });
const texts = ({ notes }: Notes) => notes.map(({ text }) => text);

async function training() {
  const user = await api.newUser();
  await post(user, '/v1/routines', {
    ...{ id: 'r', name: 'Push', slots: [{ id: 'a', exercise: BENCH, sets: [{ x: 1 }] }] },
  });
  const { id } = await post(user, '/v1/workouts', { routine_id: 'r' });
  return { user, id: id as string };
}

describe('notes written while training', () => {
  it('go first, are rewritten, put in order and deleted', async () => {
    const { user, id } = await training();
    const note = (text: string, more: object = {}) => ({
      ...{ kind: 'save_note', exercise_id: BENCH, text },
      ...more,
    });
    const at = '2026-12-22T09:00:30.250Z';
    const first = await change(user, id, note(' Seat 4 ', { at }));
    // Named as the app names it, so the phone and the web write one row.
    expect(first.exercises[0]!.notes).toMatchObject([{ id: `${BENCH}@${at}`, text: 'Seat 4' }]);
    const again = await change(user, id, note('Seat 4', { at }), note('Slow'));
    expect(texts(again.exercises[0]!)).toEqual(['Slow', 'Seat 4']);

    const [slow, seat] = again.exercises[0]!.notes.map((each) => each.id);
    const moved = await change(
      user,
      id,
      { kind: 'order_notes', exercise_id: BENCH, note_ids: [seat] },
      note('Seat 5', { note_id: seat }),
    );
    expect(texts(moved.exercises[0]!)).toEqual(['Seat 5', 'Slow']);
    expect(moved.exercises[0]!.notes[0]!.edited_at).not.toBeNull();

    const less = await change(user, id, {
      ...{ kind: 'delete_note', exercise_id: BENCH, note_id: slow },
    });
    expect(texts(less.exercises[0]!)).toEqual(['Seat 5']);
    const phone = JSON.stringify(await device(api, user).pull());
    expect(phone).toContain('Seat 5');
  });

  it('stand on the workout itself, and with it once it is done', async () => {
    const { user, id } = await training();
    await change(user, id, { kind: 'save_note', exercise_id: BENCH, text: 'Grip wider' });
    const noted = await change(user, id, { kind: 'note_workout', text: ' Tired ' });
    expect(noted.note).toBe('Tired');
    await change(user, id, {
      ...{ kind: 'log_set', exercise_id: BENCH, slot_id: 'a', set_index: 0 },
      values: { weight: 60, reps: 5 },
    });
    const url = `/v1/workouts/${id}/summary`;
    const summary = (await api.call(user, 'GET', url)).json() as WorkoutSummary;
    expect(summary.notes).toMatchObject([{ exercise_id: BENCH, note: { text: 'Grip wider' } }]);
    expect((await change(user, id, { kind: 'note_workout', text: ' ' })).note).toBeNull();
  });

  it('name one that is there', async () => {
    const { user, id } = await training();
    const changes = [{ kind: 'save_note', exercise_id: BENCH, note_id: 'gone', text: 'A' }];
    const response = await api.call(user, 'POST', `/v1/workouts/${id}/sheet/changes`, { changes });
    expect(response.statusCode).toBe(404);
  });
});

describe('notes of an exercise', () => {
  const url = `/v1/exercises/${BENCH}/notes`;

  it('are the same outside a workout', async () => {
    const { user, id } = await training();
    await post(user, url, { text: 'One' });
    const both = (await post(user, url, { text: 'Two' })) as Notes;
    expect(texts(both)).toEqual(['Two', 'One']);
    const [two, one] = both.notes.map((note) => encodeURIComponent(note.id));
    const put = await api.call(user, 'PUT', `${url}/order`, { ids: [both.notes[1]!.id] });
    expect(texts(put.json())).toEqual(['One', 'Two']);
    const patched = await api.call(user, 'PATCH', `${url}/${one}`, { text: 'First' });
    expect(texts(patched.json())).toEqual(['First', 'Two']);
    expect(texts((await api.call(user, 'DELETE', `${url}/${two}`)).json())).toEqual(['First']);
    expect((await api.call(user, 'DELETE', `${url}/${two}`)).statusCode).toBe(404);
    const sheet = (await api.call(user, 'GET', `/v1/workouts/${id}/sheet`)).json() as LiveWorkout;
    expect(texts(sheet.exercises[0]!)).toEqual(['First']);
  });

  it('are nobody else’s', async () => {
    const { user } = await training();
    await post(user, url, { text: 'Mine' });
    expect(texts((await api.call(await api.newUser(), 'GET', url)).json())).toEqual([]);
  });
});
