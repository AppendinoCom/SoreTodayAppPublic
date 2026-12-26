import { describe, expect, it } from 'vitest';
import { parseInstant, type Instant } from './instant.js';
import { planPush, type PushInput } from './merge.js';
import { keyOf, type IncomingRow, type RowData, type StoredRow } from './rows.js';
import type { Collection } from './collections.js';

const at = (minute: number): Instant =>
  parseInstant(`2026-12-05T10:${String(minute).padStart(2, '0')}:00Z`) as Instant;
const NOW = at(59);

const stored = (
  collection: Collection,
  id: string,
  minute: number,
  data: RowData = {},
  deleted = false,
): StoredRow => ({ collection, id, updatedAt: at(minute), deleted, data });

const put = (
  collection: Collection,
  id: string,
  minute: number,
  data: RowData = {},
): IncomingRow => ({
  collection,
  id,
  updatedAt: at(minute),
  deleted: false,
  data,
});

const del = (collection: Collection, id: string, minute: number): IncomingRow => ({
  collection,
  id,
  updatedAt: at(minute),
  deleted: true,
});

const push = (input: Partial<PushInput> & Pick<PushInput, 'incoming'>) =>
  planPush({ stored: [], newestLiveDescendant: new Map(), now: NOW, ...input });

const workout = stored('workouts', 'w1', 1, { started_at: at(1) });
const exercise = stored('workout_exercises', 'we1', 2, { workout_id: 'w1', position: 0 });
const setData = (index: number, minute: number): RowData => ({
  workout_exercise_id: 'we1',
  type: 'working',
  set_index: index,
  logged_at: at(minute),
});

describe('planPush: last write wins per row', () => {
  it('takes a new row', () => {
    const plan = push({ incoming: [put('gyms', 'g1', 5, { name: 'Home' })] });
    expect(plan.outcomes).toEqual([{ status: 'applied' }]);
    expect(plan.writes).toEqual([stored('gyms', 'g1', 5, { name: 'Home' })]);
  });

  it('takes a row written later than the server copy', () => {
    const plan = push({
      incoming: [put('gyms', 'g1', 6, { name: 'New' })],
      stored: [stored('gyms', 'g1', 5, { name: 'Old' })],
    });
    expect(plan.outcomes[0]?.status).toBe('applied');
    expect(plan.writes[0]?.data).toEqual({ name: 'New' });
  });

  it('refuses a stale row from an old client and hands back the server copy', () => {
    const current = stored('gyms', 'g1', 6, { name: 'Newer' });
    const plan = push({ incoming: [put('gyms', 'g1', 5, { name: 'Older' })], stored: [current] });
    expect(plan.outcomes).toEqual([{ status: 'rejected', reason: 'stale', current }]);
    expect(plan.writes).toEqual([]);
  });

  it('changes nothing when the same batch comes twice', () => {
    const row = put('gyms', 'g1', 5, { name: 'Home', equipment: ['barbell'] });
    const first = push({ incoming: [row] });
    const second = push({ incoming: [row], stored: first.writes });
    expect(second.outcomes).toEqual([{ status: 'unchanged' }]);
    expect(second.writes).toEqual([]);
  });

  it('keeps the server copy when two writes have the same moment but differ', () => {
    const current = stored('gyms', 'g1', 5, { name: 'A' });
    const plan = push({ incoming: [put('gyms', 'g1', 5, { name: 'B' })], stored: [current] });
    expect(plan.outcomes[0]).toEqual({ status: 'rejected', reason: 'stale', current });
  });

  it('never stores a moment later than the server clock', () => {
    const plan = push({ incoming: [put('gyms', 'g1', 59, { name: 'x' })], now: at(30) });
    expect(plan.writes[0]?.updatedAt).toBe(at(30));
  });

  it('applies parents before children whatever order the batch has', () => {
    const plan = push({
      incoming: [
        put('logged_sets', 's1', 3, setData(0, 3)),
        put('workout_exercises', 'we1', 2, { workout_id: 'w1', position: 0 }),
        put('workouts', 'w1', 1, { started_at: at(1) }),
      ],
    });
    expect(plan.outcomes.map((o) => o.status)).toEqual(['applied', 'applied', 'applied']);
    expect(plan.writes.map((row) => row.collection)).toEqual([
      'workouts',
      'workout_exercises',
      'logged_sets',
    ]);
  });

  it('refuses a row whose parent the server does not have', () => {
    const plan = push({ incoming: [put('logged_sets', 's1', 3, setData(0, 3))] });
    expect(plan.outcomes).toEqual([
      { status: 'rejected', reason: 'missing_parent', current: null },
    ]);
  });
});

