import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import {
  CAPABILITY_NAMES,
  createOpenCapabilities,
  type CapabilityName,
  type CapabilityProvider,
} from './capabilities.js';

/** Like `open`, but withholds whatever the test puts in `withheld`. */
const withheld = new Set<CapabilityName>();
const withholding: CapabilityProvider = {
  mode: 'open',
  of: async () =>
    CAPABILITY_NAMES.map((name) =>
      withheld.has(name)
        ? { name, granted: false, source: null, until: null }
        : { name, granted: true, source: 'instance', until: null },
    ),
};

let open: TestApi;
let locked: TestApi;
const coaching = coachingClient(() => locked);

beforeAll(async () => {
  open = await startTestApi();
  locked = await startTestApi({ dependencies: { capabilities: withholding } });
});
afterAll(async () => {
  await open.close();
  await locked.close();
});
beforeEach(() => withheld.clear());

function expectRequired(
  response: { statusCode: number; json(): unknown; body: string },
  name: string,
) {
  expect(response.statusCode, response.body).toBe(403);
  expect(response.json()).toMatchObject({ code: 'capability_required', capability: name });
}

async function makeKey(api: TestApi, user: string, scopes: string[] = ['read']): Promise<string> {
  const made = await api.call(user, 'POST', '/v1/api-keys', { name: 'test', scopes });
  expect(made.statusCode, made.body).toBe(201);
  return (made.json() as { key: string }).key;
}

describe('capabilities in the open mode', () => {
  it('grants every account all of them, from the instance', async () => {
    expect(createOpenCapabilities().mode).toBe('open');
    const user = await open.newUser();
    const response = await open.call(user, 'GET', '/v1/account/capabilities');
    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual({
      mode: 'open',
      capabilities: CAPABILITY_NAMES.map((name) => ({
        name,
        granted: true,
        source: 'instance',
        until: null,
      })),
    });
    const key = await makeKey(open, user);
    expect((await open.withKey(key, 'GET', '/v1/account/capabilities')).statusCode).toBe(200);
    expect((await open.withKey(key, 'GET', '/v1/workouts')).statusCode).toBe(200);
  });
});

describe('a withheld capability', () => {
  it('sync: locks the data and the sync, never the list, the export or deleting the account', async () => {
    const user = await locked.newUser();
    withheld.add('sync');
    expectRequired(await locked.call(user, 'GET', '/v1/workouts'), 'sync');
    expectRequired(await locked.call(user, 'POST', '/v1/workouts', {}), 'sync');
    expectRequired(await locked.call(user, 'GET', '/v1/sync/pull?cursor=0'), 'sync');
    expectRequired(await locked.call(user, 'POST', '/v1/sync/push', { rows: {} }), 'sync');
    expectRequired(await locked.call(user, 'GET', '/v1/settings'), 'sync');
    const list = await locked.call(user, 'GET', '/v1/account/capabilities');
    expect(list.statusCode).toBe(200);
    expect(
      (list.json() as { capabilities: { name: string; granted: boolean }[] }).capabilities,
    ).toContainEqual(expect.objectContaining({ name: 'sync', granted: false, source: null }));
    expect((await locked.call(user, 'GET', '/v1/backup')).statusCode).toBe(200);
    expect((await locked.call(user, 'DELETE', '/v1/account')).statusCode).toBe(200);
  });

  it('api: no new keys and no calls with a key, while the keys can still be listed and revoked', async () => {
    const user = await locked.newUser();
    const key = await makeKey(locked, user);
    withheld.add('api');
    expectRequired(await locked.call(user, 'POST', '/v1/api-keys', { name: 'x' }), 'api');
    expectRequired(await locked.withKey(key, 'GET', '/v1/workouts'), 'api');
    expectRequired(await locked.withKey(key, 'GET', '/v1/coach/profile'), 'api');
    // The session itself is not an API key: the app and the web go on working.
    expect((await locked.call(user, 'GET', '/v1/workouts')).statusCode).toBe(200);
    expect((await locked.withKey(key, 'GET', '/v1/account/capabilities')).statusCode).toBe(200);
    const keys = await locked.call(user, 'GET', '/v1/api-keys');
    expect(keys.statusCode).toBe(200);
    const [listed] = (keys.json() as { api_keys: { id: string }[] }).api_keys;
    expect((await locked.call(user, 'DELETE', `/v1/api-keys/${listed?.id}`)).statusCode).toBe(204);
  });

  it('coach: no client management and no acting for a client, while either side may still end the link', async () => {
    const { coach, client, relationship } = await coaching.linkedPair();
    withheld.add('coach');
    expectRequired(await locked.call(coach, 'POST', '/v1/coach/invites', {}), 'coach');
    expectRequired(await locked.call(coach, 'GET', '/v1/coach/invites'), 'coach');
    const member = await locked.newUser();
    const { member_id } = await coaching.profileOf(member);
    expectRequired(
      await locked.call(coach, 'POST', '/v1/coach/relationships/request', { member_id }),
      'coach',
    );
    expectRequired(await coaching.as(coach, 'GET', '/v1/workouts', undefined, client), 'coach');
    // The coach's own data and the client's side are not coaching.
    expect((await locked.call(coach, 'GET', '/v1/workouts')).statusCode).toBe(200);
    expect((await locked.call(client, 'GET', '/v1/coach/relationships')).statusCode).toBe(200);
    const ended = await locked.call(coach, 'DELETE', `/v1/coach/relationships/${relationship.id}`);
    expect(ended.statusCode, ended.body).toBe(204);
  });

  it('coach_api: no key works with clients, while the coach goes on in the app and the web', async () => {
    const { coach, client } = await coaching.linkedPair();
    const key = await makeKey(locked, coach, ['read', 'write']);
    const withKey = (url: string, headers = {}) =>
      locked.app.inject({ url, headers: { authorization: `Bearer ${key}`, ...headers } });
    const forClient = { 'x-soretoday-client': client };
    expect((await withKey('/v1/workouts', forClient)).statusCode).toBe(200);
    withheld.add('coach_api');
    expectRequired(await withKey('/v1/workouts', forClient), 'coach_api');
    expectRequired(await withKey('/v1/coach/invites'), 'coach_api');
    expect((await withKey('/v1/workouts')).statusCode).toBe(200);
    const read = await coaching.as(coach, 'GET', '/v1/workouts', undefined, client);
    expect(read.statusCode, read.body).toBe(200);
    expect((await locked.call(coach, 'POST', '/v1/coach/invites', {})).statusCode).toBe(201);
  });
});
