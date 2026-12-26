import type { FastifyInstance, FastifyReply, FastifyRequest } from 'fastify';
import fp from 'fastify-plugin';
import { enterActorContext, withActorContext } from '../db/user-scope.js';
import { createRateLimiter } from '../engine/limits/rate-limit.js';
import type { AuthUser, TokenVerifier } from '../features/auth/token-verifier.js';
import { ApiError } from './api-error.js';

/**
 * What a request needs: a key that may read, one that may write, or the lifter's own session. With
 * `only` it needs the token of a limited app with that scope, and nothing else opens the route.
 */
export type AccessLevel = 'read' | 'write' | 'session' | { only: string };

export type ApiKeyScope = 'read' | 'write';

/** Every API key starts with this, so the server tells a key from a Supabase token. */
export const API_KEY_PREFIX = 'stk_';

/** And every access token of a connected app with this (docs/adr/0008-oauth-sign-in.md). */
export const APP_TOKEN_PREFIX = 'sta_';

/** Marks the hook `app.auth` makes, so the capability plugin can tell an authenticated route. */
export const AUTH_HOOK = Symbol('auth hook');

/** Header by which an active coach acts on one client's training data. */
export const CLIENT_HEADER = 'x-soretoday-client';

/** The owner of a valid, unrevoked API key. */
export interface ApiKeyIdentity {
  userId: string;
  keyId: string;
  scopes: ApiKeyScope[];
}

export interface ApiKeyVerifier {
  verify(key: string): Promise<ApiKeyIdentity | null>;
}

/** The lifter behind the access token of an app they let in by signing in. */
export interface ConnectedAppIdentity extends ApiKeyIdentity {
  /** The address the token is for. */
  resource: string;
  expiresAt: string;
}

export interface ConnectedAppVerifier {
  verify(token: string): Promise<ConnectedAppIdentity | null>;
}

/** The lifter behind the token of an app that opens only the routes made for it. */
export interface LimitedAppIdentity {
  userId: string;
  keyId: string;
  scope: string;
  expiresAt: string;
}

export interface LimitedAppVerifier {
  /** Whether a token is one of these, by how it starts. */
  knows(token: string): boolean;
  verify(token: string): Promise<LimitedAppIdentity | null>;
}

/** What the auth hook needs to know about coaching links. */
export interface ClientAccess {
  isActiveCoachOf(actorId: string, clientId: string): Promise<boolean>;
  isManagedByCoach(clientId: string): Promise<boolean>;
}

/** Who a request acts for, and how it proved it. */
export type Credential =
  | { kind: 'session'; user: AuthUser }
  | { kind: 'api_key'; user: AuthUser; keyId: string; scopes: ApiKeyScope[] }
  | {
      kind: 'connected_app';
      user: AuthUser;
      /** The connection: one count of the rate limit over all its tokens. */
      keyId: string;
      scopes: ApiKeyScope[];
      resource: string;
      expiresAt: string;
    }
  | { kind: 'limited_app'; user: AuthUser; keyId: string; scope: string; expiresAt: string };

declare module 'fastify' {
  interface FastifyRequest {
    /** Effective data owner (the client when a coach acts for one); set by `auth`. */
    user: AuthUser | null;
    /** The signed-in lifter behind the request (never the acted-for client); set by `auth`. */
    actor: AuthUser | null;
    /** The client the coach is acting for, or null for one's own data; set by `auth`. */
    clientId: string | null;
    credential: Credential | null;
    /** What the route asked of `auth`; null before it. */
    accessLevel: AccessLevel | null;
  }
  interface FastifyInstance {
    /**
     * `onRequest` hook: requires `Authorization: Bearer <Supabase access token>` or, for `read` and
     * `write`, an API key or a connected app's token with that scope (`write` includes `read`).
     */
    auth: (level: AccessLevel) => (request: FastifyRequest, reply: FastifyReply) => Promise<void>;
  }
}

export interface AuthOptions {
  verifier: TokenVerifier;
  apiKeys: ApiKeyVerifier;
  connectedApps: ConnectedAppVerifier;
  /** None on a server without the hosted part (src/hosting/hosted-part.ts). */
  limitedApps?: LimitedAppVerifier | null;
  clientAccess: ClientAccess;
  rateLimit: { perKeyPerMinute: number; perUserPerMinute: number };
  /** Clock of the rate limits, in ms. */
  nowMs?: () => number;
}

