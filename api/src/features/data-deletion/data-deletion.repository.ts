import { sql } from 'kysely';
import type { UserTransaction } from '../../db/user-scope.js';
import type { Collection } from '../../engine/sync/collections.js';
import type { Instant } from '../../engine/sync/instant.js';
import { decodeRow } from '../../model/decode.js';

/** A live row that is to go. */
export interface LiveRow {
  collection: Collection;
  id: string;
  updatedAt: Instant;
}

export interface DataDeletionRepository {
  /** The lifter's live rows of a collection, of ids that begin with `prefix`. */
  live(trx: UserTransaction, collection: Collection, prefix?: string): Promise<LiveRow[]>;
}

export function createDataDeletionRepository(): DataDeletionRepository {
  return {
    async live(trx, collection, prefix = '') {
      const { rows } = await sql<Record<string, unknown>>`
        select * from ${sql.table(`app.${collection}`)}
        where deleted_at is null and starts_with(id, ${prefix}) order by id`.execute(trx);
      return rows.map((record) => {
        const { id, updatedAt } = decodeRow(collection, record);
        return { collection, id, updatedAt };
      });
    },
  };
}
