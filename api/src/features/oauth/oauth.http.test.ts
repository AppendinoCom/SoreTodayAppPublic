import { createHash } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { loadConfig } from '../../config.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';

const CALLBACK = 'https://claude.ai/api/mcp/auth_callback';
const RESOURCE = 'https://mcp.soretoday.test/mcp';
const VERIFIER = 'v'.repeat(64);
const CHALLENGE = createHash('sha256').update(VERIFIER).digest('base64url');
const MINUTE = 60_000;
const DAY = 24 * 60 * MINUTE;

let api: TestApi;
let at = Date.parse('2026-12-24T08:00:00Z');
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date(at) });
});
afterAll(() => api.close());

const post = (url: string, payload: object) => api.app.inject({ method: 'POST', url, payload });

const form = (fields: Record<string, string>) =>
  api.app.inject({
    method: 'POST',
    url: '/oauth/token',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    payload: new URLSearchParams(fields).toString(),
  });

async function register(redirect = CALLBACK): Promise<string> {
  const made = await post('/oauth/register', { client_name: 'Claude', redirect_uris: [redirect] });
  expect(made.statusCode, made.body).toBe(201);
  return (made.json() as { client_id: string }).client_id;
}

const asked = (clientId: string, more: object = {}) => ({
  response_type: 'code',
  client_id: clientId,
  redirect_uri: CALLBACK,
  code_challenge: CHALLENGE,
  code_challenge_method: 'S256',
  scope: 'read write',
  resource: RESOURCE,
  state: 'st&te',
  ...more,
});

async function codeOf(user: string, clientId: string, scopes = ['read', 'write'], more = {}) {
  const answer = await api.call(user, 'POST', '/v1/oauth/decision', {
    request: asked(clientId, more),
    allow: true,
    scopes,
  });
  expect(answer.statusCode, answer.body).toBe(200);
  const url = new URL((answer.json() as { redirect_to: string }).redirect_to);
  return { url, code: url.searchParams.get('code') ?? '' };
}

const exchange = (clientId: string, code: string, more: Record<string, string> = {}) =>
  form({
    grant_type: 'authorization_code',
    ...{ code, client_id: clientId, redirect_uri: CALLBACK, code_verifier: VERIFIER },
    ...{ resource: RESOURCE, ...more },
  });

interface Tokens {
  access_token: string;
  refresh_token: string;
  scope: string;
  expires_in: number;
}

async function connect(user: string, scopes?: string[]): Promise<Tokens & { clientId: string }> {
  const clientId = await register();
  const { code } = await codeOf(user, clientId, scopes);
  const answer = await exchange(clientId, code);
  expect(answer.statusCode, answer.body).toBe(200);
  return { ...(answer.json() as Tokens), clientId };
}

const refresh = (token: string) => form({ grant_type: 'refresh_token', refresh_token: token });
const status = async (token: string) =>
  (await api.withKey(token, 'GET', '/v1/workouts')).statusCode;
const connections = async (user: string) =>
  (await api.call(user, 'GET', '/v1/oauth/connections')).json().connections as {
    id: string;
    scopes: string[];
    last_used_at: string | null;
  }[];

describe('what an app reads and registers on its own', () => {
  it('the metadata name the consent page of the web and the two addresses of the API', async () => {
    const metadata = await api.anonymous('GET', '/.well-known/oauth-authorization-server');
    expect(metadata.json()).toMatchObject({
      issuer: 'https://api.soretoday.test',
      authorization_endpoint: 'https://app.soretoday.test/authorize',
      token_endpoint: 'https://api.soretoday.test/oauth/token',
      registration_endpoint: 'https://api.soretoday.test/oauth/register',
      code_challenge_methods_supported: ['S256'],
      token_endpoint_auth_methods_supported: ['none'],
    });
  });

  it('a registration without a safe address is refused in the words of the RFC', async () => {
    const answer = await post('/oauth/register', { redirect_uris: ['javascript:alert(1)'] });
    expect(answer.statusCode).toBe(400);
    expect(answer.json().error).toBe('invalid_redirect_uri');
  });
});

