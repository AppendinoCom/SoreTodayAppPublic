import type { Outcome, IncomingRow, StoredRow } from '../../engine/sync/rows.js';
import type { UserTransaction } from '../../db/user-scope.js';
import type { SyncRepository } from './sync.repository.js';

/**
 * A lifter's own devices only read a coach's day notes and mark them read
 * (docs/adr/0005-coach-features.md). A pushed note keeps the server's text and author and takes the
 * device's `read_at` alone; a note the server does not have, or has deleted, goes back as stale.
 */
export interface DayNotePlan {
  /** The batch to apply, notes replaced by what the server keeps of them. */
  rows: IncomingRow[];
  /** Outcomes settled before applying, by index in the batch. */
  settled: Map<number, Outcome>;
  /** Indexes of notes whose read mark was taken: the device gets the server's row back. */
  merged: Set<number>;
}

const readAtOf = (row: IncomingRow): unknown =>
  row.deleted ? null : (row.data['read_at'] ?? null);

export async function planDayNotes(
  repository: SyncRepository,
  trx: UserTransaction,
  rows: readonly IncomingRow[],
  stale: (row: IncomingRow) => StoredRow,
): Promise<DayNotePlan> {
  const notes = rows.filter((row) => row.collection === 'day_notes');
  const plan: DayNotePlan = { rows: [], settled: new Map(), merged: new Set() };
  if (notes.length === 0) return { ...plan, rows: [...rows] };
  const stored = new Map(
    (
      await repository.load(
        trx,
        'day_notes',
        notes.map((note) => note.id),
      )
    ).map((row) => [row.id, row]),
  );
  rows.forEach((row, index) => {
    if (row.collection !== 'day_notes') return plan.rows.push(row);
    const kept = stored.get(row.id);
    if (kept === undefined || kept.deleted || row.deleted) {
      plan.settled.set(index, {
        status: 'rejected',
        reason: 'stale',
        current: kept ?? stale(row),
      });
      return;
    }
    plan.merged.add(index);
    plan.rows.push({
      ...row,
      deleted: false,
      data: { ...kept.data, read_at: readAtOf(row) },
    });
  });
  return plan;
}

/**
 * The outcome of every row of the original batch: settled ones as planned, applied ones from
 * `applied` (in the order of `plan.rows`), and a taken note as `adjusted` with the server's row, so
 * the device keeps the coach's text whatever it sent.
 */
export async function outcomesOfDayNotes(
  repository: SyncRepository,
  trx: UserTransaction,
  original: readonly IncomingRow[],
  plan: DayNotePlan,
  applied: readonly Outcome[],
): Promise<Outcome[]> {
  let next = 0;
  const outcomes: Outcome[] = [];
  for (const [index, row] of original.entries()) {
    const settled = plan.settled.get(index);
    if (settled !== undefined) {
      outcomes.push(settled);
      continue;
    }
    const outcome = applied[next++] ?? { status: 'unchanged' };
    if (!plan.merged.has(index) || outcome.status === 'rejected') {
      outcomes.push(outcome);
      continue;
    }
    const current = (await repository.load(trx, 'day_notes', [row.id]))[0] ?? null;
    outcomes.push({ status: 'rejected', reason: 'adjusted', current });
  }
  return outcomes;
}
