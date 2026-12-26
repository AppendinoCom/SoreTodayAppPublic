import { sql } from 'kysely';
import { COLLECTIONS } from '../../engine/sync/collections.js';
import type { UserTransaction } from '../../db/user-scope.js';

/**
 * Every table that holds a lifter's rows, children before parents. The rows between people are in
 * COACHING_TABLES (coaching.repository.invites.ts). All of them also go with the auth user, but the
 * server may not be allowed to delete that one, so nothing is left to the cascade.
 */
export const ACCOUNT_TABLES = [
  ...[...COLLECTIONS].reverse(),
  'plan_shares',
  ...(['oauth_tokens', 'oauth_codes', 'oauth_grants'] as const),
  ...(['api_keys', 'sync_heads'] as const),
] as const;

export interface AccountRepository {
  /** Removes every row of the lifter for good; returns how many went. */
  deleteAll(trx: UserTransaction, userId: string): Promise<number>;
}

export function createAccountRepository(): AccountRepository {
  return {
    async deleteAll(trx, userId) {
      let count = 0;
      for (const table of ACCOUNT_TABLES) {
        const result =
          await sql`delete from ${sql.table(`app.${table}`)} where user_id = ${userId}`.execute(
            trx,
          );
        count += Number(result.numAffectedRows ?? 0);
      }
      return count;
    },
  };
}