const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const CLIENT_SCOPE_PATHS = [
  '/v1/workouts',
  '/v1/sets',
  '/v1/programs',
  '/v1/routines',
  '/v1/routine-folders',
  '/v1/planned-sessions',
  '/v1/day-notes',
  '/v1/program-runs',
  '/v1/plan',
  '/v1/stats',
  '/v1/exercises',
  '/v1/training-profile',
  '/v1/body-weights',
  '/v1/plan-imports',
  '/v1/plan-file',
  '/v1/cardio',
  '/v1/catalog',
] as const;

/** What a coach may read of a client and never change: settings, gyms, the week the planner made. */
const CLIENT_READ_PATHS: readonly string[] = [
  '/v1/settings',
  '/v1/cardio/settings',
  '/v1/gyms',
  '/v1/week-plan',
  '/v1/routine-week',
];

const PLAN_PATHS = [
  '/v1/programs',
  '/v1/routines',
  '/v1/routine-folders',
  '/v1/planned-sessions',
  '/v1/week-plan',
  '/v1/routine-week',
  '/v1/plan-imports',
  '/v1/old-app-import',
  '/v1/smart-workout/routine',
  '/v1/catalog',
] as const;

function underPrefix(path: string, prefix: string): boolean {
  return path === prefix || path.startsWith(`${prefix}/`);
}

/** Routes a coach may call with `X-SoreToday-Client`: training data, never account or health. */
function allowsClientScope(method: string, path: string): boolean {
  if (CLIENT_READ_PATHS.some((prefix) => underPrefix(path, prefix)))
    return method === 'GET' || method === 'HEAD';
  return CLIENT_SCOPE_PATHS.some((prefix) => underPrefix(path, prefix));
}

/** Plan edits a lifter managed by a coach may not make; the coach makes them instead. */
function isPlanWrite(method: string, path: string): boolean {
  if (method === 'GET' || method === 'HEAD' || method === 'OPTIONS') return false;
  if (method === 'POST' && path === '/v1/backup') return true;
  return PLAN_PATHS.some((prefix) => underPrefix(path, prefix));
}

function headerValue(value: string | string[] | undefined): string | null {
  const raw = Array.isArray(value) ? value[0] : value;
  const trimmed = raw?.trim();
  return trimmed === undefined || trimmed === '' ? null : trimmed;
}

function bearerToken(header: string | undefined): string | null {
  const match = /^Bearer\s+(\S+)$/i.exec(header ?? '');
  return match?.[1] ?? null;
}

async function identify(token: string, options: AuthOptions): Promise<Credential> {
  if (token.startsWith(API_KEY_PREFIX)) {
    const key = await options.apiKeys.verify(token);
    if (key === null) throw new ApiError(401, 'invalid_api_key', 'Unknown or revoked API key');
    return {
      kind: 'api_key',
      user: { id: key.userId, email: null },
      keyId: key.keyId,
      scopes: key.scopes,
    };
  }
  if (token.startsWith(APP_TOKEN_PREFIX)) {
    const found = await options.connectedApps.verify(token);
    if (found === null) throw new ApiError(401, 'invalid_token', 'Invalid or expired token');
    const { userId, ...connection } = found;
    return { kind: 'connected_app', user: { id: userId, email: null }, ...connection };
  }
  if (options.limitedApps?.knows(token) === true) {
    const found = await options.limitedApps.verify(token);
    if (found === null) throw new ApiError(401, 'invalid_token', 'Invalid or expired token');
    const { userId, ...connection } = found;
    return { kind: 'limited_app', user: { id: userId, email: null }, ...connection };
  }
  const user = await options.verifier.verify(token);
  if (user === null) throw new ApiError(401, 'invalid_token', 'Invalid or expired token');
  return { kind: 'session', user };
}

function checkLevel(credential: Credential, level: AccessLevel): void {
  if (typeof level === 'object') {
    if (credential.kind === 'limited_app' && credential.scope === level.only) return;
    throw new ApiError(
      403,
      'insufficient_scope',
      `This needs a token with the scope ${level.only}`,
    );
  }
  if (credential.kind === 'session') return;
  if (credential.kind === 'limited_app') {
    const { scope } = credential;
    throw new ApiError(403, 'insufficient_scope', `This token opens only what ${scope} covers`);
  }
  const who = credential.kind === 'api_key' ? 'API key' : 'connected app';
  if (level === 'session') {
    throw new ApiError(
      403,
      'session_required',
      `This needs a signed-in session: no ${who} may do it`,
    );
  }
  if (!credential.scopes.includes(level)) {
    throw new ApiError(403, 'insufficient_scope', `This ${who} may not ${level}`);
  }
}

type LimitFn = (credential: Credential, reply: FastifyReply) => void;

