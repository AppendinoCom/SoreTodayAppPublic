import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';

let api: TestApi;
let clockMs = 0;
beforeAll(async () => {
  api = await startTestApi({
    now: tickingClock(),
    config: {
      rateLimit: { perKeyPerMinute: 5, perUserPerMinute: 1000, publicPerMinute: 1000 },
      apiKeys: { maxPerUser: 3 },
    },
    dependencies: { nowMs: () => clockMs },
  });
});
afterAll(() => api.close());

async function makeKey(user: string, scopes: string[]) {
  const response = await api.call(user, 'POST', '/v1/api-keys', { name: `key ${scopes}`, scopes });
  expect(response.statusCode).toBe(201);
  return response.json() as { id: string; key: string; prefix: string; scopes: string[] };
}

describe('API keys', () => {
  it('are made with a session, shown once, listed without the key and revoked', async () => {
    const user = await api.newUser();
    const made = await makeKey(user, ['write']);
    expect(made.key.startsWith(`${made.prefix}_`)).toBe(true);
    expect(made.scopes).toEqual(['read', 'write']);
    const { api_keys } = (await api.call(user, 'GET', '/v1/api-keys')).json();
    expect(api_keys).toHaveLength(1);
    expect(JSON.stringify(api_keys)).not.toContain(made.key);
    expect((await api.withKey(made.key, 'GET', '/v1/workouts')).statusCode).toBe(200);
    const listed = (await api.call(user, 'GET', '/v1/api-keys')).json().api_keys[0];
    expect(listed.last_used_at).not.toBeNull();
    expect((await api.call(user, 'DELETE', `/v1/api-keys/${made.id}`)).statusCode).toBe(204);
    expect((await api.call(user, 'DELETE', `/v1/api-keys/${made.id}`)).statusCode).toBe(404);
    const revoked = await api.withKey(made.key, 'GET', '/v1/workouts');
    expect(revoked.statusCode).toBe(401);
    expect(revoked.json().code).toBe('invalid_api_key');
  });

  it('read but do not write with a read key, and never manage keys or the account', async () => {
    const user = await api.newUser();
    const { key } = await makeKey(user, ['read']);
    expect((await api.withKey(key, 'GET', '/v1/routines')).statusCode).toBe(200);
    const write = await api.withKey(key, 'POST', '/v1/workouts', {});
    expect(write.statusCode).toBe(403);
    expect(write.json().code).toBe('insufficient_scope');
    const keys = await api.withKey(key, 'POST', '/v1/api-keys', { name: 'x' });
    expect(keys.json().code).toBe('session_required');
    expect((await api.withKey(key, 'DELETE', '/v1/account')).statusCode).toBe(403);
    expect((await api.withKey(key, 'POST', '/v1/sync/push', { rows: {} })).statusCode).toBe(403);
  });

  it("act as their owner only, under the owner's row-level security", async () => {
    const owner = await api.newUser();
    const other = await api.newUser();
    await api.call(other, 'POST', '/v1/workouts', { id: 'others' });
    const { key } = await makeKey(owner, ['write']);
    expect((await api.withKey(key, 'GET', '/v1/workouts/others')).statusCode).toBe(404);
    const mine = await api.withKey(key, 'POST', '/v1/workouts', { id: 'mine' });
    expect(mine.statusCode).toBe(201);
    expect((await api.call(other, 'GET', '/v1/workouts/mine')).statusCode).toBe(404);
    expect((await api.call(owner, 'GET', '/v1/workouts/mine')).statusCode).toBe(200);
  });

  it('refuse made-up and malformed keys', async () => {
    const fake = `stk_000000000000_${'A'.repeat(43)}`;
    expect((await api.withKey(fake, 'GET', '/v1/workouts')).json().code).toBe('invalid_api_key');
    expect((await api.withKey('stk_short', 'GET', '/v1/workouts')).statusCode).toBe(401);
  });

  it('are limited in number and in requests per minute', async () => {
    const user = await api.newUser();
    const { key } = await makeKey(user, ['read']);
    await makeKey(user, ['read']);
    await makeKey(user, ['read']);
    const fourth = await api.call(user, 'POST', '/v1/api-keys', { name: 'four' });
    expect(fourth.json().code).toBe('too_many_api_keys');
    clockMs = 120_000;
    for (let i = 0; i < 5; i++)
      expect((await api.withKey(key, 'GET', '/v1/routines')).statusCode).toBe(200);
    const limited = await api.withKey(key, 'GET', '/v1/routines');
    expect(limited.statusCode).toBe(429);
    expect(limited.headers['retry-after']).toBe('60');
    clockMs = 180_000;
    expect((await api.withKey(key, 'GET', '/v1/routines')).statusCode).toBe(200);
  });
});
