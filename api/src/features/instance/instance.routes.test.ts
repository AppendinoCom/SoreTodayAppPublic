import Fastify from 'fastify';
import { serializerCompiler, validatorCompiler } from 'fastify-type-provider-zod';
import { describe, expect, it } from 'vitest';
import { loadConfig } from '../../config.js';
import { registerInstanceRoutes, type InstanceSettings } from './instance.routes.js';

const settings: InstanceSettings = {
  name: 'Gym Club Server',
  commit: 'abc1234',
  authUrl: 'https://ref.supabase.co',
  publishableKey: 'sb_publishable_x',
  providers: ['email', 'google'],
  webUrl: 'https://web.example.test',
  mcpUrl: 'https://mcp.example.test/mcp',
  mcpSignIn: true,
  sourceUrl: 'https://git.example.test/soretoday',
  entitlementsMode: 'open',
};

describe('GET /v1/instance', () => {
  it('describes the server without a sign-in, cacheable for five minutes', async () => {
    const app = Fastify();
    app.setValidatorCompiler(validatorCompiler);
    app.setSerializerCompiler(serializerCompiler);
    registerInstanceRoutes(app, settings);
    const response = await app.inject({ url: '/v1/instance' });
    expect(response.statusCode).toBe(200);
    expect(response.headers['cache-control']).toBe('public, max-age=300');
    expect(response.json()).toEqual({
      name: 'Gym Club Server',
      api_version: 1,
      commit: 'abc1234',
      auth: {
        kind: 'supabase',
        url: 'https://ref.supabase.co',
        publishable_key: 'sb_publishable_x',
        providers: ['email', 'google'],
      },
      urls: {
        web: 'https://web.example.test',
        mcp: 'https://mcp.example.test/mcp',
        account: 'https://web.example.test/profile/sync',
        source: 'https://git.example.test/soretoday',
      },
      mcp_sign_in: true,
      entitlements: { mode: 'open' },
    });
    await app.close();
  });
});

describe('instance settings from the environment', () => {
  const base = {
    DATABASE_URL: 'postgresql://postgres:postgres@127.0.0.1:54322/postgres',
    SUPABASE_URL: 'https://ref.supabase.co',
  };

  it('default to the Sore Today name, e-mail sign-in and the open mode', () => {
    const config = loadConfig(base);
    expect(config.instance).toEqual({
      name: 'Sore Today',
      publishableKey: null,
      authProviders: ['email'],
      mcpUrl: null,
      sourceUrl: null,
    });
    expect(config.entitlementsMode).toBe('open');
  });

  it('read the providers as a list and refuse unknown ones and unknown modes', () => {
    const config = loadConfig({
      ...base,
      INSTANCE_NAME: 'Second',
      AUTH_PROVIDERS: 'email, apple,email',
      PUBLIC_MCP_URL: 'http://127.0.0.1:8788/mcp/',
    });
    expect(config.instance.authProviders).toEqual(['email', 'apple']);
    expect(config.instance.mcpUrl).toBe('http://127.0.0.1:8788/mcp');
    expect(() => loadConfig({ ...base, AUTH_PROVIDERS: 'email,facebook' })).toThrow();
    expect(() => loadConfig({ ...base, ENTITLEMENTS_MODE: 'paid' })).toThrow();
  });
});
