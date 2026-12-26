import Fastify, { type FastifyInstance } from 'fastify';
import { sql } from 'kysely';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { createDatabase, type Database } from '../db/database.js';
import { createUserScope } from '../db/user-scope.js';
import { startLocalPostgres, type LocalPostgres } from '../testing/postgres-harness.js';
import { authPlugin, currentUser } from './auth.js';

const COACH = '11111111-1111-4111-8111-111111111111';
const CLIENT = '22222222-2222-4222-8222-222222222222';
const OTHER = '33333333-3333-4333-8333-333333333333';

let postgres: LocalPostgres;
let db: Database;
let app: FastifyInstance;

/** The claims the database sees in the request's own transaction. */
async function claimsOf(bearer: string, client?: string): Promise<Record<string, unknown>> {
  const response = await app.inject({
    method: 'GET',
    url: '/v1/workouts',
    headers: {
      authorization: `Bearer ${bearer}`,
      ...(client === undefined ? {} : { 'x-soretoday-client': client }),
    },
  });
  expect(response.statusCode, response.body).toBe(200);
  return response.json();
}

beforeAll(async () => {
  postgres = await startLocalPostgres();
  db = createDatabase(postgres.url, { mode: 'default' }, 1);
  const scope = createUserScope(db);
  app = Fastify();
  await app.register(authPlugin, {
    // A session token is the lifter's id; every coach/client pair is linked.
    verifier: { verify: (token) => Promise.resolve({ id: token, email: null }) },
    // An API key `stk_<lifter id>` belongs to that lifter, with the read scope.
    apiKeys: {
      verify: (key) =>
        Promise.resolve({ userId: key.slice('stk_'.length), keyId: key, scopes: ['read'] }),
    },
    connectedApps: { verify: () => Promise.resolve(null) },
    clientAccess: {
      isActiveCoachOf: () => Promise.resolve(true),
      isManagedByCoach: () => Promise.resolve(false),
    },
    rateLimit: { perKeyPerMinute: 1000, perUserPerMinute: 1000 },
  });
  app.get('/v1/workouts', { onRequest: [app.auth('read')] }, (request) =>
    scope(currentUser(request).id, async (trx) => {
      const { rows } = await sql<{
        claims: string;
      }>`select current_setting('request.jwt.claims', true) as claims`.execute(trx);
      return JSON.parse(rows[0]?.claims ?? '{}') as Record<string, unknown>;
    }),
  );
});

afterAll(async () => {
  await app.close();
  await db.destroy();
  await postgres.stop();
});

describe('the signed-in actor in the database claims', () => {
  it('keeps the coach as sub and names the client in act_as when the coach acts for one', async () => {
    expect(await claimsOf(COACH, CLIENT)).toEqual({
      sub: COACH,
      role: 'authenticated',
      act_as: CLIENT,
    });
  });

  it('does the same when the coach signs in with an API key (MCP)', async () => {
    expect(await claimsOf(`stk_${COACH}`, CLIENT)).toEqual({
      sub: COACH,
      role: 'authenticated',
      act_as: CLIENT,
    });
  });

  it('carries no act_as for a lifter’s own data, nor from an earlier request', async () => {
    await claimsOf(COACH, CLIENT);
    expect(await claimsOf(OTHER)).toEqual({ sub: OTHER, role: 'authenticated' });
    expect(await claimsOf(COACH)).toEqual({ sub: COACH, role: 'authenticated' });
    await claimsOf(`stk_${COACH}`, CLIENT);
    expect(await claimsOf(`stk_${OTHER}`)).toEqual({ sub: OTHER, role: 'authenticated' });
  });
});
