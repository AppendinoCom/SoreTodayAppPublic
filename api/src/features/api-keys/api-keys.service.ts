import type { Database } from '../../db/database.js';
import type { UserScope } from '../../db/user-scope.js';
import { instantOf } from '../../engine/sync/instant.js';
import { ApiError } from '../../plugins/api-error.js';
import type { ApiKeyIdentity, ApiKeyScope, ApiKeyVerifier } from '../../plugins/auth.js';
import type { ApiKeyRow, ApiKeysRepository } from './api-keys.repository.js';
import { hashKey, newKey, prefixOf, sameHash } from './api-keys.secrets.js';

/** A key as lists show it: never the key itself, nor its hash. */
export interface ApiKeyView {
  id: string;
  name: string;
  prefix: string;
  scopes: ApiKeyScope[];
  created_at: string;
  last_used_at: string | null;
  revoked_at: string | null;
}

export interface ApiKeysService {
  /** Makes a key; the answer is the only time the key itself is seen. */
  create(
    userId: string,
    input: { name: string; scopes: ApiKeyScope[] },
  ): Promise<ApiKeyView & { key: string }>;
  list(userId: string): Promise<ApiKeyView[]>;
  revoke(userId: string, id: string): Promise<boolean>;
}

export interface ApiKeysDeps {
  scope: UserScope;
  repository: ApiKeysRepository;
  maxPerUser: number;
  now: () => Date;
  newId: () => string;
}

const view = (row: ApiKeyRow): ApiKeyView => ({
  id: row.id,
  name: row.name,
  prefix: row.prefix,
  scopes: row.scopes,
  created_at: row.created_at,
  last_used_at: row.last_used_at,
  revoked_at: row.revoked_at,
});

/** `write` comes with `read`; scopes in a fixed order. */
export function normalizeScopes(scopes: readonly ApiKeyScope[]): ApiKeyScope[] {
  return scopes.includes('write') ? ['read', 'write'] : ['read'];
}

export function createApiKeysService(deps: ApiKeysDeps): ApiKeysService {
  const { scope, repository } = deps;
  return {
    create: (userId, { name, scopes }) =>
      scope(userId, async (trx) => {
        if ((await repository.countLive(trx)) >= deps.maxPerUser) {
          throw new ApiError(409, 'too_many_api_keys', `At most ${deps.maxPerUser} live API keys`);
        }
        const made = newKey();
        const row = {
          id: deps.newId(),
          user_id: userId,
          name,
          prefix: made.prefix,
          key_hash: made.hash,
          scopes: normalizeScopes(scopes),
          created_at: instantOf(deps.now()),
        };
        await repository.insert(trx, row);
        return { ...view({ ...row, last_used_at: null, revoked_at: null }), key: made.secret };
      }),
    list: (userId) => scope(userId, async (trx) => (await repository.list(trx)).map(view)),
    revoke: (userId, id) =>
      scope(userId, (trx) => repository.revoke(trx, id, instantOf(deps.now()))),
  };
}

/** Finds the owner of a key for the `auth` hook and notes its use. */
export function createApiKeyVerifier(
  db: Database,
  repository: ApiKeysRepository,
  now: () => Date,
): ApiKeyVerifier {
  return {
    async verify(key): Promise<ApiKeyIdentity | null> {
      const prefix = prefixOf(key);
      if (prefix === null) return null;
      const row = await repository.findByPrefix(db, prefix);
      if (row === null || row.revoked_at !== null || !sameHash(row.key_hash, hashKey(key)))
        return null;
      await repository.touch(db, row.id, instantOf(now()));
      return { userId: row.user_id, keyId: row.id, scopes: row.scopes };
    },
  };
}