describe('the consent page', () => {
  it('learns who asks, where the answer goes and for what', async () => {
    const user = await api.newUser();
    const clientId = await register();
    const consent = await api.call(user, 'POST', '/v1/oauth/consent', asked(clientId));
    expect(consent.json()).toEqual({
      client_name: 'Claude',
      redirect_host: 'claude.ai',
      on_device: false,
      scopes: ['read', 'write'],
      verified: null,
    });
  });

  it('is told of an unknown app, another address, another resource and plain PKCE', async () => {
    const user = await api.newUser();
    const clientId = await register();
    const codeFor = async (request: object) =>
      (await api.call(user, 'POST', '/v1/oauth/consent', request)).json().code as string;
    expect(await codeFor(asked('app_nonsense'))).toBe('oauth_unknown_client');
    expect(await codeFor(asked(clientId, { redirect_uri: 'https://evil.example/' }))).toBe(
      'oauth_redirect_mismatch',
    );
    expect(await codeFor(asked(clientId, { resource: 'https://other.example/mcp' }))).toBe(
      'oauth_wrong_resource',
    );
    expect(await codeFor(asked(clientId, { code_challenge_method: 'plain' }))).toBe(
      'validation_failed',
    );
  });

  it('sends a no back to the app, and answers nobody without a session', async () => {
    const user = await api.newUser();
    const clientId = await register();
    const body = { request: asked(clientId), allow: false };
    const { redirect_to } = (await api.call(user, 'POST', '/v1/oauth/decision', body)).json();
    const url = new URL(redirect_to as string);
    expect(url.searchParams.get('error')).toBe('access_denied');
    expect(url.searchParams.get('state')).toBe('st&te');
    expect(url.searchParams.has('code')).toBe(false);
    expect((await post('/v1/oauth/decision', { ...body, allow: true })).statusCode).toBe(401);
  });
});

describe('a connected app', () => {
  it('gets in with a code, acts as the lifter and is listed', async () => {
    const user = await api.newUser();
    const clientId = await register();
    const { url, code } = await codeOf(user, clientId);
    expect(url.origin + url.pathname).toBe(CALLBACK);
    expect(url.searchParams.get('state')).toBe('st&te');
    expect(url.searchParams.get('iss')).toBe('https://api.soretoday.test');
    const answer = await exchange(clientId, code);
    expect(answer.headers['cache-control']).toBe('no-store');
    const tokens = answer.json() as Tokens;
    expect(tokens).toMatchObject({ token_type: 'Bearer', expires_in: 3600, scope: 'read write' });
    const made = await api.withKey(tokens.access_token, 'POST', '/v1/workouts', { id: 'by-app' });
    expect(made.statusCode).toBe(201);
    expect((await api.call(user, 'GET', '/v1/workouts/by-app')).statusCode).toBe(200);
    const access = await api.withKey(tokens.access_token, 'GET', '/v1/access');
    expect(access.json()).toMatchObject({
      kind: 'connected_app',
      scopes: ['read', 'write'],
      resource: RESOURCE,
    });
    const listed = await connections(user);
    expect(listed).toHaveLength(1);
    expect(listed[0]).toMatchObject({ client_name: 'Claude', redirect_host: 'claude.ai' });
    expect(listed[0]?.last_used_at).not.toBeNull();
    expect(await connections(await api.newUser())).toEqual([]);
  });

  it('may only read when the lifter gave no more, or the app asked for no more', async () => {
    const user = await api.newUser();
    const reader = await connect(user, ['read']);
    expect(reader.scope).toBe('read');
    const write = await api.withKey(reader.access_token, 'POST', '/v1/workouts', {});
    expect(write.statusCode).toBe(403);
    expect(write.json().code).toBe('insufficient_scope');
    const clientId = await register();
    const { code } = await codeOf(user, clientId, ['read', 'write'], { scope: 'read' });
    expect((await exchange(clientId, code)).json().scope).toBe('read');
  });

  it('never makes keys, lets other apps in or deletes the account', async () => {
    const { access_token, clientId } = await connect(await api.newUser());
    const code = async (method: 'POST' | 'DELETE', url: string, body?: object) =>
      (await api.withKey(access_token, method, url, body)).json().code as string;
    expect(await code('POST', '/v1/api-keys', { name: 'x' })).toBe('session_required');
    expect(await code('DELETE', '/v1/account')).toBe('session_required');
    const decision = { request: asked(clientId), allow: true };
    expect(await code('POST', '/v1/oauth/decision', decision)).toBe('session_required');
  });

  it('is out at once when it is disconnected, by its own lifter only', async () => {
    const user = await api.newUser();
    const { access_token, refresh_token } = await connect(user);
    const id = (await connections(user))[0]?.id ?? '';
    const path = `/v1/oauth/connections/${id}`;
    expect((await api.call(await api.newUser(), 'DELETE', path)).statusCode).toBe(404);
    expect(await status(access_token)).toBe(200);
    expect((await api.call(user, 'DELETE', path)).statusCode).toBe(204);
    expect(await status(access_token)).toBe(401);
    expect((await refresh(refresh_token)).json().error).toBe('invalid_grant');
    expect(await connections(user)).toEqual([]);
  });

  it('goes with the account', async () => {
    const user = await api.newUser();
    const { access_token } = await connect(user);
    expect((await api.call(user, 'DELETE', '/v1/account')).statusCode).toBe(200);
    expect(await status(access_token)).toBe(401);
  });
});

