import { sql } from 'kysely';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { COACHING_TABLES } from '../coaching/coaching.repository.invites.js';
import { ACCOUNT_TABLES } from './account.repository.js';

let api: TestApi;
const coaching = coachingClient(() => api);

// No service-role key, as on a server that may not delete auth users: nothing goes by cascade.
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-25T08:00:00Z') });
});
afterAll(() => api.close());

/** The columns of the app's tables that name an account. */
async function accountColumns(): Promise<{ table: string; column: string }[]> {
  const { rows } = await sql<{ table: string; column: string }>`
    select c.relname as "table", a.attname as "column"
    from pg_constraint k
    join pg_class c on c.oid = k.conrelid and c.relnamespace = 'app'::regnamespace
    join pg_attribute a on a.attrelid = k.conrelid and a.attnum = any (k.conkey)
    where k.contype = 'f' and k.confrelid = 'auth.users'::regclass`.execute(api.db);
  return rows;
}

/** Where rows of the account are left, seen past row-level security. */
async function leftOf(userId: string): Promise<string[]> {
  const left: string[] = [];
  for (const { table, column } of await accountColumns()) {
    const { rows } = await sql<{ n: number }>`
      select count(*)::int as n from ${sql.table(`app.${table}`)}
      where ${sql.ref(column)} = ${userId}`.execute(api.db);
    if ((rows[0]?.n ?? 0) > 0) left.push(`${table}.${column}`);
  }
  return left.sort();
}

async function made(userId: string, url: string, body: object) {
  const response = await api.call(userId, 'POST', url, body);
  expect(response.statusCode, response.body).toBe(201);
  return response.json() as Record<string, unknown>;
}

/** Shares a program of the lifter; the path anyone reads it at. */
async function share(userId: string): Promise<string> {
  const document = { id: 'p1', name: 'Block', days: [{ id: 'd1', name: 'Day 1', slots: [] }] };
  await made(userId, '/v1/programs', { document });
  const { slug } = await made(userId, '/v1/shares', { source: { program_id: 'p1' } });
  return `/v1/public/shares/${String(slug)}`;
}

describe('DELETE /v1/account', () => {
  it('names every table that hangs on an account', async () => {
    const tables = new Set((await accountColumns()).map(({ table }) => table));
    expect([...tables].sort()).toEqual(
      // Apple's token goes in apple-sign-in.service.ts, once it is revoked.
      [...ACCOUNT_TABLES, ...COACHING_TABLES, 'apple_sign_in_tokens'].sort(),
    );
  });

  it('deletes shared links and coach notes itself, and says the sign-in stays', async () => {
    const { coach, client } = await coaching.linkedPair();
    const link = await share(coach);
    expect((await api.anonymous('GET', link)).statusCode).toBe(200);
    await made(coach, `/v1/coach/clients/${client}/notes`, { body: 'Bad left knee' });
    expect(await leftOf(coach)).toEqual(
      expect.arrayContaining(['coach_client_notes.coach_user_id', 'plan_shares.user_id']),
    );

    const response = await api.call(coach, 'DELETE', '/v1/account');
    expect(response.statusCode, response.body).toBe(200);
    expect(response.json()).toMatchObject({ auth_user: 'not_configured' });
    expect(await leftOf(coach)).toEqual([]);
    expect((await api.anonymous('GET', link)).statusCode).toBe(404);
  });

  it('takes the notes a coach kept about the client who leaves', async () => {
    const { coach, client } = await coaching.linkedPair();
    await made(coach, `/v1/coach/clients/${client}/notes`, { body: 'Bad left knee' });
    expect((await api.call(client, 'DELETE', '/v1/account')).statusCode).toBe(200);
    expect(await leftOf(client)).toEqual([]);
    expect(await leftOf(coach)).not.toContain('coach_client_notes.coach_user_id');
  });
});
