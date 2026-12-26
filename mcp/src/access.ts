import { createHash } from 'node:crypto';
import { ApiCallError, createApiClient, type FetchLike } from './api-client.js';

/** What the API says about the token or key of a request (`GET /v1/access`). */
interface Access {
  kind: 'session' | 'api_key' | 'connected_app';
  resource: string | null;
  expires_at: string | null;
}

export type Verdict =
  | { ok: true }
  /** The app has to renew its token or sign in again. */
  | { ok: false; reason: 'invalid' }
  /** A good token of an app that may not use this server; another sign-in would not help. */
  | { ok: false; reason: 'insufficient' }
  /** The API did not decide: too many requests, or it is out of reach. */
  | { ok: false; reason: 'busy' | 'unreachable' };

export interface AccessCheck {
  of(token: string): Promise<Verdict>;
}

export interface AccessCheckOptions {
  apiUrl: string;
  /** The address of this server; the token of a connected app has to be for it (RFC 8707). */
  resource: string | null;
  fetch?: FetchLike | undefined;
  nowMs?: (() => number) | undefined;
}

/**
 * API keys are `stk_…`, the tokens of connected apps `sta_…`; other secrets of the API start alike
 * (api/src/plugins/bearer-secrets.ts) and it says what they are. The rest needs no call to it.
 */
const SHAPE = /^st[a-z]{1,2}_[0-9a-f]{12}_[A-Za-z0-9_-]{20,}$/;

/** How long a good answer is kept. What a token may do the API still decides on every call. */
const KEPT_MS = 60_000;
const MOST_KEPT = 5000;

function verdictOf(error: unknown): Verdict {
  if (!(error instanceof ApiCallError)) return { ok: false, reason: 'unreachable' };
  if (error.status === 401) return { ok: false, reason: 'invalid' };
  if (error.status === 403 && error.code === 'insufficient_scope')
    return { ok: false, reason: 'insufficient' };
  return { ok: false, reason: error.status === 429 ? 'busy' : 'unreachable' };
}

/**
 * Tells a good token from a dead one before a request is answered. An assistant renews its token
 * only when the whole request is refused with 401; an error inside a tool would leave it stuck.
 */
export function createAccessCheck(options: AccessCheckOptions): AccessCheck {
  const nowMs = options.nowMs ?? Date.now;
  const goodUntil = new Map<string, number>();
  const ask = async (token: string): Promise<Verdict> => {
    const api = createApiClient({
      baseUrl: options.apiUrl,
      apiKey: token,
      ...(options.fetch && { fetch: options.fetch }),
    });
    const access = await api.get<Access>('v1/access');
    if (access.kind === 'session') return { ok: false, reason: 'invalid' };
    if (access.kind === 'connected_app' && access.resource !== options.resource)
      return { ok: false, reason: 'invalid' };
    const ends = access.expires_at === null ? Infinity : Date.parse(access.expires_at);
    if (goodUntil.size >= MOST_KEPT) goodUntil.clear();
    goodUntil.set(hash(token), Math.min(nowMs() + KEPT_MS, ends));
    return { ok: true };
  };
  return {
    async of(token) {
      if (!SHAPE.test(token)) return { ok: false, reason: 'invalid' };
      if ((goodUntil.get(hash(token)) ?? 0) > nowMs()) return { ok: true };
      goodUntil.delete(hash(token));
      try {
        return await ask(token);
      } catch (error) {
        return verdictOf(error);
      }
    },
  };
}

const hash = (token: string): string => createHash('sha256').update(token).digest('hex');
