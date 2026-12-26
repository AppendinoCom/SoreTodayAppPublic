import { IMPORTED_WORKOUT_PREFIX } from '../import/stable-id.js';
import type { Ledger } from './ledger.js';
import type { StoredRow } from './rows.js';

function grouped(rows: readonly StoredRow[], keyOf: (row: StoredRow) => string): StoredRow[][] {
  const groups = new Map<string, StoredRow[]>();
  for (const row of rows) {
    const key = keyOf(row);
    groups.set(key, [...(groups.get(key) ?? []), row]);
  }
  return [...groups.values()];
}

function isHidden(ledger: Ledger, row: StoredRow): boolean {
  const parent = ledger.parentOf(row);
  // A row whose parent was not loaded was loaded as a visible one.
  if (parent === null || parent === undefined) return false;
  return parent.deleted || isHidden(ledger, parent);
}

const text = (value: unknown): string => (typeof value === 'string' ? value : '');
const index = (row: StoredRow): number => Number(row.data['set_index']);

/** The set logged first first; at the same moment the smaller id, so every server decides alike. */
function loggedFirst(a: StoredRow, b: StoredRow): number {
  const at = text(a.data['logged_at']).localeCompare(text(b.data['logged_at']));
  return at !== 0 ? at : a.id < b.id ? -1 : 1;
}

/**
 * An exercise of a workout has one set per type and index. When two devices each logged a set in
 * the same place, neither is dropped: the one logged first keeps the place and every later one
 * moves to the next free index of that type, at the moment of the latest of the clashing sets.
 */
export function settleSetPlaces(ledger: Ledger): void {
  const live = ledger.all().filter((row) => row.collection === 'logged_sets' && !row.deleted);
  const ofType = (row: StoredRow): string =>
    JSON.stringify([row.data['workout_exercise_id'], row.data['type']]);
  for (const sets of grouped(live, ofType)) {
    const taken = new Set(sets.map(index));
    let next = Math.max(...taken) + 1;
    for (const clash of grouped(sets, (row) => String(index(row)))) {
      if (clash.length < 2) continue;
      const [keeper, ...moved] = clash.sort(loggedFirst);
      if (keeper === undefined) continue;
      const latest = clash.map((row) => row.updatedAt).reduce((a, b) => (a > b ? a : b));
      for (const row of moved) {
        while (taken.has(next)) next += 1;
        taken.add(next);
        ledger.put({ ...row, data: { ...row.data, set_index: next }, updatedAt: latest });
      }
    }
  }
}

/** The later row first; at the same moment the smaller id, so every server decides alike. */
function latestFirst(a: StoredRow, b: StoredRow): number {
  if (a.updatedAt !== b.updatedAt) return a.updatedAt > b.updatedAt ? -1 : 1;
  return a.id < b.id ? -1 : 1;
}

/**
 * A lifter follows one program at a time. When two devices each made a run the active one, the
 * later one stays active and the other is put aside, at the moment of the one that stays.
 */
export function settleActiveRuns(ledger: Ledger): void {
  const active = ledger
    .all()
    .filter(
      (row) =>
        row.collection === 'program_runs' &&
        !row.deleted &&
        row.data['is_active'] === true &&
        !isHidden(ledger, row),
    );
  if (active.length < 2) return;
  const [winner, ...losers] = active.sort(latestFirst);
  if (winner === undefined) return;
  for (const loser of losers) {
    ledger.put({
      ...loser,
      data: { ...loser.data, is_active: false },
      updatedAt: winner.updatedAt,
    });
  }
}

/** Whether a row is an exercise in a workout that an import of another app's file made. */
export const isOfImportedWorkout = (row: Pick<StoredRow, 'collection' | 'data'>): boolean =>
  row.collection === 'workout_exercises' &&
  text(row.data['workout_id']).startsWith(IMPORTED_WORKOUT_PREFIX);

/**
 * The same file taken in on two devices before they synced makes one workout, as its id comes from
 * the file, but each device gives the exercises in it ids of its own. Of two exercises in one slot
 * of such a workout the later one stays and the other goes, at the moment of the one that stays.
 */
export function settleImportedExercises(ledger: Ledger): void {
  const live = ledger
    .all()
    .filter((row) => isOfImportedWorkout(row) && !row.deleted && text(row.data['slot_id']) !== '');
  const slotOf = (row: StoredRow) => JSON.stringify([row.data['workout_id'], row.data['slot_id']]);
  for (const copies of grouped(live, slotOf)) {
    const [kept, ...others] = copies.sort(latestFirst);
    for (const other of others)
      if (kept) ledger.put({ ...other, deleted: true, updatedAt: kept.updatedAt });
  }
}
