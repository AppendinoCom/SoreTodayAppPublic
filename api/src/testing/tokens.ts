import { SignJWT, type JWTPayload } from 'jose';

export const TEST_JWT_SECRET = 'test-jwt-secret-0123456789abcdef';
export const TEST_ISSUER = 'http://127.0.0.1:54321/auth/v1';

/** Signs a Supabase-shaped access token with HS256; `claims` override the defaults (set a key to `undefined` to drop it). */
export async function signTestToken(
  claims: JWTPayload & { role?: string } = {},
  options: { secret?: string; expiresIn?: string; issuer?: string } = {},
): Promise<string> {
  const payload: JWTPayload = {
    sub: '11111111-1111-4111-8111-111111111111',
    role: 'authenticated',
    aud: 'authenticated',
    email: 'test@example.com',
    ...claims,
  };
  return new SignJWT(payload)
    .setProtectedHeader({ alg: 'HS256' })
    .setIssuedAt()
    .setIssuer(options.issuer ?? TEST_ISSUER)
    .setExpirationTime(options.expiresIn ?? '1h')
    .sign(new TextEncoder().encode(options.secret ?? TEST_JWT_SECRET));
}
