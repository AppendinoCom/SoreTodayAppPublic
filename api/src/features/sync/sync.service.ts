import { isOfImportedWorkout } from '../../engine/sync/invariants.js';
import { instantOf, later } from '../../engine/sync/instant.js';
import { planPush, type PushPlan } from '../../engine/sync/merge.js';
import { pageOfChanges } from '../../engine/sync/paging.js';
import type { IncomingRow, Outcome, RowRef, StoredRow } from '../../engine/sync/rows.js';
import type { DeletedEraser, ErasedPart } from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { ApiError } from '../../plugins/api-error.js';
import type { CollectionOverview, PulledRow, SyncRepository } from './sync.repository.js';
import {
  COACHED_PLAN,
  COLLECTIONS,
  PARENTS,
  type Collection,
} from '../../engine/sync/collections.js';
import { outcomesOfDayNotes, planDayNotes } from './sync.day-notes.js';

export interface PushResult {
  /** One per row sent, in the same order. */
  outcomes: Outcome[];
  /** The user's change counter after the push; a pull from an older cursor brings the rest. */
  head: number;
}

export interface PullResult {
  rows: PulledRow[];
  cursor: number;
  hasMore: boolean;
}

export interface SyncOverview {
  /** The lifter's change counter: the cursor a pull would start after. */
  cursor: number;
  collections: CollectionOverview[];
}

export interface SyncService {
  push(userId: string, rows: readonly IncomingRow[]): Promise<PushResult>;
  /** Applies rows inside a transaction the caller holds; the REST writes go through it. */
  writeRows(trx: UserTransaction, userId: string, rows: readonly IncomingRow[]): Promise<Outcome[]>;
  /**
   * Erases the content of what is already deleted, inside a transaction the caller holds. A later
   * write of a device cannot bring a workout back without its sets, nor a program without its run.
   */
  eraseDeleted: DeletedEraser;
  /** The same on its own, for a device whose lifter deleted the data there. */
  erase(userId: string, parts: readonly ErasedPart[]): Promise<void>;
  pull(userId: string, cursor: number, limit: number): Promise<PullResult>;
  overview(userId: string): Promise<SyncOverview>;
}

export interface SyncServiceOptions {
  scope: UserScope;
  repository: SyncRepository;
  now?: () => Date;
  pushMaxRows: number;
  pullMaxRows: number;
  /** True when the lifter has an active coach and may not change their training plan. */
  isManaged?: ((userId: string) => Promise<boolean>) | undefined;
}

function checkBatch(rows: readonly IncomingRow[], maxRows: number): void {
  if (rows.length > maxRows) {
    throw new ApiError(413, 'batch_too_large', `A push carries at most ${maxRows} rows`, {
      max_rows: maxRows,
    });
  }
  const seen = new Set<string>();
  for (const row of rows) {
    const key = `${row.collection}/${row.id}`;
    if (seen.has(key)) throw new ApiError(400, 'duplicate_row', `${key} is in the batch twice`);
    seen.add(key);
  }
}

const idsOf = (rows: readonly RowRef[], collection: Collection): string[] =>
  rows.filter((row) => row.collection === collection).map((row) => row.id);

/**
 * Everything the sync rules need to decide a batch: its rows, every row above them and what the
 * rules settle (live sets of the same exercises, exercises of the same imported workouts, all that
 * is under a workout sent whole, active program runs).
 */
