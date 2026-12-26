import { sql } from 'kysely';
import type { Database } from '../../db/database.js';
import type { UserTransaction } from '../../db/user-scope.js';
import type { ApiKeyScope } from '../../plugins/auth.js';

export interface GrantRow<S extends string = ApiKeyScope> {
  user_id: string;
  id: string;
  client_name: string;
  redirect_host: string;
  client_id: string;
  scopes: S[];
  resource: string;
  created_at: string;
  last_used_at: string | null;
}

export interface CodeRow<S extends string = ApiKeyScope> {
  user_id: string;
  prefix: string;
  secret_hash: string;
  client_id: string;
  client_name: string;
  redirect_uri: string;
  code_challenge: string;
  scopes: S[];
  resource: string;
  expires_at: string;
  grant_id: string | null;
}

export interface TokenRow {
  user_id: string;
  grant_id: string;
  prefix: string;
  secret_hash: string;
  kind: 'access' | 'refresh';
  expires_at: string;
}

/** A token with the grant it belongs to. */
export type FoundToken<S extends string = ApiKeyScope> = TokenRow &
  Pick<GrantRow<S>, 'scopes' | 'resource' | 'client_id'>;

export interface OAuthRepository<S extends string = ApiKeyScope> {
  insertCode(trx: UserTransaction, row: Omit<CodeRow<S>, 'grant_id'>): Promise<void>;
  /** Ties a code to the grant it is exchanged for; false when it was exchanged before. */
  useCode(trx: UserTransaction, prefix: string, grantId: string): Promise<boolean>;
  insertGrant(trx: UserTransaction, row: Omit<GrantRow<S>, 'last_used_at'>): Promise<void>;
  insertTokens(trx: UserTransaction, rows: readonly TokenRow[]): Promise<void>;
  /**
   * Marks a refresh token exchanged, keeping the moment of the first time, and says that moment.
   * Null when the token is gone.
   */
  useRefresh(
    trx: UserTransaction,
    prefix: string,
    at: string,
    keepUntil: string,
  ): Promise<string | null>;
  listGrants(trx: UserTransaction): Promise<GrantRow<S>[]>;
  deleteGrant(trx: UserTransaction, id: string): Promise<boolean>;
  /** Removes codes and tokens that ran out, and the grants left without a token. */
  sweep(trx: UserTransaction, at: string): Promise<void>;
  /** These two run before anyone is known, with the API's own connection (as for API keys). */
  findCode(db: Database, prefix: string): Promise<CodeRow<S> | null>;
  findToken(db: Database, prefix: string): Promise<FoundToken<S> | null>;
  /** Notes a use, at most once a minute per grant. */
  touch(db: Database, userId: string, grantId: string, at: string): Promise<void>;
}

type Anonymous = 'findCode' | 'findToken' | 'touch';
type Grants = 'insertGrant' | 'listGrants' | 'deleteGrant' | 'sweep';

/** Codes and tokens, changed inside the lifter's own transaction, under row-level security. */
function codesAndTokens<S extends string>(
  schema: string,
): Omit<OAuthRepository<S>, Anonymous | Grants> {
  return {
    async insertCode(trx, row) {
      await trx.withSchema(schema).insertInto('oauth_codes').values(row).execute();
    },
    async useCode(trx, prefix, grantId) {
      const result = await trx
        .withSchema(schema)
        .updateTable('oauth_codes')
        .set({ grant_id: grantId })
        .where('prefix', '=', prefix)
        .where('grant_id', 'is', null)
        .executeTakeFirst();
      return Number(result.numUpdatedRows) > 0;
    },
    async insertTokens(trx, rows) {
      await trx.withSchema(schema).insertInto('oauth_tokens').values(rows).execute();
    },
    async useRefresh(trx, prefix, at, keepUntil) {
      const row = await trx
        .withSchema(schema)
        .updateTable('oauth_tokens')
        .set({
          used_at: sql<string>`coalesce(used_at, ${at}::timestamptz)`,
          expires_at: sql<string>`least(expires_at, ${keepUntil}::timestamptz)`,
        })
        .where('prefix', '=', prefix)
        .where('kind', '=', 'refresh')
        .returning('used_at')
        .executeTakeFirst();
      return row?.used_at ?? null;
    },
  };
}

/** The connected apps, in the lifter's own transaction too. */
function grants<S extends string>(schema: string): Pick<OAuthRepository<S>, Grants> {
  return {
    async insertGrant(trx, row) {
      await trx.withSchema(schema).insertInto('oauth_grants').values(row).execute();
    },
    async listGrants(trx) {
      const rows = await trx
        .withSchema(schema)
        .selectFrom('oauth_grants')
        .selectAll()
        .orderBy('created_at', 'desc')
        .orderBy('id')
        .execute();
      return rows as GrantRow<S>[];
    },
    async deleteGrant(trx, id) {
      const result = await trx
        .withSchema(schema)
        .deleteFrom('oauth_grants')
        .where('id', '=', id)
        .executeTakeFirst();
      return Number(result.numDeletedRows) > 0;
    },
    async sweep(trx, at) {
      await trx
        .withSchema(schema)
        .deleteFrom('oauth_codes')
        .where('expires_at', '<=', at)
        .execute();
      await trx
        .withSchema(schema)
        .deleteFrom('oauth_tokens')
        .where('expires_at', '<=', at)
        .execute();
      await trx
        .withSchema(schema)
        .deleteFrom('oauth_grants')
        .where(({ not, exists, selectFrom }) =>
          not(
            exists(
              selectFrom('oauth_tokens')
                .select('prefix')
                .whereRef('oauth_tokens.user_id', '=', 'oauth_grants.user_id')
                .whereRef('oauth_tokens.grant_id', '=', 'oauth_grants.id'),
            ),
          ),
        )
        .execute();
    },
  };
}

/** The tables of `app`, or those of the same shape in another schema. */
export function createOAuthRepository<S extends string = ApiKeyScope>(
  schema = 'app',
): OAuthRepository<S> {
  return {
    ...codesAndTokens<S>(schema),
    ...grants<S>(schema),
    async findCode(db, prefix) {
      const row = await db
        .withSchema(schema)
        .selectFrom('oauth_codes')
        .selectAll()
        .where('prefix', '=', prefix)
        .executeTakeFirst();
      return row === undefined ? null : (row as CodeRow<S>);
    },
    async findToken(db, prefix) {
      const row = await db
        .withSchema(schema)
        .selectFrom('oauth_tokens as t')
        .innerJoin('oauth_grants as g', (join) =>
          join.onRef('g.user_id', '=', 't.user_id').onRef('g.id', '=', 't.grant_id'),
        )
        .select([
          ...(['t.user_id', 't.grant_id', 't.prefix', 't.secret_hash', 't.kind'] as const),
          ...(['t.expires_at', 'g.scopes', 'g.resource', 'g.client_id'] as const),
        ])
        .where('t.prefix', '=', prefix)
        .executeTakeFirst();
      return row === undefined ? null : (row as FoundToken<S>);
    },
    async touch(db, userId, grantId, at) {
      await sql`update ${sql.table(`${schema}.oauth_grants`)} set last_used_at = ${at}
        where user_id = ${userId} and id = ${grantId}
        and (last_used_at is null or last_used_at < ${at}::timestamptz - interval '1 minute')`.execute(
        db,
      );
    },
  };
}
