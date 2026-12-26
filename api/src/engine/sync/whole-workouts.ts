import type { Ledger } from './ledger.js';
import { keyOf, type IncomingRow, type RowKey, type RowRef, type StoredRow } from './rows.js';

/** A workout sent with everything the device has under it. */
interface WholeWorkout {
  id: string;
  /** It was deleted on the server, and this write brings it back. */
  cameBack: boolean;
}

const wholeWorkoutsOf = (incoming: readonly IncomingRow[], stored: readonly StoredRow[]) => {
  const deleted = new Set(stored.filter((row) => row.deleted).map(keyOf));
  return incoming.flatMap((row): WholeWorkout[] =>
    row.collection === 'workouts' && !row.deleted && row.whole
      ? [{ id: row.id, cameBack: deleted.has(keyOf(row)) }]
      : [],
  );
};

/** The live rows of a collection under the row they name, in the order of the ledger. */
type Under = (parentId: string) => StoredRow[];

/**
 * Sorts the rows by their parent once, for all the workouts of the batch: a restored backup sends
 * thousands. Only the places are remembered; each row is read from the ledger when it is asked for,
 * so one deleted meanwhile is no longer there. Nothing here moves a row under another parent.
 */
function rowsUnder(ledger: Ledger, collection: StoredRow['collection'], ref: string): Under {
  const places = new Map<unknown, RowRef[]>();
  for (const row of ledger.all()) {
    if (row.collection !== collection) continue;
    const siblings = places.get(row.data[ref]);
    if (siblings) siblings.push(row);
    else places.set(row.data[ref], [row]);
  }
  return (parentId) =>
    (places.get(parentId) ?? []).flatMap((place) => {
      const row = ledger.get(place);
      return row === undefined || row.deleted ? [] : [row];
    });
}

/** An exercise of a workout with the sets logged in it. */
interface Logged {
  row: StoredRow;
  sets: StoredRow[];
}

/** What stands in a workout. */
function loggedRows(ledger: Ledger): (workoutId: string) => Logged[] {
  const exercises = rowsUnder(ledger, 'workout_exercises', 'workout_id');
  const sets = rowsUnder(ledger, 'logged_sets', 'workout_exercise_id');
  return (workoutId) => exercises(workoutId).map((row) => ({ row, sets: sets(row.id) }));
}

const momentOf = (set: StoredRow) => JSON.stringify([set.data['type'], set.data['logged_at']]);

/** Whether `copy` is the exercise `other` logged once: the same place, and every set of it. */
function holds(copy: Logged, other: Logged): boolean {
  const moments = new Set(copy.sets.map(momentOf));
  return (
    copy.row.data['exercise_id'] === other.row.data['exercise_id'] &&
    (copy.row.data['slot_id'] ?? null) === (other.row.data['slot_id'] ?? null) &&
    other.sets.every((set) => moments.has(momentOf(set)))
  );
}

const lastWrite = ({ row, sets }: Logged) =>
  [row, ...sets].map((each) => each.updatedAt).reduce((a, b) => (a > b ? a : b));

/**
 * A backup does not carry the ids of the exercises and sets in a workout, so one taken back in
 * brings them under new ids. A workout sent whole therefore takes the place of what the server
 * holds under it: of an exercise and its copy the one written later stays. When the workout had been
 * deleted, only what was sent now comes back with it.
 */
export function settleWholeWorkouts(
  ledger: Ledger,
  incoming: readonly IncomingRow[],
  stored: readonly StoredRow[],
): void {
  const workouts = wholeWorkoutsOf(incoming, stored);
  if (workouts.length === 0) return;
  const sent = new Set<RowKey>(incoming.filter((row) => !row.deleted).map(keyOf));
  const loggedIn = loggedRows(ledger);
  for (const { id, cameBack } of workouts) {
    const workout = ledger.get({ collection: 'workouts', id });
    if (workout === undefined || workout.deleted) continue;
    const logged = loggedIn(id);
    const own = logged.filter(({ row }) => sent.has(keyOf(row)));
    for (const other of logged.filter(({ row }) => !sent.has(keyOf(row)))) {
      const copy = own.find((each) => !isGone(ledger, each) && holds(each, other));
      if (copy === undefined && !cameBack) continue;
      const kept = copy === undefined ? workout.updatedAt : lastWrite(copy);
      if (cameBack || lastWrite(other) <= kept) {
        drop(ledger, other, kept);
      } else if (copy) {
        drop(ledger, copy, lastWrite(other));
        // The device may have dropped the one that stays; it needs it back.
        ledger.resend(workout);
      }
    }
  }
}

const isGone = (ledger: Ledger, { row }: Logged) => ledger.get(row)?.deleted === true;

function drop(ledger: Ledger, { row }: Logged, at: StoredRow['updatedAt']): void {
  ledger.put({ ...row, deleted: true, updatedAt: at > row.updatedAt ? at : row.updatedAt });
}
