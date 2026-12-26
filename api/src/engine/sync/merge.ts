import { earlier, type Instant } from './instant.js';
import { settleActiveRuns, settleImportedExercises, settleSetPlaces } from './invariants.js';
import { jsonEqual } from './json-equal.js';
import { Ledger } from './ledger.js';
import { orderOf } from './collections.js';
import {
  keyOf,
  type IncomingRow,
  type Outcome,
  type RowKey,
  type RowRef,
  type StoredRow,
} from './rows.js';
import { settleWholeWorkouts } from './whole-workouts.js';

export interface PushInput {
  /** The batch, in the order the device sent it. */
  incoming: readonly IncomingRow[];
  /**
   * What the server holds of: the rows of the batch, every row above them, the live sets of the
   * exercises the batch logs sets for, the active program runs, the other exercises of the
   * imported workouts it touches and those of the workouts it sends whole, with their sets.
   */
  stored: readonly StoredRow[];
  /** For rows the batch deletes: the latest moment something live under them was written. */
  newestLiveDescendant: ReadonlyMap<RowKey, Instant>;
  /** The server's clock; no row is written later than this. */
  now: Instant;
}

export interface PushPlan {
  /** One per incoming row, in the same order. */
  outcomes: Outcome[];
  /** Every row that changes, as it is to be stored, parents first. */
  writes: StoredRow[];
  /** Rows whose descendants every device has to get again (a deleted row that came back). */
  resend: RowRef[];
}

/**
 * Decides what a batch from a device does to the server's rows. The rules:
 *
 * 1. Last write wins per row: a row is taken when it was written later than the server's. At the
 *    same moment the server's row stays, so sending a batch twice changes nothing.
 * 2. A deletion is a write. A later write of the row brings it back.
 * 3. Deleting a row hides what hangs under it, without touching those rows. Something written under
 *    it later than the deletion brings it back with everything it had; a deletion older than
 *    something live under the row is refused. Either way a workout that was still being logged on
 *    another device is not lost.
 * 4. Two live sets in one place of one exercise (two devices logged the same set): both are kept;
 *    the one logged later moves to the next free place of that set type.
 * 5. Two active program runs: the later one stays active.
 * 6. Two exercises in one slot of a workout imported from another app (two devices took the same
 *    file in): the later one stays.
 * 7. An erased workout or program has nothing left to come back with. What was written before it was
 *    erased goes on the device too; what was written later is refused until all of it comes, so
 *    there is never a workout without the sets it had, nor a run of an empty program.
 * 8. A workout sent whole takes the place of what the server holds under it: a backup taken back in
 *    brings its exercises under new ids, and they must not stand there twice.
 */
export function planPush(input: PushInput): PushPlan {
  const ledger = new Ledger(input.stored);
  const outcomes = new Array<Outcome>(input.incoming.length);
  const order = input.incoming
    .map((row, index) => ({ row, index }))
    .sort((a, b) => orderOf(a.row.collection) - orderOf(b.row.collection) || a.index - b.index);
  for (const { row, index } of order) {
    outcomes[index] = applyRow(ledger, row, input);
  }
  settleSetPlaces(ledger);
  settleActiveRuns(ledger);
  settleImportedExercises(ledger);
  settleWholeWorkouts(ledger, input.incoming, input.stored);
  input.incoming.forEach((row, index) => {
    outcomes[index] = afterSettling(ledger, row, outcomes[index] ?? { status: 'unchanged' });
  });
  return { outcomes, writes: ledger.writes(), resend: ledger.resends() };
}

function applyRow(ledger: Ledger, row: IncomingRow, input: PushInput): Outcome {
  const updatedAt = earlier(row.updatedAt, input.now);
  const current = ledger.get(row);
  if (row.deleted) {
    return applyDeletion(ledger, row, updatedAt, input.newestLiveDescendant.get(keyOf(row)));
  }
  if (current?.erased && current.updatedAt < updatedAt && !(row.whole || row.made)) return ERASED;
  if (current !== undefined && current.updatedAt >= updatedAt) {
    const same =
      !current.deleted && current.updatedAt === updatedAt && jsonEqual(current.data, row.data);
    return same ? { status: 'unchanged' } : { status: 'rejected', reason: 'stale', current };
  }
  const written: StoredRow = {
    collection: row.collection,
    id: row.id,
    updatedAt,
    deleted: false,
    data: row.data,
  };
  const ancestors = ancestorsOf(ledger, written);
  if (ancestors === null) return { status: 'rejected', reason: 'missing_parent', current: null };
  const erased = ancestors.find((ancestor) => ancestor.erased);
  if (erased) return underErased(written, erased);
  ledger.put(written);
  revive(ledger, ancestors, updatedAt);
  return { status: 'applied' };
}

const ERASED: Outcome = { status: 'rejected', reason: 'erased', current: null };

/** A row written under an erased one: gone with it, unless it was written after that. */
function underErased(row: StoredRow, { updatedAt }: StoredRow): Outcome {
  if (updatedAt < row.updatedAt) return ERASED;
  const current = { ...row, updatedAt, deleted: true, data: {} };
  return { status: 'rejected', reason: 'stale', current };
}

function applyDeletion(
  ledger: Ledger,
  row: RowRef,
  updatedAt: Instant,
  newestLiveDescendant: Instant | undefined,
): Outcome {
  const current = ledger.get(row);
  // Nothing to delete: the row never reached the server.
  if (current === undefined || current.erased) return { status: 'unchanged' };
  if (current.updatedAt >= updatedAt) {
    return current.deleted
      ? { status: 'unchanged' }
      : { status: 'rejected', reason: 'stale', current };
  }
  if (!current.deleted && newestLiveDescendant !== undefined && newestLiveDescendant > updatedAt) {
    // The device has dropped what hung under the row; it needs it back.
    ledger.resend(row);
    return { status: 'rejected', reason: 'has_newer_child', current };
  }
  ledger.put({ ...current, deleted: true, updatedAt });
  return { status: 'applied' };
}

/** The rows above `row`, nearest first; `null` when one of them is not on the server. */
function ancestorsOf(ledger: Ledger, row: StoredRow): StoredRow[] | null {
  const ancestors: StoredRow[] = [];
  let parent = ledger.parentOf(row);
  while (parent !== null) {
    if (parent === undefined) return null;
    ancestors.push(parent);
    parent = ledger.parentOf(parent);
  }
  return ancestors;
}

/**
 * Brings back the deleted rows above a row written at `updatedAt`, as far up as they were deleted
 * before that moment. A row deleted later than that stays deleted, and so does all above it.
 */
function revive(ledger: Ledger, ancestors: readonly StoredRow[], updatedAt: Instant): void {
  for (const ancestor of ancestors) {
    if (!ancestor.deleted) continue;
    if (ancestor.updatedAt >= updatedAt) return;
    ledger.put({ ...ancestor, deleted: false, updatedAt });
    ledger.resend(ancestor);
  }
}

/** A row that was taken but lost its place while the rest of the batch was settled. */
function afterSettling(ledger: Ledger, row: IncomingRow, outcome: Outcome): Outcome {
  if (outcome.status !== 'applied' || row.deleted) return outcome;
  const current = ledger.get(row);
  if (current === undefined) return outcome;
  if (!current.deleted && jsonEqual(current.data, row.data)) return outcome;
  return { status: 'rejected', reason: 'adjusted', current };
}