describe('planPush: deletions', () => {
  it('keeps a deleted row as a marker with its data', () => {
    const plan = push({
      incoming: [del('gyms', 'g1', 7)],
      stored: [stored('gyms', 'g1', 5, { name: 'x' })],
    });
    expect(plan.writes).toEqual([stored('gyms', 'g1', 7, { name: 'x' }, true)]);
  });

  it('ignores the deletion of a row the server never had', () => {
    const plan = push({ incoming: [del('gyms', 'g1', 7)] });
    expect(plan.outcomes).toEqual([{ status: 'unchanged' }]);
    expect(plan.writes).toEqual([]);
  });

  it('refuses a deletion older than the last edit', () => {
    const current = stored('gyms', 'g1', 8, { name: 'edited' });
    const plan = push({ incoming: [del('gyms', 'g1', 7)], stored: [current] });
    expect(plan.outcomes).toEqual([{ status: 'rejected', reason: 'stale', current }]);
  });

  it('brings a row back when it is written after its deletion', () => {
    const plan = push({
      incoming: [put('gyms', 'g1', 9, { name: 'back' })],
      stored: [stored('gyms', 'g1', 7, { name: 'x' }, true)],
    });
    expect(plan.writes).toEqual([stored('gyms', 'g1', 9, { name: 'back' })]);
  });

  it('refuses to delete a workout that has sets logged after the deletion', () => {
    const plan = push({
      incoming: [del('workouts', 'w1', 5)],
      stored: [workout],
      newestLiveDescendant: new Map([[keyOf(workout), at(6)]]),
    });
    expect(plan.outcomes).toEqual([
      { status: 'rejected', reason: 'has_newer_child', current: workout },
    ]);
    expect(plan.resend).toEqual([{ collection: 'workouts', id: 'w1' }]);
    expect(plan.writes).toEqual([]);
  });

  it('deletes a workout whose sets were all logged before the deletion', () => {
    const plan = push({
      incoming: [del('workouts', 'w1', 7)],
      stored: [workout],
      newestLiveDescendant: new Map([[keyOf(workout), at(6)]]),
    });
    expect(plan.outcomes).toEqual([{ status: 'applied' }]);
    expect(plan.writes).toEqual([{ ...workout, deleted: true, updatedAt: at(7) }]);
  });

  it('brings a deleted workout back when a set is logged into it later', () => {
    const deletedWorkout = { ...workout, deleted: true, updatedAt: at(5) };
    const plan = push({
      incoming: [put('logged_sets', 's1', 6, setData(0, 6))],
      stored: [deletedWorkout, exercise],
    });
    expect(plan.outcomes).toEqual([{ status: 'applied' }]);
    expect(plan.writes).toContainEqual({ ...workout, updatedAt: at(6) });
    expect(plan.resend).toEqual([{ collection: 'workouts', id: 'w1' }]);
  });

  it('leaves a workout deleted after the set was logged deleted', () => {
    const deletedWorkout = { ...workout, deleted: true, updatedAt: at(7) };
    const plan = push({
      incoming: [put('logged_sets', 's1', 6, setData(0, 6))],
      stored: [deletedWorkout, exercise],
    });
    expect(plan.writes.map((row) => row.collection)).toEqual(['logged_sets']);
    expect(plan.resend).toEqual([]);
  });
});