describe('a code', () => {
  it('opens nothing without its verifier, for another app or address, or after five minutes', async () => {
    const user = await api.newUser();
    const clientId = await register();
    const { code } = await codeOf(user, clientId);
    const error = async (more: Record<string, string>) =>
      (await exchange(clientId, code, more)).json().error as string;
    expect(await error({ code_verifier: 'w'.repeat(64) })).toBe('invalid_grant');
    expect(await error({ client_id: await register('https://b.example/cb') })).toBe(
      'invalid_grant',
    );
    expect(await error({ redirect_uri: 'https://claude.ai/other' })).toBe('invalid_grant');
    expect(await error({ resource: 'https://other.example' })).toBe('invalid_target');
    expect(await error({ code_verifier: 'short' })).toBe('invalid_request');
    // A client nobody registered is a wrong set-up, not a wrong code.
    expect(await error({ client_id: 'app_unknown' })).toBe('invalid_client');
    at += 5 * MINUTE;
    expect(await error({})).toBe('invalid_grant');
    expect(await connections(user)).toEqual([]);
  });

  it('works once; coming back it closes what it opened', async () => {
    const user = await api.newUser();
    const clientId = await register();
    const { code } = await codeOf(user, clientId);
    const { access_token } = (await exchange(clientId, code)).json() as Tokens;
    expect(await status(access_token)).toBe(200);
    expect((await exchange(clientId, code)).json().error).toBe('invalid_grant');
    expect(await status(access_token)).toBe(401);
  });
});

describe('tokens', () => {
  it('run out after an hour and are renewed without asking the lifter', async () => {
    const user = await api.newUser();
    const first = await connect(user);
    at += 61 * MINUTE;
    expect(await status(first.access_token)).toBe(401);
    const second = (await refresh(first.refresh_token)).json() as Tokens;
    expect(second.refresh_token).not.toBe(first.refresh_token);
    expect(await status(second.access_token)).toBe(200);
    expect(await connections(user)).toHaveLength(1);
  });

  it('are renewed twice when the app asks twice at a time, and end the connection later', async () => {
    const user = await api.newUser();
    const first = await connect(user);
    const second = (await refresh(first.refresh_token)).json() as Tokens;
    at += 2 * MINUTE;
    const again = await refresh(first.refresh_token);
    expect(again.statusCode).toBe(200);
    expect(await status(second.access_token)).toBe(200);
    at += 10 * MINUTE;
    expect((await refresh(first.refresh_token)).json().error).toBe('invalid_grant');
    expect(await status(second.access_token)).toBe(401);
    expect(await connections(user)).toEqual([]);
  });

  it('end after half a year without a use', async () => {
    const user = await api.newUser();
    const { refresh_token } = await connect(user);
    at += 180 * DAY;
    expect((await refresh(refresh_token)).json().error).toBe('invalid_grant');
    expect(await connections(user)).toEqual([]);
  });

  it('are not given for another grant type', async () => {
    const answer = await form({ grant_type: 'password' });
    expect(answer.statusCode).toBe(400);
    expect(answer.json().error).toBe('unsupported_grant_type');
  });
});

describe('a server without a public address', () => {
  it('has no sign-in for apps', async () => {
    const base = {
      DATABASE_URL: 'postgresql://postgres:postgres@127.0.0.1:54322/postgres',
      SUPABASE_URL: 'https://ref.supabase.co',
      PUBLIC_MCP_URL: 'https://mcp.example.test/mcp/',
    };
    expect(loadConfig(base).oauth).toBeNull();
    expect(loadConfig({ ...base, PUBLIC_API_URL: 'https://api.example.test/' }).oauth).toEqual({
      issuer: 'https://api.example.test',
      resource: 'https://mcp.example.test/mcp',
    });
    const without = await startTestApi({ config: { oauth: null } });
    const answer = await without.anonymous('GET', '/.well-known/oauth-authorization-server');
    expect(answer.statusCode).toBe(404);
    expect((await without.anonymous('GET', '/v1/instance')).json().mcp_sign_in).toBe(false);
    await without.close();
  });
});
