import { sql } from 'kysely';
import {
  COLLECTIONS,
  descentsOf,
  PARENTS,
  type Collection,
} from '../../engine/sync/collections.js';
import type { Instant } from '../../engine/sync/instant.js';
import { keyOf, type RowKey, type RowRef, type StoredRow } from '../../engine/sync/rows.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, instantOf } from '../../model/decode.js';
import { dataColumns } from '../../model/rows.js';
import { erasing, type Erasing } from './sync.erasing.js';
import { hiddenUnder, idsAlong, newestAlong, table } from './sync.sql.js';

/** A row of a pull: deleted when it or a row above it is. */
export type PulledRow = StoredRow & { seq: number };

/** Rows of one collection as devices show them, and when the latest one was written. */
export interface CollectionOverview {
  collection: Collection;
  rows: number;
  last_updated_at: string | null;
}

export interface SyncRepository extends Erasing {
  /** Live row counts and last writes of every collection of the lifter. */
  overview(trx: UserTransaction): Promise<CollectionOverview[]>;
  /** Locks the user's change counter for this transaction and returns it. */
  lockHead(trx: UserTransaction, userId: string): Promise<number>;
  /** Moves the user's change counter past every number taken in this transaction. */
  advanceHead(trx: UserTransaction, userId: string): Promise<number>;
  /** The user's change counter as committed. */
  head(trx: UserTransaction, userId: string): Promise<number>;
  load(trx: UserTransaction, collection: Collection, ids: readonly string[]): Promise<StoredRow[]>;
  /** Live sets of the given workout exercises. */
  liveSets(trx: UserTransaction, workoutExerciseIds: readonly string[]): Promise<StoredRow[]>;
  /** Live exercises of the given workouts. */
  liveExercises(trx: UserTransaction, workoutIds: readonly string[]): Promise<StoredRow[]>;
  /** Active program runs with their programs. */
  activeRuns(trx: UserTransaction): Promise<StoredRow[]>;
  newestLiveDescendants(
    trx: UserTransaction,
    userId: string,
    roots: readonly RowRef[],
  ): Promise<Map<RowKey, Instant>>;
  write(trx: UserTransaction, userId: string, rows: readonly StoredRow[]): Promise<void>;
  /** Gives every row under `roots` a new change number, so every device gets it again. */
  renumberDescendants(
    trx: UserTransaction,
    userId: string,
    roots: readonly RowRef[],
  ): Promise<void>;
  changes(trx: UserTransaction, collection: Collection, range: ChangeRange): Promise<PulledRow[]>;
  /**
   * Erased deletions of workouts that were written again since, each at the number the deletion
   * had. What a device holds under such a workout is not what the server has now.
   */
  erasures(trx: UserTransaction, range: ChangeRange): Promise<PulledRow[]>;
}

/** Changes numbered above `after` and up to `upTo`, the lowest `limit` of them. */
export interface ChangeRange {
  after: number;
  upTo: number;
  limit: number;
}

const erasures: SyncRepository['erasures'] = async (trx, { after, upTo, limit }) => {
  const { rows } = await sql<{ id: string; erased_at: string; erased_seq: number }>`
    select id, erased_at, erased_seq from app.workouts
    where erased_seq > ${after} and erased_seq <= ${upTo} and seq <> erased_seq
    order by erased_seq limit ${limit}`.execute(trx);
  return rows.map(({ id, erased_at, erased_seq }) => ({
    ...{ collection: 'workouts', id, seq: Number(erased_seq), deleted: true, erased: true },
    updatedAt: instantOf(erased_at, 'erased_at'),
    data: {},
  }));
};

const decodeAll = (collection: Collection, rows: readonly Record<string, unknown>[]) =>
  rows.map((row) => decodeRow(collection, row));

function groupIds(roots: readonly RowRef[]): Map<Collection, string[]> {
  const groups = new Map<Collection, string[]>();
  for (const root of roots)
    groups.set(root.collection, [...(groups.get(root.collection) ?? []), root.id]);
  return groups;
}

/** The row as the database stores it: the five common columns and its data columns. */
function storedRecord(userId: string, row: StoredRow): Record<string, unknown> {
  return {
    ...row.data,
    user_id: userId,
    id: row.id,
    updated_at: row.updatedAt,
    deleted_at: row.deleted ? row.updatedAt : null,
  };
}

async function write(trx: UserTransaction, userId: string, rows: readonly StoredRow[]) {
  for (const collection of COLLECTIONS) {
    const records = rows.filter((row) => row.collection === collection);
    if (records.length === 0) continue;
    const columns = ['user_id', 'id', 'updated_at', 'deleted_at', ...dataColumns(collection)];
    const json = JSON.stringify(records.map((row) => storedRecord(userId, row)));
    const list = sql.join(columns.map((column) => sql.ref(column)));
    const picked = sql.join(columns.map((column) => sql.ref(`r.${column}`)));
    const updates = sql.join(
      [...columns.slice(2), 'seq'].map(
        (column) => sql`${sql.ref(column)} = excluded.${sql.ref(column)}`,
      ),
    );
    await sql`insert into ${table(collection)} (${list}, seq)
      select ${picked}, nextval('app.change_seq')
      from jsonb_populate_recordset(null::${table(collection)}, ${json}::jsonb) as r
      on conflict (user_id, id) do update set ${updates}`.execute(trx);
  }
}

