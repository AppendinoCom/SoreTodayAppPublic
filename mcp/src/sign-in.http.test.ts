import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import type { FetchLike } from './api-client.js';
import { createMcpHttp, type McpHttp } from './http-handler.js';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';
import { allow, AppMemory, MCP_URL, networkOf, openTransport } from './testing/signing-in-app.js';

const HOUR = 3_600_000;
const urls = {
  apiUrl: 'http://api.internal',
  publicUrl: MCP_URL,
  issuer: 'https://api.soretoday.test/',
  webUrl: 'https://app.soretoday.test/',
};

let under: ApiUnderTest;
let mcp: McpHttp;
let network: ReturnType<typeof networkOf>;
let at = Date.parse('2026-12-24T08:00:00Z');

beforeAll(async () => {
  under = await startApiUnderTest({ now: () => new Date(at) });
  mcp = createMcpHttp({ ...urls, fetch: under.fetch, nowMs: () => at });
  network = networkOf(under, mcp);
});
afterAll(async () => {
  await mcp.close();
  await under.api.close();
});

/** Goes the whole way of an assistant that was only given the address of the server. */
async function signIn(scopes = ['read', 'write']) {
  const userId = await under.api.newUser();
  const memory = new AppMemory();
  const first = openTransport(network, memory);
  await expect(first.client.connect(first.transport)).rejects.toThrow();
  if (memory.sentTo === null) throw new Error('The app was not sent to sign in');
  await first.transport.finishAuth(await allow(under, userId, memory.sentTo, scopes));
  const { client, transport } = openTransport(network, memory);
  await client.connect(transport);
  return { userId, memory, client };
}

const post = (headers: Record<string, string> = {}, server: McpHttp = mcp) =>
  server.fetch(new Request(MCP_URL, { method: 'POST', body: '{}', headers }));

describe('connecting an assistant by signing in', () => {
  it('needs only the address: the app finds the sign-in, and the tools work after it', async () => {
    const { userId, memory, client } = await signIn();
    expect(memory.sentTo?.origin).toBe('https://app.soretoday.test');
    expect(memory.sentTo?.pathname).toBe('/authorize');
    expect(memory.sentTo?.searchParams.get('scope')).toBe('read write');

    const started = await client.callTool({ name: 'start_workout', arguments: { name: 'Push' } });
    expect(started.isError, JSON.stringify(started.content)).toBeFalsy();
    const workouts = await under.api.call(userId, 'GET', '/v1/workouts');
    expect(workouts.json()).toMatchObject({ workouts: [{ name: 'Push' }] });
    await client.close();
  });

  it('renews the token by itself when it runs out', async () => {
    const { memory, client } = await signIn();
    const before = memory.tokens()?.access_token;
    at += 2 * HOUR;
    const listed = await client.callTool({ name: 'list_workouts', arguments: {} });
    expect(listed.isError).toBeFalsy();
    expect(memory.tokens()?.access_token).not.toBe(before);
    await client.close();
  });

  it('only reads when the person allowed no more', async () => {
    const { client } = await signIn(['read']);
    expect((await client.callTool({ name: 'list_workouts', arguments: {} })).isError).toBeFalsy();
    const refused = await client.callTool({ name: 'start_workout', arguments: {} });
    expect(refused.isError).toBe(true);
    expect(JSON.stringify(refused.content)).toContain('may only read');
    await client.close();
  });

  it('asks to sign in again once the person disconnected the app', async () => {
    const { userId, memory, client } = await signIn();
    const listed = await under.api.call(userId, 'GET', '/v1/oauth/connections');
    const [connection] = (listed.json() as { connections: { id: string }[] }).connections;
    await under.api.call(userId, 'DELETE', `/v1/oauth/connections/${connection?.id ?? ''}`);
    at += 2 * 60_000;
    memory.sentTo = null;
    await expect(client.callTool({ name: 'list_workouts', arguments: {} })).rejects.toThrow();
    expect(memory.sentTo).not.toBeNull();
  });
});

describe('what the server says about itself', () => {
  it('points to the sign-in when there is no token or a bad one', async () => {
    const none = await post();
    expect(none.status).toBe(401);
    const said = none.headers.get('www-authenticate') ?? '';
    expect(said).toContain(
      'resource_metadata="https://mcp.soretoday.test/.well-known/oauth-protected-resource/mcp"',
    );
    expect(said).not.toContain('invalid_token');

    const bad = await post({ authorization: `Bearer sta_${'0'.repeat(12)}_${'x'.repeat(43)}` });
    expect(bad.status).toBe(401);
    expect(bad.headers.get('www-authenticate')).toContain('error="invalid_token"');
  });

  it('publishes its metadata at both places apps look', async () => {
    for (const path of ['', '/mcp']) {
      const answer = await mcp.fetch(
        new Request(`https://mcp.soretoday.test/.well-known/oauth-protected-resource${path}`),
      );
      expect(await answer.json()).toMatchObject({
        resource: MCP_URL,
        authorization_servers: ['https://api.soretoday.test'],
      });
    }
  });

  it('sends a person with a browser to the instructions', async () => {
    const answer = await mcp.fetch(new Request(MCP_URL, { headers: { accept: 'text/html' } }));
    expect(answer.status).toBe(302);
    expect(answer.headers.get('location')).toBe('https://app.soretoday.test/connect');
  });

  it('refuses a token that was given for another server', async () => {
    const { memory } = await signIn();
    const other = createMcpHttp({
      ...urls,
      publicUrl: 'https://mcp.elsewhere.test/mcp',
      fetch: under.fetch,
    });
    const token = memory.tokens()?.access_token ?? '';
    expect((await post({ authorization: `Bearer ${token}` }, other)).status).toBe(401);
    await other.close();
  });

  it('says that a token of a narrower access is not for this server', async () => {
    const narrow = createMcpHttp({
      ...urls,
      fetch: async () => Response.json({ code: 'insufficient_scope' }, { status: 403 }),
    });
    const headers = { authorization: `Bearer stpa_${'0'.repeat(12)}_${'x'.repeat(43)}` };
    const answer = await post(headers, narrow);
    expect(answer.status).toBe(403);
    expect(answer.headers.get('www-authenticate')).toContain('error="insufficient_scope"');
    await narrow.close();
  });

  it('does not make an app sign in again when the API is only busy or away', async () => {
    const answering = (fetch: FetchLike) => createMcpHttp({ ...urls, fetch });
    const headers = { authorization: `Bearer sta_${'0'.repeat(12)}_${'x'.repeat(43)}` };
    const busy = answering(async () => Response.json({}, { status: 429 }));
    expect((await post(headers, busy)).status).toBe(429);
    const away = answering(() => Promise.reject(new Error('no route')));
    expect((await post(headers, away)).status).toBe(503);
  });
});
