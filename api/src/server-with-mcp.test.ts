import { request as httpRequest } from 'node:http';
import type { AddressInfo } from 'node:net';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { buildServer, mcpRequests } from './server-with-mcp.js';
import { startTestApi, type TestApi } from './testing/http-harness.js';
import { createTestConfig } from './testing/test-config.js';

const API = 'api.soretoday.test';
const MCP = 'mcp.soretoday.test';
const instance = { ...createTestConfig().instance, mcpUrl: `https://${MCP}/mcp` };

interface Answer {
  status: number;
  headers: Record<string, string | string[] | undefined>;
  body: string;
}

/** A real HTTP request to the listening server; `fetch` would not send another Host. */
function send(
  api: TestApi,
  host: string,
  path: string,
  init: { method?: string; headers?: Record<string, string>; body?: string } = {},
): Promise<Answer> {
  const { port } = api.app.server.address() as AddressInfo;
  return new Promise((resolve, reject) => {
    const outgoing = httpRequest(
      { port, path, method: init.method ?? 'GET', headers: { ...init.headers, host } },
      (incoming) => {
        let body = '';
        incoming.setEncoding('utf8');
        incoming.on('data', (chunk: string) => (body += chunk));
        incoming.on('end', () =>
          resolve({ status: incoming.statusCode ?? 0, headers: incoming.headers, body }),
        );
      },
    );
    outgoing.on('error', reject);
    outgoing.end(init.body);
  });
}

async function callTool(api: TestApi, host: string, key: string, name: string, args: unknown) {
  const answer = await send(api, host, '/mcp', {
    method: 'POST',
    headers: {
      authorization: `Bearer ${key}`,
      'content-type': 'application/json',
      accept: 'application/json, text/event-stream',
    },
    body: JSON.stringify({
      ...{ jsonrpc: '2.0', id: 1, method: 'tools/call' },
      params: { name, arguments: args },
    }),
  });
  const event = answer.body.split('\n').find((line) => line.startsWith('data:'));
  const reply = JSON.parse(event?.slice(5) ?? answer.body) as {
    result?: { isError?: boolean; structuredContent?: Record<string, unknown> };
  };
  return { status: answer.status, result: reply.result };
}

describe('the API and MCP in one process', () => {
  let api: TestApi;
  beforeAll(async () => {
    api = await startTestApi({ config: { instance }, build: buildServer, now: () => new Date() });
    await api.app.listen({ port: 0, host: '127.0.0.1' });
  });
  afterAll(() => api.close());

  it('runs a tool on the MCP host, and the API has what it wrote', async () => {
    const userId = await api.newUser();
    const made = await api.call(userId, 'POST', '/v1/api-keys', { name: 'k', scopes: ['write'] });
    const { key } = made.json() as { key: string };
    const called = await callTool(api, MCP, key, 'start_workout', { name: 'Ťahy – chrbát' });
    expect(called.status).toBe(200);
    expect(called.result?.isError).toBeFalsy();
    const workouts = await send(api, API, '/v1/workouts', {
      headers: { authorization: `Bearer ${key}` },
    });
    expect(JSON.parse(workouts.body)).toMatchObject({ workouts: [{ name: 'Ťahy – chrbát' }] });
  });

  it('sends an app without a token to sign in at the API', async () => {
    const refused = await send(api, MCP, '/mcp', { method: 'POST', body: '{}' });
    expect(refused.status).toBe(401);
    const metadata = '/.well-known/oauth-protected-resource/mcp';
    expect(refused.headers['www-authenticate']).toContain(`https://${MCP}${metadata}`);
    const found = await send(api, MCP, metadata);
    expect(JSON.parse(found.body)).toMatchObject({
      resource: `https://${MCP}/mcp`,
      authorization_servers: [`https://${API}`],
    });
  });

  it('answers the health check on both hosts, with the state of the database', async () => {
    for (const host of [API, MCP]) {
      const health = await send(api, host, '/health');
      expect(health.status).toBe(200);
      expect(JSON.parse(health.body)).toMatchObject({ status: 'ok', database: 'ok' });
    }
  });

  it('keeps the API off the MCP host and sends a person there to the portal', async () => {
    expect((await send(api, API, '/v1/instance')).status).toBe(200);
    expect((await send(api, MCP, '/v1/instance')).status).toBe(404);
    const person = await send(api, MCP, '/', { headers: { accept: 'text/html' } });
    expect(person.status).toBe(302);
    expect(person.headers['location']).toBe('https://app.soretoday.test/connect');
  });

  it('keeps idle connections as long as the API alone does', () => {
    expect(api.app.server.keepAliveTimeout).toBe(72_000);
    expect(api.app.server.requestTimeout).toBe(0);
  });
});

describe('a server without PUBLIC_MCP_URL', () => {
  it('is the API alone', async () => {
    const api = await startTestApi({ build: buildServer });
    await api.app.listen({ port: 0, host: '127.0.0.1' });
    const answer = await send(api, API, '/mcp', { method: 'POST', body: '{}' });
    expect(answer.status).toBe(404);
    await api.close();
  });
});

describe('which requests are for MCP', () => {
  const oauth = (issuer: string, resource: string) => ({ oauth: { issuer, resource } });
  const of = (config: Parameters<typeof mcpRequests>[0], host: string, url: string) =>
    mcpRequests(config)({ url, headers: { host } });

  it('takes the whole MCP host but its health check', () => {
    const config = oauth(`https://${API}`, `https://${MCP}/mcp`);
    expect(of(config, MCP, '/v1/workouts')).toBe(true);
    expect(of(config, `${MCP.toUpperCase()}:443`, '/')).toBe(true);
    expect(of(config, MCP, '/health?full=1')).toBe(false);
    expect(of(config, API, '/v1/workouts')).toBe(false);
  });

  it('goes by the path alone when both share a host, and without signing in', () => {
    const shared = oauth('http://127.0.0.1:3000', 'http://127.0.0.1:3000/mcp');
    for (const config of [shared, { oauth: null }]) {
      expect(of(config, '127.0.0.1:3000', '/mcp?x=1')).toBe(true);
      expect(of(config, '127.0.0.1:3000', '/.well-known/oauth-protected-resource')).toBe(true);
      expect(of(config, '127.0.0.1:3000', '/.well-known/oauth-authorization-server')).toBe(false);
      expect(of(config, '127.0.0.1:3000', '/mcpx')).toBe(false);
      expect(of(config, '127.0.0.1:3000', '/')).toBe(false);
    }
  });
});