/** The user's change counter (app.sync_heads). */
const heads: Pick<SyncRepository, 'lockHead' | 'advanceHead' | 'head'> = {
  async lockHead(trx, userId) {
    await sql`insert into app.sync_heads (user_id) values (${userId}) on conflict do nothing`.execute(
      trx,
    );
    const { rows } = await sql<{ seq: number }>`
        select seq from app.sync_heads where user_id = ${userId} for update`.execute(trx);
    return rows[0]?.seq ?? 0;
  },
  async advanceHead(trx, userId) {
    const { rows } = await sql<{ seq: number }>`
        update app.sync_heads set seq = nextval('app.change_seq')
        where user_id = ${userId} returning seq`.execute(trx);
    return rows[0]?.seq ?? 0;
  },
  async head(trx, userId) {
    const { rows } = await sql<{ seq: number }>`
        select seq from app.sync_heads where user_id = ${userId}`.execute(trx);
    return rows[0]?.seq ?? 0;
  },
};

/** Rows the sync rules decide a batch against. */
const loads: Pick<SyncRepository, 'load' | 'liveSets' | 'liveExercises' | 'activeRuns'> = {
  async load(trx, collection, ids) {
    if (ids.length === 0) return [];
    const { rows } = await sql<Record<string, unknown>>`
        select * from ${table(collection)} where id = any(${[...ids]}::text[])`.execute(trx);
    return decodeAll(collection, rows);
  },
  async liveSets(trx, workoutExerciseIds) {
    if (workoutExerciseIds.length === 0) return [];
    const { rows } = await sql<Record<string, unknown>>`
        select * from app.logged_sets
        where workout_exercise_id = any(${[...workoutExerciseIds]}::text[])
          and deleted_at is null`.execute(trx);
    return decodeAll('logged_sets', rows);
  },
  async liveExercises(trx, workoutIds) {
    if (workoutIds.length === 0) return [];
    const { rows } = await sql<Record<string, unknown>>`
        select * from app.workout_exercises
        where workout_id = any(${[...workoutIds]}::text[]) and deleted_at is null`.execute(trx);
    return decodeAll('workout_exercises', rows);
  },
  async activeRuns(trx) {
    const runs = await sql<Record<string, unknown>>`
        select * from app.program_runs where is_active and deleted_at is null`.execute(trx);
    const programs = await sql<Record<string, unknown>>`
        select p.* from app.programs p join app.program_runs r on r.user_id = p.user_id and r.id = p.id
        where r.is_active and r.deleted_at is null`.execute(trx);
    return [...decodeAll('programs', programs.rows), ...decodeAll('program_runs', runs.rows)];
  },
};

const overviews: Pick<SyncRepository, 'overview'> = {
  async overview(trx) {
    const result: CollectionOverview[] = [];
    for (const collection of COLLECTIONS) {
      const { rows } = await sql<{ rows: number; last_updated_at: string | null }>`
        select count(*)::int as rows,
          to_char(max(updated_at) at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"')
            as last_updated_at
        from ${table(collection)} as t
        where deleted_at is null and not ${hiddenUnder(collection, 't')}`.execute(trx);
      result.push({
        collection,
        rows: rows[0]?.rows ?? 0,
        last_updated_at: rows[0]?.last_updated_at ?? null,
      });
    }
    return result;
  },
};

export function createSyncRepository(): SyncRepository {
  return {
    ...heads,
    ...erasing,
    erasures,
    ...loads,
    ...overviews,
    async newestLiveDescendants(trx, userId, roots) {
      const newest = new Map<RowKey, Instant>();
      for (const [collection, ids] of groupIds(roots)) {
        for (const path of descentsOf(collection)) {
          const { rows } = await newestAlong(userId, path, ids).execute(trx);
          for (const { root_id, newest: at } of rows) {
            const key = keyOf({ collection, id: root_id });
            const known = newest.get(key);
            if (known === undefined || at > known) newest.set(key, at as Instant);
          }
        }
      }
      return newest;
    },
    write,
    async renumberDescendants(trx, userId, roots) {
      for (const [collection, ids] of groupIds(roots)) {
        for (const path of descentsOf(collection)) {
          const target = path.at(-1);
          if (target === undefined) continue;
          await sql`update ${table(target)} set seq = nextval('app.change_seq')
            where user_id = ${userId} and id in (${idsAlong(userId, path, ids, false)})`.execute(
            trx,
          );
        }
      }
    },
    async changes(trx, collection, { after, upTo, limit }) {
      const hidden = PARENTS[collection] ? hiddenUnder(collection, 't') : sql<boolean>`false`;
      const { rows } = await sql<Record<string, unknown>>`
        select t.*, ${hidden} as hidden from ${table(collection)} as t
        where t.seq > ${after} and t.seq <= ${upTo}
        order by t.seq limit ${limit}`.execute(trx);
      return rows.map((row) => {
        const decoded = decodeRow(collection, row);
        return row['hidden'] === true ? { ...decoded, deleted: true } : decoded;
      });
    },
  };
}
