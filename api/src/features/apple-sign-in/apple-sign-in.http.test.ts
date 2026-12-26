import { sql } from 'kysely';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { AppleRefusedError, AppleUnavailableError, type AppleId } from './apple-id.js';

const APP = 'com.soretoday.app';
const PATH = '/v1/account/apple-sign-in';

/** Apple: takes any code but `used`, and answers nothing while it is down. */
const revoked: string[] = [];
let isDown = false;
const apple: AppleId = {
  exchangeCode: async (code) => {
    if (isDown) throw new AppleUnavailableError('down');
    if (code === 'used') throw new AppleRefusedError('400 invalid_grant');
    return `token-of-${code}`;
  },
  revoke: async (token, clientId) => {
    if (isDown) throw new AppleUnavailableError('down');
    revoked.push(`${clientId} ${token}`);
  },
};

let api: TestApi;
let withoutKey: TestApi;
const log: string[] = [];
beforeAll(async () => {
  [api, withoutKey] = await Promise.all([
    startTestApi({
      config: { logLevel: 'warn' },
      dependencies: { appleId: apple, logStream: { write: (line) => log.push(line) } },
    }),
    startTestApi(),
  ]);
});
afterAll(() => Promise.all([api.close(), withoutKey.close()]));
beforeEach(() => {
  revoked.length = 0;
  log.length = 0;
  isDown = false;
});

const handOver = (userId: string, code: string, client_id = APP) =>
  api.call(userId, 'POST', PATH, { code, client_id });

async function kept(userId: string): Promise<unknown[]> {
  const { rows } = await sql`
    select refresh_token, client_id from app.apple_sign_in_tokens
    where user_id = ${userId}`.execute(api.db);
  return rows;
}

describe('Sign in with Apple of an account', () => {
  it('is revoked at Apple when the account is deleted, by its newest token', async () => {
    const user = await api.newUser();
    expect((await handOver(user, 'one')).statusCode).toBe(204);
    expect((await handOver(user, 'two')).statusCode).toBe(204);
    expect(await kept(user)).toEqual([{ refresh_token: 'token-of-two', client_id: APP }]);

    expect((await api.call(user, 'DELETE', '/v1/account')).statusCode).toBe(200);
    expect(revoked).toEqual([`${APP} token-of-two`]);
    expect(await kept(user)).toEqual([]);
  });

  it('does not stop the deletion when Apple does not answer, and the log has no token', async () => {
    const user = await api.newUser();
    await handOver(user, 'one');
    isDown = true;
    expect((await api.call(user, 'DELETE', '/v1/account')).statusCode).toBe(200);
    expect(await kept(user)).toEqual([]);
    expect(log.join('')).toContain('token not revoked');
    expect(log.join('')).not.toContain('token-of-one');
  });

  it('leaves an account without one alone', async () => {
    const user = await api.newUser();
    expect((await api.call(user, 'DELETE', '/v1/account')).statusCode).toBe(200);
    expect(revoked).toEqual([]);
  });

  it('says why a code was not taken, and keeps nothing', async () => {
    const user = await api.newUser();
    const refused = await handOver(user, 'used');
    expect([refused.statusCode, refused.json().code]).toEqual([400, 'apple_code_refused']);
    const foreign = await handOver(user, 'one', 'com.example.other');
    expect([foreign.statusCode, foreign.json().code]).toEqual([400, 'apple_client_unknown']);
    isDown = true;
    const down = await handOver(user, 'one');
    expect([down.statusCode, down.json().code]).toEqual([502, 'apple_unavailable']);
    expect(await kept(user)).toEqual([]);
  });

  it('needs a signed-in lifter, and a server with a key', async () => {
    expect((await api.anonymous('POST', PATH)).statusCode).toBe(401);
    const user = await withoutKey.newUser();
    const none = await withoutKey.call(user, 'POST', PATH, { code: 'one', client_id: APP });
    expect([none.statusCode, none.json().code]).toEqual([503, 'apple_sign_in_unavailable']);
    expect((await withoutKey.call(user, 'DELETE', '/v1/account')).statusCode).toBe(200);
  });

  it('keeps the token from the lifter, too', async () => {
    const user = await api.newUser();
    await handOver(user, 'one');
    const asLifter = api.db.transaction().execute(async (trx) => {
      await sql`set local role authenticated`.execute(trx);
      return sql`select * from app.apple_sign_in_tokens`.execute(trx);
    });
    await expect(asLifter).rejects.toThrow(/permission denied/);
  });
});
