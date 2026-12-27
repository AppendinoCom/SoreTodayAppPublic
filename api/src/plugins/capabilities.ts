import type { FastifyInstance, FastifyReply, FastifyRequest } from 'fastify';
import fp from 'fastify-plugin';
import {
  firstMissing,
  notBegun,
  type CapabilityName,
  type CapabilityProvider,
} from '../features/capabilities/capabilities.js';
import { ApiError } from './api-error.js';
import { AUTH_HOOK } from './auth.js';

/** Marks the hook `app.requires` makes, so a route without one is caught at start. */
export const CAPABILITY_HOOK = Symbol('capability hook');

type RequiresHook = ((request: FastifyRequest, reply: FastifyReply) => Promise<void>) & {
  [CAPABILITY_HOOK]: readonly CapabilityName[];
};

/** `use`: the lifter does what the capability is for; `look`: they only see what they could do. */
export type CapabilityPurpose = 'use' | 'look';

declare module 'fastify' {
  interface FastifyRequest {
    /** The trials this request begins if it works; null until a capability is checked. */
    trialsUsed: CapabilityName[] | null;
  }
  interface FastifyInstance {
    /**
     * `onRequest` hook after `app.auth(...)`: the account must hold every named capability. An API
     * key or a connected app needs `api` as well, acting for a client (`X-SoreToday-Client`) needs `coach`,
     * and the two together need `coach_api`.
     * Without names the route is one that never locks (sign-in state, export, account deletion).
     */
    requires: (...capabilities: CapabilityName[]) => RequiresHook;
    /** The same check for a route that learns only from its body what it needs. */
    checkCapability: (
      request: FastifyRequest,
      name: CapabilityName,
      purpose: CapabilityPurpose,
    ) => Promise<void>;
  }
}

export interface CapabilityOptions {
  provider: CapabilityProvider;
}

function hooksOf(value: unknown): unknown[] {
  if (Array.isArray(value)) return value;
  return value === undefined || value === null ? [] : [value];
}

/** Fails the start of the server when an authenticated route declares no capability. */
function checkDeclared(method: string | string[], url: string, onRequest: unknown): void {
  const hooks = hooksOf(onRequest);
  const authenticated = hooks.some((hook) => typeof hook === 'function' && AUTH_HOOK in hook);
  const declared = hooks.some((hook) => typeof hook === 'function' && CAPABILITY_HOOK in hook);
  if (authenticated && !declared) {
    throw new Error(
      `${String(method)} ${url} uses app.auth() without app.requires(): every authenticated ` +
        'route declares its capability, or app.requires() for one that never locks (ADR 0002)',
    );
  }
}

const byKey = ({ credential }: FastifyRequest): boolean =>
  credential !== null && credential.kind !== 'session';

function needed(request: FastifyRequest, names: readonly CapabilityName[]): Set<CapabilityName> {
  const set = new Set(names);
  if (request.clientId !== null) set.add('coach');
  if (!byKey(request)) return set;
  if (set.has('coach')) set.add('coach_api');
  return set.add('api');
}

/** What any call with a key or by a connected app uses, a reading one too. */
const USED_BY_KEY: readonly CapabilityName[] = ['api', 'coach_api'];

/**
 * Which of the needed capabilities the request uses. Any call with a key or by a connected app
 * uses the API; the rest is used by a change alone, for opening a page is only looking.
 */
function usedOf(
  request: FastifyRequest,
  set: ReadonlySet<CapabilityName>,
  purpose: CapabilityPurpose,
): ReadonlySet<CapabilityName> {
  if (purpose === 'use') return set;
  return new Set(byKey(request) ? USED_BY_KEY.filter((name) => set.has(name)) : []);
}

function refuse(provider: CapabilityProvider, missing: CapabilityName): never {
  const refusal = provider.refusal?.(missing);
  throw new ApiError(
    403,
    'capability_required',
    refusal?.message ?? `This account may not use ${missing} on this server`,
    { capability: missing, ...(refusal && { help_url: refusal.helpUrl }) },
  );
}

/** Begins the trials a request that worked has used; a failure costs the lifter nothing. */
async function beginTrials(
  provider: CapabilityProvider,
  request: FastifyRequest,
  reply: FastifyReply,
): Promise<void> {
  const { actor, trialsUsed } = request;
  if (actor === null || trialsUsed === null || trialsUsed.length === 0) return;
  if (reply.statusCode >= 400) return;
  try {
    await provider.begin?.(actor.id, trialsUsed);
  } catch (error) {
    request.log.error({ err: error instanceof Error ? error.name : 'unknown' }, 'trial not begun');
  }
}

export const capabilityPlugin = fp<CapabilityOptions>(
  async (app: FastifyInstance, { provider }) => {
    const check = async (
      request: FastifyRequest,
      set: ReadonlySet<CapabilityName>,
      purpose: CapabilityPurpose,
    ): Promise<void> => {
      if (request.actor === null) throw new Error('A capability checked before app.auth()');
      const capabilities = await provider.of(request.actor.id, set);
      const missing = firstMissing(capabilities, set);
      if (missing !== null) refuse(provider, missing);
      request.trialsUsed = notBegun(capabilities, usedOf(request, set, purpose));
    };
    app.decorateRequest('trialsUsed', null);
    app.addHook('onSend', async (request, reply) => beginTrials(provider, request, reply));
    app.addHook('onRoute', (route) => checkDeclared(route.method, route.url, route.onRequest));
    app.decorate(
      'checkCapability',
      (request: FastifyRequest, name: CapabilityName, purpose: CapabilityPurpose) =>
        check(request, needed(request, [name]), purpose),
    );
    app.decorate('requires', (...names: CapabilityName[]): RequiresHook => {
      const hook = async (request: FastifyRequest): Promise<void> => {
        // Never locked: nothing to look up.
        if (names.length === 0) return;
        const purpose = request.accessLevel === 'read' ? 'look' : 'use';
        await check(request, needed(request, names), purpose);
      };
      return Object.assign(hook, { [CAPABILITY_HOOK]: names });
    });
  },
  { name: 'capabilities', dependencies: ['auth'] },
);
