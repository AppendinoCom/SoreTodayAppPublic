import { describe, expect, it } from 'vitest';
import { parseInstant, type Instant } from './instant.js';
import { planPush } from './merge.js';
import type { IncomingRow, RowData, StoredRow } from './rows.js';

const at = (minute: number): Instant =>
  parseInstant(`2026-12-05T10:${String(minute).padStart(2, '0')}:00Z`) as Instant;

const exercise = (exerciseId: string, slot: string | null = null): RowData => ({
  workout_id: 'w',
  position: 0,
  exercise_id: exerciseId,
  slot_id: slot,
});
const set = (exerciseRow: string, minute: number): RowData => ({
  workout_exercise_id: exerciseRow,
  type: 'working',
  set_index: minute,
  logged_at: at(minute),
});

const held = (
  collection: StoredRow['collection'],
  id: string,
  minute: number,
  data: RowData = {},
  deleted = false,
): StoredRow => ({ collection, id, updatedAt: at(minute), deleted, data });
const sent = (
  collection: StoredRow['collection'],
  id: string,
  data: RowData = {},
  minute = 30,
): IncomingRow => ({ collection, id, updatedAt: at(minute), deleted: false, data });

const push = (incoming: IncomingRow[], stored: StoredRow[]) =>
  planPush({ incoming, stored, newestLiveDescendant: new Map(), now: at(59) });
const gone = (plan: ReturnType<typeof push>) =>
  plan.writes.filter((row) => row.deleted).map((row) => row.id);

const whole = { ...sent('workouts', 'w'), whole: true } as IncomingRow;
/** Bench with two sets, as the server has it from the phone. */
const bench = [
  held('workout_exercises', 'old', 2, exercise('bench')),
  held('logged_sets', 'old-0', 3, set('old', 3)),
  held('logged_sets', 'old-1', 4, set('old', 4)),
];
/** The same out of a backup: ids of its own. */
const benchAgain = [
  sent('workout_exercises', 'new', exercise('bench')),
  sent('logged_sets', 'new-0', set('new', 3)),
  sent('logged_sets', 'new-1', set('new', 4)),
];
const live = held('workouts', 'w', 1);
const deleted = held('workouts', 'w', 10, {}, true);

describe('a workout sent whole', () => {
  it('takes the place of the copy the server holds', () => {
    const plan = push([whole, ...benchAgain], [live, ...bench]);
    expect(gone(plan)).toEqual(['old']);
    expect(plan.outcomes.every((outcome) => outcome.status === 'applied')).toBe(true);
  });

  it('leaves the copy written later, and says so', () => {
    const [row, ...sets] = bench;
    const changed = held('logged_sets', 'old-1', 40, set('old', 4));
    const plan = push([whole, ...benchAgain], [live, row!, sets[0]!, changed]);
    expect(gone(plan)).toEqual(['new']);
    expect(plan.outcomes[1]).toMatchObject({ reason: 'adjusted', current: { deleted: true } });
    expect(plan.resend).toEqual([{ collection: 'workouts', id: 'w' }]);
  });

  it('leaves what another device logged into it', () => {
    const other = [
      held('workout_exercises', 'dips', 5, exercise('dips')),
      held('logged_sets', 'dips-0', 6, set('dips', 6)),
      // The same exercise with a set the device does not have is no copy.
      held('workout_exercises', 'more', 5, exercise('bench')),
      held('logged_sets', 'more-0', 7, set('more', 7)),
      held('workout_exercises', 'slot', 5, exercise('bench', 'slot-2')),
    ];
    expect(gone(push([whole, ...benchAgain], [live, ...other]))).toEqual([]);
  });

  it('comes back from its deletion with what was sent alone', () => {
    const more = [
      held('workout_exercises', 'more', 5, exercise('bench')),
      held('logged_sets', 'more-0', 7, set('more', 7)),
    ];
    const plan = push([whole, ...benchAgain], [deleted, ...bench, ...more]);
    expect(gone(plan)).toEqual(['old', 'more']);
  });

  it('is settled apart from the others of the batch, and once when sent twice', () => {
    const second = { ...sent('workouts', 'v'), whole: true } as IncomingRow;
    const ofSecond = (data: RowData): RowData => ({ ...data, workout_id: 'v' });
    const others = [
      // Written later than what is sent, so here the sent one goes.
      held('workout_exercises', 'v-old', 40, ofSecond(exercise('bench'))),
      held('logged_sets', 'v-old-0', 40, set('v-old', 3)),
      // Of another exercise, so it stays.
      held('workout_exercises', 'v-dips', 5, ofSecond(exercise('dips'))),
    ];
    const plan = push(
      [
        ...[whole, second, whole, ...benchAgain],
        sent('workout_exercises', 'v-new', ofSecond(exercise('bench'))),
        sent('logged_sets', 'v-new-0', set('v-new', 3)),
      ],
      [live, held('workouts', 'v', 1), ...bench, ...others],
    );
    expect(gone(plan).sort()).toEqual(['old', 'v-new']);
    expect(plan.resend).toEqual([{ collection: 'workouts', id: 'v' }]);
  });

  it('keeps what it had when only a change of it is sent', () => {
    expect(gone(push([sent('workouts', 'w')], [deleted, ...bench]))).toEqual([]);
    expect(gone(push([sent('workouts', 'w'), ...benchAgain], [live, ...bench]))).toEqual([]);
  });
});