describe('planPush: two devices', () => {
  it('keeps both sets when two devices log the same place', () => {
    const phone = stored('logged_sets', 's-phone', 4, setData(0, 4));
    const plan = push({
      incoming: [put('logged_sets', 's-watch', 5, setData(0, 5))],
      stored: [workout, exercise, phone],
    });
    expect(plan.outcomes[0]).toEqual({
      status: 'rejected',
      reason: 'adjusted',
      current: stored('logged_sets', 's-watch', 5, setData(1, 5)),
    });
    expect(plan.writes).toEqual([stored('logged_sets', 's-watch', 5, setData(1, 5))]);
  });

  it('moves the stored set when the incoming one was logged first', () => {
    const late = stored('logged_sets', 's-late', 6, setData(0, 6));
    const plan = push({
      incoming: [put('logged_sets', 's-early', 5, setData(0, 4))],
      stored: [workout, exercise, late, stored('logged_sets', 's-other', 3, setData(1, 3))],
    });
    expect(plan.outcomes).toEqual([{ status: 'applied' }]);
    expect(plan.writes).toContainEqual(stored('logged_sets', 's-late', 6, setData(2, 6)));
  });

  it('keeps one active program run, the later one', () => {
    const programs = [stored('programs', 'p1', 1), stored('programs', 'p2', 1)];
    const run1 = stored('program_runs', 'p1', 2, { is_active: true, cycle: 1 });
    const plan = push({
      incoming: [put('program_runs', 'p2', 3, { is_active: true, cycle: 1 })],
      stored: [...programs, run1],
    });
    expect(plan.outcomes).toEqual([{ status: 'applied' }]);
    expect(plan.writes).toContainEqual(
      stored('program_runs', 'p1', 3, { is_active: false, cycle: 1 }),
    );
  });

  it('puts the incoming run aside when the server has a later active one', () => {
    const programs = [stored('programs', 'p1', 1), stored('programs', 'p2', 1)];
    const run2 = stored('program_runs', 'p2', 5, { is_active: true, cycle: 1 });
    const plan = push({
      incoming: [put('program_runs', 'p1', 4, { is_active: true, cycle: 2 })],
      stored: [...programs, run2],
    });
    expect(plan.outcomes[0]).toEqual({
      status: 'rejected',
      reason: 'adjusted',
      current: stored('program_runs', 'p1', 5, { is_active: false, cycle: 2 }),
    });
  });

  it('keeps one exercise in a slot of an imported workout, the later one', () => {
    const imported = stored('workouts', 'import.1', 1, { started_at: at(1) });
    const inSlot = (slot: string) => ({ workout_id: 'import.1', position: 0, slot_id: slot });
    const plan = push({
      incoming: [
        put('workout_exercises', 'phone', 5, inSlot('import.1.0')),
        put('workout_exercises', 'phone-2', 5, inSlot('import.1.1')),
      ],
      stored: [imported, stored('workout_exercises', 'web', 9, inSlot('import.1.0'))],
    });
    const gone = stored('workout_exercises', 'phone', 9, inSlot('import.1.0'), true);
    expect(plan.outcomes).toEqual([
      { status: 'rejected', reason: 'adjusted', current: gone },
      { status: 'applied' },
    ]);
    expect(plan.writes.map(({ id, deleted }) => [id, deleted])).toEqual([
      ['phone', true],
      ['phone-2', false],
    ]);
  });

  it('leaves two exercises in one slot of any other workout alone', () => {
    const data = { workout_id: 'w1', position: 0, slot_id: 'd1.bench' };
    const plan = push({
      incoming: [put('workout_exercises', 'b', 5, data)],
      stored: [workout, stored('workout_exercises', 'a', 4, data)],
    });
    expect(plan.outcomes).toEqual([{ status: 'applied' }]);
    expect(plan.writes.map(({ id }) => id)).toEqual(['b']);
  });

  it('ends with the same rows whichever device pushes first', () => {
    const a = put('gyms', 'g1', 5, { name: 'from A' });
    const b = put('gyms', 'g1', 6, { name: 'from B' });
    const aFirst = push({ incoming: [b], stored: push({ incoming: [a] }).writes });
    const bFirst = push({ incoming: [a], stored: push({ incoming: [b] }).writes });
    expect(aFirst.writes).toEqual([stored('gyms', 'g1', 6, { name: 'from B' })]);
    expect(bFirst.writes).toEqual([]);
    expect(bFirst.outcomes[0]?.status).toBe('rejected');
  });
});
