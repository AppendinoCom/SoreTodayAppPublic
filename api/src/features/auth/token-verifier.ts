import { createRemoteJWKSet, errors, jwtVerify, type JWTVerifyGetKey } from 'jose';
import { z } from 'zod';
import type { Config } from '../../config.js';

/** The authenticated Supabase user a request acts for. */
export interface AuthUser {
  id: string;
  email: string | null;
}

/** Checks a bearer token; resolves to the user or `null` when the token is missing, invalid or expired. */
export interface TokenVerifier {
  verify(token: string): Promise<AuthUser | null>;
}

const claimsSchema = z.object({
  sub: z.uuid(),
  role: z.literal('authenticated'),
  email: z.string().optional(),
});

const ASYMMETRIC_ALGORITHMS = ['ES256', 'RS256', 'EdDSA'];

type KeySource = { key: JWTVerifyGetKey | Uint8Array; algorithms: string[] };

function keySource(config: Pick<Config, 'jwksUrl' | 'jwtSecret'>): KeySource {
  if (config.jwtSecret !== undefined) {
    return { key: new TextEncoder().encode(config.jwtSecret), algorithms: ['HS256'] };
  }
  return { key: createRemoteJWKSet(new URL(config.jwksUrl)), algorithms: ASYMMETRIC_ALGORITHMS };
}

/**
 * Verifies Supabase access tokens: HS256 with the shared secret when `SUPABASE_JWT_SECRET` is set,
 * otherwise asymmetric signatures against the project's JWKS (cached and refreshed by `jose`).
 */
export function createTokenVerifier(
  config: Pick<Config, 'jwksUrl' | 'jwtSecret' | 'jwtIssuer'>,
): TokenVerifier {
  const { key, algorithms } = keySource(config);
  return {
    async verify(token) {
      try {
        const { payload } = await jwtVerify(token, key as JWTVerifyGetKey, {
          issuer: config.jwtIssuer,
          audience: 'authenticated',
          algorithms,
        });
        const claims = claimsSchema.safeParse(payload);
        if (!claims.success) return null;
        return { id: claims.data.sub, email: claims.data.email ?? null };
      } catch (error) {
        if (error instanceof errors.JOSEError) return null;
        throw error;
      }
    },
  };
}