async function loadContext(
  repository: SyncRepository,
  trx: UserTransaction,
  incoming: readonly IncomingRow[],
): Promise<StoredRow[]> {
  const loaded = new Map<string, StoredRow>();
  const add = (rows: readonly StoredRow[]) =>
    rows.forEach((row) => loaded.set(`${row.collection}/${row.id}`, row));
  for (const collection of COLLECTIONS)
    add(await repository.load(trx, collection, idsOf(incoming, collection)));
  // Walk up: parents named by the batch or by the rows loaded so far.
  for (const collection of [...COLLECTIONS].reverse()) {
    const link = PARENTS[collection];
    if (link === undefined) continue;
    const children = [
      ...incoming.filter((row) => row.collection === collection),
      ...[...loaded.values()].filter((row) => row.collection === collection),
    ];
    const parentIds = children.flatMap((row) => {
      const id = link.ref === 'id' ? row.id : 'data' in row ? row.data[link.ref] : undefined;
      return typeof id === 'string' && !loaded.has(`${link.collection}/${id}`) ? [id] : [];
    });
    add(await repository.load(trx, link.collection, [...new Set(parentIds)]));
  }
  const exerciseIds = incoming.flatMap((row) =>
    row.collection === 'logged_sets' && !row.deleted
      ? [String(row.data['workout_exercise_id'])]
      : [],
  );
  add(await repository.liveSets(trx, [...new Set(exerciseIds)]));
  const imported = [...loaded.values(), ...incoming].flatMap((row) =>
    'data' in row && isOfImportedWorkout(row) ? [String(row.data['workout_id'])] : [],
  );
  add(await repository.liveExercises(trx, [...new Set(imported)]));
  const whole = incoming.flatMap((row) =>
    row.collection === 'workouts' && !row.deleted && row.whole ? [row.id] : [],
  );
  const underWhole = await repository.liveExercises(trx, whole);
  add(underWhole);
  add(await repository.liveSets(trx, idsOf(underWhole, 'workout_exercises')));
  add(await repository.activeRuns(trx));
  return [...loaded.values()];
}

interface ApplyDeps {
  repository: SyncRepository;
  now: () => Date;
}

type ApplyResult = { outcomes: Outcome[]; head: number };
type ApplyFn = (
  trx: UserTransaction,
  userId: string,
  rows: readonly IncomingRow[],
  trusted?: boolean,
) => Promise<ApplyResult>;

/** `trusted`: rows the server made itself, whose times are not trimmed to its clock. */
async function applyRows(
  deps: ApplyDeps,
  trx: UserTransaction,
  userId: string,
  rows: readonly IncomingRow[],
  trusted = false,
): Promise<ApplyResult> {
  const { repository, now } = deps;
  const head = await repository.lockHead(trx, userId);
  const stored = await loadContext(repository, trx, rows);
  const deletions = rows.filter((row) => row.deleted);
  const clock = instantOf(now());
  const plan: PushPlan = planPush({
    incoming: rows,
    stored,
    newestLiveDescendant: await repository.newestLiveDescendants(trx, userId, deletions),
    now: trusted ? rows.reduce((at, row) => later(at, row.updatedAt), clock) : clock,
  });
  if (plan.writes.length === 0 && plan.resend.length === 0)
    return { outcomes: plan.outcomes, head };
  await repository.write(trx, userId, plan.writes);
  await repository.renumberDescendants(trx, userId, plan.resend);
  return { outcomes: plan.outcomes, head: await repository.advanceHead(trx, userId) };
}

/** A managed lifter's push: plan rows are refused with the server row (or a deletion) back. */
async function applyManaged(
  deps: ApplyDeps,
  apply: ApplyFn,
  trx: UserTransaction,
  userId: string,
  rows: readonly IncomingRow[],
): Promise<ApplyResult> {
  const allowed: IncomingRow[] = [];
  const allowedIndexes: number[] = [];
  const blocked: { row: IncomingRow; index: number }[] = [];
  rows.forEach((row, index) => {
    if (COACHED_PLAN.has(row.collection)) blocked.push({ row, index });
    else {
      allowed.push(row);
      allowedIndexes.push(index);
    }
  });
  if (blocked.length === 0) return apply(trx, userId, rows);
  const result = await apply(trx, userId, allowed);
  const outcomes = new Array<Outcome>(rows.length);
  allowedIndexes.forEach((original, position) => {
    outcomes[original] = result.outcomes[position] ?? { status: 'unchanged' };
  });
  const clock = instantOf(deps.now());
  for (const { row, index } of blocked) {
    const stored = (await deps.repository.load(trx, row.collection, [row.id]))[0];
    outcomes[index] = {
      status: 'rejected',
      reason: 'managed_read_only',
      current: stored ?? {
        collection: row.collection,
        id: row.id,
        updatedAt: clock,
        deleted: true,
        data: {},
      },
    };
  }
  return { outcomes, head: result.head };
}

