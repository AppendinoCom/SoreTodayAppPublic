import type { Config } from '../config.js';

/** Fixed configuration for tests and for the OpenAPI generator; never contains real secrets. */
export function createTestConfig(overrides: Partial<Config> = {}): Config {
  return {
    env: {},
    port: 3000,
    host: '127.0.0.1',
    logLevel: 'silent',
    databaseUrl: 'postgresql://postgres:postgres@127.0.0.1:54322/postgres',
    databaseSsl: { mode: 'default' },
    supabaseUrl: 'http://127.0.0.1:54321',
    supabaseInternalUrl: 'http://127.0.0.1:54321',
    jwtIssuer: 'http://127.0.0.1:54321/auth/v1',
    jwksUrl: 'http://127.0.0.1:54321/auth/v1/.well-known/jwks.json',
    jwtSecret: undefined,
    corsOrigins: ['http://localhost:3000'],
    webUrl: 'https://app.soretoday.test',
    sync: { pushMaxRows: 1000, pullMaxRows: 1000 },
    rateLimit: { perKeyPerMinute: 1000, perUserPerMinute: 5000, publicPerMinute: 1000 },
    trustProxy: false,
    apiKeys: { maxPerUser: 20 },
    exerciseLibraryPath: undefined,
    planCatalog: { path: undefined, ownerUserIds: [] },
    serviceRoleKey: undefined,
    commit: null,
    instance: {
      name: 'Sore Today',
      publishableKey: 'sb_publishable_test',
      authProviders: ['email'],
      mcpUrl: null,
      sourceUrl: 'https://example.test/soretoday',
    },
    entitlementsMode: 'open',
    oauth: { issuer: 'https://api.soretoday.test', resource: 'https://mcp.soretoday.test/mcp' },
    signInMail: null,
    appleSignIn: { key: null, clientIds: ['com.soretoday.app'] },
    review: { email: null, code: null },
    ...overrides,
  };
}
