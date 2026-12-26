import type { Database } from '../../db/database.js';
import { instantOf, parseInstant } from '../../engine/sync/instant.js';
import {
  hashSecret,
  sameHash,
  secretPrefix,
  type SecretTag,
} from '../../plugins/bearer-secrets.js';
import type { OAuthRepository } from './oauth.repository.js';

/** The connection an access token belongs to. */
export interface TokenIdentity<S extends string> {
  userId: string;
  keyId: string;
  scopes: S[];
  resource: string;
  expiresAt: string;
}

/** Finds the lifter behind an access token for the `auth` hook and notes its use. */
export function createOAuthVerifier<S extends string>(
  db: Database,
  repository: OAuthRepository<S>,
  now: () => Date,
  tag: SecretTag = 'sta',
): { verify(token: string): Promise<TokenIdentity<S> | null> } {
  return {
    async verify(token) {
      const prefix = secretPrefix(tag, token);
      if (prefix === null) return null;
      const row = await repository.findToken(db, prefix);
      if (row === null || !sameHash(row.secret_hash, hashSecret(token))) return null;
      const at = instantOf(now());
      const expiresAt = parseInstant(row.expires_at);
      if (expiresAt === null || expiresAt <= at) return null;
      await repository.touch(db, row.user_id, row.grant_id, at);
      return {
        userId: row.user_id,
        keyId: row.grant_id,
        scopes: row.scopes,
        resource: row.resource,
        expiresAt,
      };
    },
  };
}
