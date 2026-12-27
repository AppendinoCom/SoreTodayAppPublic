import Fastify, { type FastifyInstance } from 'fastify';
import { describe, expect, it, vi } from 'vitest';
import {
  CAPABILITY_NAMES,
  createCapabilityProvider,
  createOpenCapabilities,
  type Capability,
  type CapabilityName,
  type CapabilityProvider,
} from '../features/capabilities/capabilities.js';
import { authPlugin } from './auth.js';
import { capabilityPlugin } from './capabilities.js';
import { registerProblemDetails } from './problem-details.js';

const USER = '11111111-1111-4111-8111-111111111111';
const KEY = 'stk_key';

async function appWith(
  register: (app: FastifyInstance) => void,
  provider: CapabilityProvider = createOpenCapabilities(),
) {
  const app = Fastify();
  registerProblemDetails(app);
  await app.register(authPlugin, {
    verifier: { verify: async (token) => (token === 'me' ? { id: USER, email: null } : null) },
    apiKeys: {
      verify: async () => ({
        userId: USER,
        keyId: 'k',
        scopes: ['read' as const, 'write' as const],
      }),
    },
    connectedApps: { verify: () => Promise.resolve(null) },
    clientAccess: { isActiveCoachOf: async () => false, isManagedByCoach: async () => false },
    rateLimit: { perKeyPerMinute: 100, perUserPerMinute: 100 },
  });
  await app.register(capabilityPlugin, { provider });
  register(app);
  await app.ready();
  return app;
}

describe('capability declarations', () => {
  it('stop the server from starting when an authenticated route declares none', async () => {
    await expect(
      appWith((app) => app.get('/v1/x', { onRequest: [app.auth('read')] }, async () => ({}))),
    ).rejects.toThrow(/GET \/v1\/x uses app.auth\(\) without app.requires\(\)/);
  });

  it('let a route declare a capability, or none for one that never locks', async () => {
    const app = await appWith((app) => {
      app.get('/v1/a', { onRequest: [app.auth('read'), app.requires('sync')] }, async () => ({}));
      app.get('/v1/b', { onRequest: [app.auth('read'), app.requires()] }, async () => ({}));
      app.get('/health', async () => ({}));
    });
    expect((await app.inject({ url: '/health' })).statusCode).toBe(200);
    await app.close();
  });
});

describe('the managed mode', () => {
  it('needs something that decides it', () => {
    expect(() => createCapabilityProvider('managed')).toThrow('ENTITLEMENTS_MODE=managed');
    const managed: CapabilityProvider = { mode: 'managed', of: async () => [] };
    expect(createCapabilityProvider('managed', managed)).toBe(managed);
    expect(createCapabilityProvider('open', managed).mode).toBe('open');
  });
});

/** Every capability as a trial nobody has begun yet, but `sync`, which everyone has. */
const trial = (name: CapabilityName): Capability => ({
  ...{ name, granted: true, until: null },
  source: name === 'sync' ? 'instance' : 'trial',
});

async function withTrials(more: Partial<CapabilityProvider> = {}) {
  const begin = vi.fn<NonNullable<CapabilityProvider['begin']>>().mockResolvedValue();
  const of = vi.fn<CapabilityProvider['of']>(async () => CAPABILITY_NAMES.map(trial));
  const app = await appWith(
    (app) => {
      const read = { onRequest: [app.auth('read'), app.requires('coach')] };
      const write = { onRequest: [app.auth('write'), app.requires('coach')] };
      app.get('/v1/page', read, async () => ({}));
      app.post('/v1/work', write, async () => ({}));
      app.post('/v1/broken', write, async () => Promise.reject(new Error('no')));
      const free = { onRequest: [app.auth('read'), app.requires()] };
      app.get('/v1/free', free, async () => ({}));
      app.post<{ Querystring: { purpose: 'use' | 'look' } }>('/v1/later', free, async (request) => {
        await app.checkCapability(request, 'api', request.query.purpose);
        return {};
      });
    },
    { mode: 'managed', of, begin, ...more },
  );
  const call = (method: 'GET' | 'POST', url: string, token = 'me') =>
    app.inject({ method, url, headers: { authorization: `Bearer ${token}` } });
  return { app, begin, of, call };
}

describe('a trial that has not begun', () => {
  it('begins with a change that worked, not with a page or a failure', async () => {
    const { app, begin, call } = await withTrials();
    expect((await call('GET', '/v1/page')).statusCode).toBe(200);
    expect((await call('POST', '/v1/broken')).statusCode).toBe(500);
    expect((await call('GET', '/v1/free')).statusCode).toBe(200);
    expect((await call('GET', '/v1/nowhere')).statusCode).toBe(404);
    expect(begin).not.toHaveBeenCalled();
    expect((await call('POST', '/v1/work')).statusCode).toBe(200);
    expect(begin.mock.calls).toEqual([[USER, ['coach']]]);
    await app.close();
  });

  it('of the API begins with any call by a key but one that never locks', async () => {
    const { app, begin, call } = await withTrials();
    await call('GET', '/v1/free', KEY);
    expect(begin).not.toHaveBeenCalled();
    await call('GET', '/v1/page', KEY);
    await call('POST', '/v1/work', KEY);
    expect(begin.mock.calls).toEqual([
      [USER, ['api', 'coach_api']],
      [USER, ['api', 'coach', 'coach_api']],
    ]);
    await app.close();
  });

  it('begins where a route says that it is a use, once it knows', async () => {
    const { app, begin, call } = await withTrials();
    await call('POST', '/v1/later?purpose=look');
    expect(begin).not.toHaveBeenCalled();
    await call('POST', '/v1/later?purpose=use');
    expect(begin.mock.calls).toEqual([[USER, ['api']]]);
    await app.close();
  });

  it('costs the request nothing when it cannot be begun', async () => {
    const begin = () => Promise.reject(new Error('no database'));
    const { app, call } = await withTrials({ begin });
    expect((await call('POST', '/v1/work')).statusCode).toBe(200);
    await app.close();
  });
});

describe('asking the provider', () => {
  it('names what the request needs, so nothing else is looked up', async () => {
    const { app, of, call } = await withTrials();
    await call('GET', '/v1/page');
    expect(of).toHaveBeenLastCalledWith(USER, new Set(['coach']));
    await call('GET', '/v1/page', KEY);
    expect(of).toHaveBeenLastCalledWith(USER, new Set(['coach', 'coach_api', 'api']));
    await app.close();
  });

  it('refuses with the server’s own words and page when it has them', async () => {
    const none = async () => [];
    const plain = await withTrials({ of: none });
    const refused = (await plain.call('GET', '/v1/page')).json();
    expect(refused).toMatchObject({
      ...{ code: 'capability_required', capability: 'coach' },
      title: 'This account may not use coach on this server',
    });
    expect(refused).not.toHaveProperty('help_url');
    const helpUrl = 'https://web.example.com/membership';
    const own = await withTrials({ of: none, refusal: () => ({ message: 'Not now.', helpUrl }) });
    expect((await own.call('GET', '/v1/page')).json()).toMatchObject({
      ...{ title: 'Not now.', capability: 'coach', help_url: helpUrl },
    });
    await plain.app.close();
    await own.app.close();
  });
});
