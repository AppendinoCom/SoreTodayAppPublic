import { createServer, type Server } from 'node:http';
import type { AddressInfo } from 'node:net';
import { exportJWK, generateKeyPair, SignJWT } from 'jose';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { signTestToken, TEST_ISSUER, TEST_JWT_SECRET } from '../../testing/tokens.js';
import { createTokenVerifier } from './token-verifier.js';

type PrivateKey = Awaited<ReturnType<typeof generateKeyPair>>['privateKey'];
const USER_ID = '11111111-1111-4111-8111-111111111111';

describe('HS256 (shared secret)', () => {
  const verifier = createTokenVerifier({
    jwtSecret: TEST_JWT_SECRET,
    jwtIssuer: TEST_ISSUER,
    jwksUrl: 'http://127.0.0.1:1/unused',
  });

  it('accepts a valid token', async () => {
    expect(await verifier.verify(await signTestToken())).toEqual({
      id: USER_ID,
      email: 'test@example.com',
    });
  });

  it('accepts a token without email', async () => {
    const user = await verifier.verify(await signTestToken({ email: undefined }));
    expect(user).toEqual({ id: USER_ID, email: null });
  });

  it.each([
    ['expired', () => signTestToken({}, { expiresIn: '-1m' })],
    [
      'signed with another secret',
      () => signTestToken({}, { secret: 'another-secret-0123456789abcdef' }),
    ],
    ['from another issuer', () => signTestToken({}, { issuer: 'https://evil.example/auth/v1' })],
    ['for another audience', () => signTestToken({ aud: 'other' })],
    ['for the anon role', () => signTestToken({ role: 'anon' })],
    ['without a valid subject', () => signTestToken({ sub: 'not-a-uuid' })],
  ])('rejects a token that is %s', async (_name, make) => {
    expect(await verifier.verify(await make())).toBeNull();
  });

  it('rejects garbage', async () => {
    expect(await verifier.verify('not.a.jwt')).toBeNull();
    expect(await verifier.verify('')).toBeNull();
  });

  it('rejects an unsigned (alg none) token', async () => {
    const encode = (value: object) => Buffer.from(JSON.stringify(value)).toString('base64url');
    const token = `${encode({ alg: 'none' })}.${encode({ sub: USER_ID, role: 'authenticated' })}.`;
    expect(await verifier.verify(token)).toBeNull();
  });
});

describe('ES256 (JWKS)', () => {
  let server: Server;
  let verifier: ReturnType<typeof createTokenVerifier>;
  let privateKey: PrivateKey;

  beforeAll(async () => {
    const pair = await generateKeyPair('ES256');
    privateKey = pair.privateKey;
    const jwk = { ...(await exportJWK(pair.publicKey)), kid: 'test-key', alg: 'ES256', use: 'sig' };
    server = createServer((_req, res) => {
      res.setHeader('content-type', 'application/json');
      res.end(JSON.stringify({ keys: [jwk] }));
    });
    await new Promise<void>((resolve) => server.listen(0, '127.0.0.1', resolve));
    const { port } = server.address() as AddressInfo;
    verifier = createTokenVerifier({
      jwtSecret: undefined,
      jwtIssuer: TEST_ISSUER,
      jwksUrl: `http://127.0.0.1:${port}/jwks.json`,
    });
  });

  afterAll(() => new Promise<void>((resolve) => server.close(() => resolve())));

  const sign = (key: PrivateKey) =>
    new SignJWT({ sub: USER_ID, role: 'authenticated', email: 'jwks@example.com' })
      .setProtectedHeader({ alg: 'ES256', kid: 'test-key' })
      .setIssuer(TEST_ISSUER)
      .setAudience('authenticated')
      .setExpirationTime('1h')
      .sign(key);

  it('accepts a token signed by a key from the JWKS', async () => {
    expect(await verifier.verify(await sign(privateKey))).toEqual({
      id: USER_ID,
      email: 'jwks@example.com',
    });
  });

  it('rejects a token signed by an unknown key', async () => {
    const other = await generateKeyPair('ES256');
    expect(await verifier.verify(await sign(other.privateKey))).toBeNull();
  });

  it('rejects an HS256 token (algorithm confusion)', async () => {
    expect(await verifier.verify(await signTestToken())).toBeNull();
  });
});
