import { createMcpHandler } from '@modelcontextprotocol/server';
import { createAccessCheck, type Verdict } from './access.js';
import { contextFor, createSoreTodayServer, type ServerSettings } from './server.js';

export interface HttpSettings extends ServerSettings {
  /**
   * The public address of the endpoint (`https://…/mcp`). With it an app connects by signing in
   * (docs/adr/0008-oauth-sign-in.md); without it only an API key opens the server.
   */
  publicUrl?: string | undefined;
  /** Who signs people in: the public address of the API. By default `apiUrl`. */
  issuer?: string | undefined;
  /** The web portal: where a person who opens the address in a browser is sent. */
  webUrl?: string | undefined;
  nowMs?: (() => number) | undefined;
}

export interface McpHttp {
  fetch(request: Request): Promise<Response>;
  close(): Promise<void>;
}

const METADATA = '/.well-known/oauth-protected-resource';
const trimmed = (address: string): string => address.replace(/\/+$/, '');

export function bearerToken(request: Request): string | null {
  return /^Bearer\s+(\S+)$/i.exec(request.headers.get('authorization') ?? '')?.[1] ?? null;
}

function problem(
  status: number,
  code: string,
  title: string,
  headers: Record<string, string> = {},
): Response {
  return Response.json(
    { type: 'about:blank', title, status, code },
    { status, headers: { 'content-type': 'application/problem+json', ...headers } },
  );
}

/** Tells an app where to sign in: the metadata of this server name the API (RFC 9728 §5.1). */
function unauthorized(resource: string | null, hadToken: boolean): Response {
  const parts = ['realm="soretoday"'];
  if (hadToken) parts.push('error="invalid_token"');
  if (resource !== null) {
    const url = new URL(resource);
    parts.push(`resource_metadata="${url.origin}${METADATA}${url.pathname}"`);
    parts.push('scope="read write"');
  }
  return problem(401, 'unauthorized', 'Sign in to Sore Today to use this server', {
    'www-authenticate': `Bearer ${parts.join(', ')}`,
  });
}

function refusal(verdict: Exclude<Verdict, { ok: true }>, resource: string | null): Response {
  if (verdict.reason === 'invalid') return unauthorized(resource, true);
  if (verdict.reason === 'insufficient')
    return problem(403, 'insufficient_scope', 'This token is not for this server', {
      'www-authenticate':
        'Bearer realm="soretoday", error="insufficient_scope", scope="read write"',
    });
  if (verdict.reason === 'busy')
    return problem(429, 'rate_limited', 'Too many requests; try again later', {
      'retry-after': '30',
    });
  return problem(503, 'api_unreachable', 'Sore Today is not reachable right now', {
    'retry-after': '10',
  });
}

/** Answers for what is not MCP: the metadata, and a person with a browser. */
function sidePages(settings: HttpSettings, resource: string | null) {
  const metadata = resource && {
    resource,
    authorization_servers: [trimmed(settings.issuer ?? settings.apiUrl)],
    scopes_supported: ['read', 'write'],
    bearer_methods_supported: ['header'],
    resource_name: 'Sore Today',
    ...(settings.webUrl && { resource_documentation: `${trimmed(settings.webUrl)}/connect` }),
  };
  return (request: Request): Response | null => {
    const { pathname } = new URL(request.url);
    if (pathname === METADATA || pathname === `${METADATA}/mcp`)
      return metadata
        ? Response.json(metadata, { headers: { 'cache-control': 'public, max-age=300' } })
        : problem(404, 'not_found', 'Not found');
    const byPerson =
      request.method === 'GET' &&
      bearerToken(request) === null &&
      (request.headers.get('accept') ?? '').includes('text/html');
    if (byPerson && settings.webUrl && (pathname === '/' || pathname === '/mcp'))
      return new Response(null, {
        status: 302,
        headers: { location: `${trimmed(settings.webUrl)}/connect` },
      });
    return pathname === '/mcp' ? null : problem(404, 'not_found', 'Not found');
  };
}

/**
 * The hosted MCP endpoint (Streamable HTTP, stateless). Every request carries the token the app got
 * when the lifter signed in, or an API key; the API is asked whether it is good, and the tools then
 * call the API with it, so scopes and row-level security hold as for any other client.
 */
export function createMcpHttp(settings: HttpSettings): McpHttp {
  const resource = settings.publicUrl === undefined ? null : trimmed(settings.publicUrl);
  const access = createAccessCheck({
    ...{ apiUrl: settings.apiUrl, resource },
    ...{ fetch: settings.fetch, nowMs: settings.nowMs },
  });
  const aside = sidePages(settings, resource);
  const handler = createMcpHandler((ctx) =>
    createSoreTodayServer(contextFor(settings, ctx.authInfo?.token ?? '')),
  );
  return {
    async fetch(request) {
      const side = aside(request);
      if (side !== null) return side;
      const token = bearerToken(request);
      if (token === null) return unauthorized(resource, false);
      const verdict = await access.of(token);
      if (!verdict.ok) return refusal(verdict, resource);
      return handler.fetch(request, { authInfo: { token, clientId: 'soretoday', scopes: [] } });
    },
    close: () => handler.close(),
  };
}
