import { sql } from 'kysely';
import type { Database } from '../../db/database.js';
import type { UserTransaction } from '../../db/user-scope.js';
import type { ApiKeyScope } from '../../plugins/auth.js';

export interface ApiKeyRow {
  id: string;
  user_id: string;
  name: string;
  prefix: string;
  key_hash: string;
  scopes: ApiKeyScope[];
  created_at: string;
  last_used_at: string | null;
  revoked_at: string | null;
}

export interface ApiKeysRepository {
  insert(trx: UserTransaction, row: Omit<ApiKeyRow, 'last_used_at' | 'revoked_at'>): Promise<void>;
  /** The lifter's keys, newest first, revoked ones included. */
  list(trx: UserTransaction): Promise<ApiKeyRow[]>;
  countLive(trx: UserTransaction): Promise<number>;
  revoke(trx: UserTransaction, id: string, at: string): Promise<boolean>;
  /**
   * The key with a prefix, of any owner: authentication runs before anyone is known, so this reads
   * with the API's own connection, outside a user's row-level security.
   */
  findByPrefix(db: Database, prefix: string): Promise<ApiKeyRow | null>;
  /** Notes a use, at most once a minute per key. */
  touch(db: Database, id: string, at: string): Promise<void>;
}

const columns = [
  'id',
  'user_id',
  'name',
  'prefix',
  'key_hash',
  'scopes',
  'created_at',
  'last_used_at',
  'revoked_at',
] as const;

const asRow = (row: Record<(typeof columns)[number], unknown>): ApiKeyRow => row as ApiKeyRow;

export function createApiKeysRepository(): ApiKeysRepository {
  return {
    async insert(trx, row) {
      await trx.insertInto('api_keys').values(row).execute();
    },
    async list(trx) {
      const rows = await trx
        .selectFrom('api_keys')
        .select(columns)
        .orderBy('created_at', 'desc')
        .orderBy('id')
        .execute();
      return rows.map(asRow);
    },
    async countLive(trx) {
      const row = await trx
        .selectFrom('api_keys')
        .select((eb) => eb.fn.countAll<string>().as('count'))
        .where('revoked_at', 'is', null)
        .executeTakeFirst();
      return Number(row?.count ?? 0);
    },
    async revoke(trx, id, at) {
      const result = await trx
        .updateTable('api_keys')
        .set({ revoked_at: at })
        .where('id', '=', id)
        .where('revoked_at', 'is', null)
        .executeTakeFirst();
      return Number(result.numUpdatedRows) > 0;
    },
    async findByPrefix(db, prefix) {
      const row = await db
        .selectFrom('api_keys')
        .select(columns)
        .where('prefix', '=', prefix)
        .executeTakeFirst();
      return row === undefined ? null : asRow(row);
    },
    async touch(db, id, at) {
      await sql`update app.api_keys set last_used_at = ${at}
        where id = ${id} and (last_used_at is null or last_used_at < ${at}::timestamptz - interval '1 minute')`.execute(
        db,
      );
    },
  };
}