/** A push from the lifter's own devices: coach's day notes take only the read mark. */
async function applyOwn(
  deps: ApplyDeps,
  apply: ApplyFn,
  trx: UserTransaction,
  userId: string,
  rows: readonly IncomingRow[],
  managed: boolean,
): Promise<ApplyResult> {
  const clock = instantOf(deps.now());
  const deletion = (row: RowRef): StoredRow => ({
    ...row,
    updatedAt: clock,
    deleted: true,
    data: {},
  });
  const plan = await planDayNotes(deps.repository, trx, rows, (row) =>
    deletion({ collection: row.collection, id: row.id }),
  );
  const result = managed
    ? await applyManaged(deps, apply, trx, userId, plan.rows)
    : await apply(trx, userId, plan.rows);
  return {
    outcomes: await outcomesOfDayNotes(deps.repository, trx, rows, plan, result.outcomes),
    head: result.head,
  };
}

export function createSyncService(options: SyncServiceOptions): SyncService {
  const { scope, repository } = options;
  const now = options.now ?? (() => new Date());
  const apply: ApplyFn = (trx, userId, rows, trusted = false) =>
    applyRows({ repository, now }, trx, userId, rows, trusted);

  const eraseDeleted: DeletedEraser = async (trx, userId, parts) => {
    // A push that is under way ends first, so nothing lands under a workout as it is erased.
    await repository.lockHead(trx, userId);
    const all = parts.includes('everything');
    if (all || parts.includes('history')) await repository.eraseWorkouts(trx, userId);
    if (all || parts.includes('wellness')) await repository.eraseWellness(trx, userId);
    if (!all) return;
    await repository.eraseTheRest(trx, userId);
    await repository.advanceHead(trx, userId);
  };

  return {
    eraseDeleted,
    erase: (userId, parts) => scope(userId, (trx) => eraseDeleted(trx, userId, parts)),
    async writeRows(trx, userId, rows) {
      // The server writes all there is of a row it makes; an erased one may come back with it.
      const made = rows.map((row) => (row.deleted ? row : { ...row, made: true }));
      return (await apply(trx, userId, made, true)).outcomes;
    },
    async push(userId, rows) {
      checkBatch(rows, options.pushMaxRows);
      const managed = options.isManaged ? await options.isManaged(userId) : false;
      return scope(userId, (trx) =>
        applyOwn({ repository, now }, apply, trx, userId, rows, managed),
      );
    },
    pull(userId, cursor, limit) {
      const pageSize = Math.min(limit, options.pullMaxRows);
      return scope(userId, async (trx) => {
        const head = await repository.head(trx, userId);
        if (cursor >= head) return { rows: [], cursor: Math.max(cursor, head), hasMore: false };
        const lists = [];
        for (const collection of COLLECTIONS) {
          const range = { after: cursor, upTo: head, limit: pageSize + 1 };
          lists.push(await repository.changes(trx, collection, range));
        }
        lists.push(
          await repository.erasures(trx, { after: cursor, upTo: head, limit: pageSize + 1 }),
        );
        const page = pageOfChanges(lists, pageSize, head);
        return { rows: page.rows, cursor: page.cursor, hasMore: page.hasMore };
      });
    },
    overview(userId) {
      return scope(userId, async (trx) => ({
        cursor: await repository.head(trx, userId),
        collections: await repository.overview(trx),
      }));
    },
  };
}
