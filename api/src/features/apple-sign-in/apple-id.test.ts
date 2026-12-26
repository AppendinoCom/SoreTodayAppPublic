import { generateKeyPairSync } from 'node:crypto';
import { createLocalJWKSet, exportJWK, jwtVerify } from 'jose';
import { describe, expect, it } from 'vitest';
import { AppleRefusedError, AppleUnavailableError, createAppleId } from './apple-id.js';

const APP = 'com.soretoday.app';
const pair = generateKeyPairSync('ec', { namedCurve: 'P-256' });
const pem = pair.privateKey.export({ format: 'pem', type: 'pkcs8' }).toString();
const key = { teamId: 'TEAM123456', keyId: 'KEY1234567', privateKey: pem };
const now = () => new Date('2026-12-25T10:00:00.000Z');

interface Call {
  url: string;
  form: URLSearchParams;
}

/** Apple with one answer to everything, and what it was asked. */
function apple(answer: () => Response, signingKey = key) {
  const calls: Call[] = [];
  const fetchImpl: typeof fetch = async (input, init) => {
    calls.push({ url: String(input), form: new URLSearchParams(String(init?.body)) });
    return answer();
  };
  return { calls, id: createAppleId(signingKey, { now, fetchImpl }) };
}

const json = (status: number, body: unknown) => () =>
  new Response(JSON.stringify(body), { status });

describe('Sign in with Apple at Apple', () => {
  it('exchanges a code with a secret signed for the app', async () => {
    const { calls, id } = apple(json(200, { refresh_token: 'r-1', id_token: 'x' }));
    expect(await id.exchangeCode('code-1', APP)).toBe('r-1');
    expect(calls[0]?.url).toBe('https://appleid.apple.com/auth/token');
    const form = Object.fromEntries(calls[0]?.form ?? []);
    expect(form).toMatchObject({
      client_id: APP,
      grant_type: 'authorization_code',
      code: 'code-1',
    });
    const jwks = createLocalJWKSet({
      keys: [{ ...(await exportJWK(pair.publicKey)), kid: key.keyId }],
    });
    const { payload } = await jwtVerify(form['client_secret'] ?? '', jwks, {
      ...{ issuer: key.teamId, subject: APP, audience: 'https://appleid.apple.com' },
      ...{ algorithms: ['ES256'], currentDate: now() },
    });
    expect((payload.exp ?? 0) - (payload.iat ?? 0)).toBe(300);
  });

  it('takes a key whose line breaks came as \\n, as environments carry them', async () => {
    const flat = { ...key, privateKey: pem.replace(/\n/g, '\\n') };
    const { id } = apple(json(200, { refresh_token: 'r-1' }), flat);
    expect(await id.exchangeCode('code-1', APP)).toBe('r-1');
  });

  it('revokes the token for the app it was given to', async () => {
    const { calls, id } = apple(() => new Response(null, { status: 200 }));
    await id.revoke('r-1', APP);
    expect(calls[0]?.url).toBe('https://appleid.apple.com/auth/revoke');
    expect(Object.fromEntries(calls[0]?.form ?? [])).toMatchObject({
      client_id: APP,
      token: 'r-1',
      token_type_hint: 'refresh_token',
    });
  });

  it('tells a refused code from an Apple that does not answer or a wrong key', async () => {
    const used = apple(json(400, { error: 'invalid_grant' })).id;
    await expect(used.exchangeCode('used', APP)).rejects.toThrow(AppleRefusedError);
    const offline = apple(() => {
      throw new TypeError('fetch failed');
    }).id;
    const unavailable = [
      apple(json(400, { error: 'invalid_client' })).id,
      apple(json(503, {})).id,
      apple(json(200, { id_token: 'x' })).id,
      apple(json(200, {}), { ...key, privateKey: 'not a key' }).id,
      offline,
    ];
    for (const id of unavailable)
      await expect(id.exchangeCode('c', APP)).rejects.toThrow(AppleUnavailableError);
    await expect(offline.revoke('r', APP)).rejects.toThrow(AppleUnavailableError);
  });
});