function createLimit(options: AuthOptions): LimitFn {
  const nowMs = options.nowMs ?? Date.now;
  const perKey = createRateLimiter(options.rateLimit.perKeyPerMinute, 60_000);
  const perUser = createRateLimiter(options.rateLimit.perUserPerMinute, 60_000);
  return (credential, reply) => {
    const at = nowMs();
    const checks = [perUser.take(credential.user.id, at)];
    if (credential.kind !== 'session') checks.push(perKey.take(credential.keyId, at));
    for (const check of checks) {
      if (check.allowed) continue;
      reply.header('retry-after', String(Math.ceil(check.retryAfterMs / 1000)));
      throw new ApiError(429, 'rate_limited', 'Too many requests; try again later');
    }
  };
}

async function targetOf(
  options: AuthOptions,
  request: FastifyRequest,
  actor: AuthUser,
  pathname: string,
): Promise<string | null> {
  const header = headerValue(request.headers[CLIENT_HEADER]);
  // Coach routes always act for the signed-in lifter; the web client may send the header anyway.
  if (header === null || pathname.startsWith('/v1/coach/')) return null;
  if (!allowsClientScope(request.method, pathname)) {
    throw new ApiError(
      400,
      'client_scope_not_allowed',
      'X-SoreToday-Client is not allowed on this endpoint',
    );
  }
  if (!UUID_PATTERN.test(header)) {
    throw new ApiError(400, 'invalid_client', 'X-SoreToday-Client must be a member user id');
  }
  if (header === actor.id) return null;
  if (!(await options.clientAccess.isActiveCoachOf(actor.id, header))) {
    throw new ApiError(403, 'not_your_client', 'No active coaching link with this client');
  }
  return header;
}

async function guardManagedPlanWrite(
  options: AuthOptions,
  request: FastifyRequest,
  actor: AuthUser,
  pathname: string,
  actingAs: string | null,
): Promise<void> {
  if (actingAs !== null || !isPlanWrite(request.method, pathname)) return;
  if (!(await options.clientAccess.isManagedByCoach(actor.id))) return;
  throw new ApiError(403, 'managed_by_coach', 'Your coach manages your training plan');
}

async function authenticate(
  options: AuthOptions,
  limit: LimitFn,
  level: AccessLevel,
  request: FastifyRequest,
  reply: FastifyReply,
): Promise<void> {
  const token = bearerToken(request.headers.authorization);
  if (token === null) throw new ApiError(401, 'unauthorized', 'Missing bearer token');
  const credential = await identify(token, options);
  checkLevel(credential, level);
  limit(credential, reply);
  const actor = credential.user;
  const pathname = (request.url.split('?')[0] ?? '/').replace(/\/+$/, '') || '/';
  const actingAs = await targetOf(options, request, actor, pathname);
  await guardManagedPlanWrite(options, request, actor, pathname, actingAs);
  enterActorContext(actor.id);
  request.credential = credential;
  request.accessLevel = level;
  request.actor = actor;
  request.clientId = actingAs;
  request.user = actingAs === null ? actor : { id: actingAs, email: null };
}

export const authPlugin = fp<AuthOptions>(
  async (app: FastifyInstance, options) => {
    const limit = createLimit(options);
    // Every request gets its own actor context first, so the one `auth` fills reaches the handler.
    app.addHook('onRequest', (_request, _reply, next) => withActorContext(next));
    app.decorateRequest('user', null);
    app.decorateRequest('actor', null);
    app.decorateRequest('clientId', null);
    app.decorateRequest('credential', null);
    app.decorateRequest('accessLevel', null);
    app.decorate('auth', (level: AccessLevel) =>
      Object.assign(
        (request: FastifyRequest, reply: FastifyReply) =>
          authenticate(options, limit, level, request, reply),
        { [AUTH_HOOK]: level },
      ),
    );
  },
  { name: 'auth' },
);

/** The effective data owner of the request (the client when a coach acts for one). */
export function currentUser(request: FastifyRequest): AuthUser {
  if (request.user === null) throw new Error('currentUser() used on a route without auth');
  return request.user;
}

/**
 * Whether a coach is acting for a client in this request: the response then leaves out the
 * client's health-derived values (ADR 0001, point 7).
 */
export function actsForClient(request: FastifyRequest): boolean {
  return request.clientId !== null;
}

/** The signed-in lifter, even when a coach is acting for a client. */
export function currentActor(request: FastifyRequest): AuthUser {
  if (request.actor === null) throw new Error('currentActor() used on a route without auth');
  return request.actor;
}
