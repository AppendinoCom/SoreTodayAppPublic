import { z } from 'zod';
import type { DatabaseSsl } from './db/ssl.js';
import { ENTITLEMENTS_MODES, type EntitlementsMode } from './model/capabilities.js';
import { AUTH_PROVIDERS, type AuthProvider } from './features/instance/instance.routes.js';
import type { AppleSigningKey } from './features/apple-sign-in/apple-client-secret.js';
import type { GraphMailConfig } from './features/sign-in-mail/graph-mail.js';

const csv = z
  .string()
  .default('')
  .transform((value) =>
    value
      .split(',')
      .map((item) => item.trim())
      .filter((item) => item !== ''),
  );

const envSchema = z.object({
  PORT: z.coerce.number().int().min(1).max(65535).default(3000),
  HOST: z.string().min(1).default('0.0.0.0'),
  LOG_LEVEL: z.enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent']).default('info'),
  NODE_ENV: z.string().optional(),
  DATABASE_URL: z.url({ protocol: /^postgres(ql)?$/ }),
  // Root CA of the database server (PEM, e.g. Supabase prod-ca-2021.crt) or a path to it: TLS is verified.
  DATABASE_CA_CERT: z.string().optional(),
  DATABASE_CA_CERT_PATH: z.string().optional(),
  // Escape hatch: TLS without certificate verification; logs a warning.
  DATABASE_SSL_INSECURE: z.enum(['true', 'false']).default('false'),
  // https://<project-ref>.supabase.co; the token issuer and the JWKS URL are derived from it.
  SUPABASE_URL: z.url(),
  // Where this server itself reaches Supabase when that is not its public address, as between the
  // containers of one machine. Empty: SUPABASE_URL.
  SUPABASE_INTERNAL_URL: z.url().optional(),
  SUPABASE_JWT_ISSUER: z.url().optional(),
  SUPABASE_JWKS_URL: z.url().optional(),
  // Legacy HS256 projects (and a local stack signing with a shared secret): tokens are verified with it.
  SUPABASE_JWT_SECRET: z.string().min(16).optional(),
  CORS_ORIGINS: csv,
  // Public web portal base URL, used to build coach invite links (no trailing slash in the config).
  PUBLIC_WEB_URL: z.url().default('http://localhost:5173'),
  // Most rows one push may carry and one pull returns.
  SYNC_PUSH_MAX_ROWS: z.coerce.number().int().min(1).max(10_000).default(1000),
  SYNC_PULL_MAX_ROWS: z.coerce.number().int().min(1).max(10_000).default(1000),
  // Requests per minute and API key, and per lifter over all their keys and sessions.
  RATE_LIMIT_KEY_PER_MINUTE: z.coerce.number().int().min(1).default(120),
  RATE_LIMIT_USER_PER_MINUTE: z.coerce.number().int().min(1).default(600),
  // Requests per minute and address to the public share pages (no one signed in, ADR 0004).
  PUBLIC_RATE_LIMIT_PER_MINUTE: z.coerce.number().int().min(1).default(120),
  // Behind a proxy (Render): take the client address from X-Forwarded-For for the limits above.
  TRUST_PROXY: z.enum(['true', 'false']).default('false'),
  // Most live API keys a lifter may hold at once.
  API_KEYS_MAX_PER_USER: z.coerce.number().int().min(1).max(1000).default(20),
  // The app's bundled exercise library (names and muscles); by default the file in app/assets.
  EXERCISE_LIBRARY_PATH: z.string().optional(),
  // The folder with the app's ready-made plans; by default app/assets (docs/PROGRAM_CATALOG.md).
  PLAN_CATALOG_PATH: z.string().optional(),
  // User ids of the accounts that also see the plans marked `owner`; by default nobody does.
  PLAN_CATALOG_OWNER_IDS: csv.pipe(z.array(z.uuid().toLowerCase())),
  // Optional. Lets DELETE /v1/account remove the Supabase auth user too (docs/SYNC_AND_API.md).
  // Never commit it and never set it anywhere but the API service's secret environment.
  SUPABASE_SERVICE_ROLE_KEY: z.string().min(20).optional(),
  // What GET /v1/instance tells the app and the web (ADR 0003); none of it is secret.
  INSTANCE_NAME: z.string().trim().min(1).max(80).default('Sore Today'),
  // The Supabase publishable (anon) key: public by design, the app signs in with it.
  SUPABASE_PUBLISHABLE_KEY: z.string().min(1).optional(),
  AUTH_PROVIDERS: z
    .string()
    .default('email')
    .transform((value) =>
      value
        .split(',')
        .map((item) => item.trim())
        .filter((item) => item !== ''),
    )
    .pipe(z.array(z.enum(AUTH_PROVIDERS)).min(1)),
  PUBLIC_MCP_URL: z.url().optional(),
  // The public address of this API. With PUBLIC_MCP_URL it turns on signing in to the MCP server
  // (docs/adr/0008-oauth-sign-in.md); without either, only API keys open it.
  PUBLIC_API_URL: z.url().optional(),
  // The source code of the running version, which AGPL-3.0 asks a network service to offer.
  SOURCE_URL: z.url().optional(),
  // What accounts may do (ADR 0002). `open`: everyone everything. `managed`: decided for each
  // account, by a part of the server a self-hosted copy does not have; it does not start with it.
  ENTITLEMENTS_MODE: z.enum(ENTITLEMENTS_MODES).default('open'),
  // Sign-in codes from a Microsoft 365 mailbox: the secret of the Supabase
  // "Send Email" hook and the Entra app that sends. All six or none; none: Supabase mails itself.
  SEND_EMAIL_HOOK_SECRET: z.string().optional(),
  MS_GRAPH_TENANT_ID: z.string().optional(),
  MS_GRAPH_CLIENT_ID: z.string().optional(),
  MS_GRAPH_CLIENT_SECRET: z.string().optional(),
  MAIL_SENDER_MAILBOX: z.email().optional(),
  MAIL_FROM_ADDRESS: z.email().optional(),
  // Revoking Sign in with Apple when an account is deleted: a key of the
  // Apple Developer team. All three or none; none: deleting an account leaves it at Apple.
  APPLE_TEAM_ID: z.string().optional(),
  APPLE_KEY_ID: z.string().optional(),
  APPLE_PRIVATE_KEY: z.string().optional(),
  // Bundle ids of the app, comma-separated: from the stores and from Xcode.
  APPLE_CLIENT_IDS: z
    .string()
    .default('com.soretoday.app,com.techcloud.soretoday')
    .transform((value) =>
      value
        .split(',')
        .map((item) => item.trim())
        .filter((item) => item !== ''),
    ),
  // The demo account of App Review and Google Play: its address, which is
  // mailed no codes, and the code the reviewers type instead. The code is secret and digits only,
  // for the app asks for it with a number pad. It also needs SUPABASE_SERVICE_ROLE_KEY.
  REVIEW_EMAIL: z.email().toLowerCase().optional(),
  REVIEW_LOGIN_CODE: z
    .string()
    .regex(/^\d{8,64}$/, 'at least 8 digits')
    .optional(),
  // Set by Render on every build and run: the deployed commit, shown by GET /health.
  RENDER_GIT_COMMIT: z.string().optional(),
});

export interface Config {
  /** The environment as it came: the hosted part reads variables of its own (src/hosting). */
  env: Readonly<Record<string, string | undefined>>;
  port: number;
  host: string;
  logLevel: z.infer<typeof envSchema>['LOG_LEVEL'];
  databaseUrl: string;
  databaseSsl: DatabaseSsl;
  supabaseUrl: string;
  /** The same Supabase as this server reaches it; `supabaseUrl` is what everybody else is told. */
  supabaseInternalUrl: string;
  jwtIssuer: string;
  jwksUrl: string;
  jwtSecret: string | undefined;
  corsOrigins: string[];
  webUrl: string;
  sync: { pushMaxRows: number; pullMaxRows: number };
  rateLimit: { perKeyPerMinute: number; perUserPerMinute: number; publicPerMinute: number };
  /** Whether the client address comes from X-Forwarded-For (a proxy in front). */
  trustProxy: boolean;
  apiKeys: { maxPerUser: number };
  /** Undefined: the default file in app/assets/library. */
  exerciseLibraryPath: string | undefined;
  /** `path` undefined: app/assets. `ownerUserIds` also see the plans that are not for everyone. */
  planCatalog: { path: string | undefined; ownerUserIds: string[] };
  /** Undefined: account deletion leaves the Supabase auth user for the owner to remove. */
  serviceRoleKey: string | undefined;
  /** The commit of the running build (Render's RENDER_GIT_COMMIT); null when unknown. */
  commit: string | null;
  /** What `GET /v1/instance` says besides the URLs above. */
  instance: {
    name: string;
    publishableKey: string | null;
    authProviders: AuthProvider[];
    mcpUrl: string | null;
    sourceUrl: string | null;
  };
  entitlementsMode: EntitlementsMode;
  /** Signing in to the MCP server: who gives the tokens out and what for. Null: only API keys. */
  oauth: { issuer: string; resource: string } | null;
  /** Null: this server mails no sign-in codes. */
  signInMail: SignInMailConfig | null;
  /** `key` null: this server cannot revoke Sign in with Apple. */
  appleSignIn: { key: AppleSigningKey | null; clientIds: string[] };
  /** The stores' demo account; without both, or without the service-role key, nobody signs in so. */
  review: { email: string | null; code: string | null };
}

export interface SignInMailConfig {
  hookSecret: string;
  graph: GraphMailConfig;
}

function signInMail(env: z.infer<typeof envSchema>): SignInMailConfig | null {
  const {
    SEND_EMAIL_HOOK_SECRET: hookSecret,
    MS_GRAPH_TENANT_ID: tenantId,
    MS_GRAPH_CLIENT_ID: clientId,
    MS_GRAPH_CLIENT_SECRET: clientSecret,
    MAIL_SENDER_MAILBOX: senderMailbox,
    MAIL_FROM_ADDRESS: fromAddress,
  } = env;
  if (hookSecret && tenantId && clientId && clientSecret && senderMailbox && fromAddress) {
    return { hookSecret, graph: { tenantId, clientId, clientSecret, senderMailbox, fromAddress } };
  }
  if (hookSecret || tenantId || clientId || clientSecret || senderMailbox || fromAddress) {
    throw new Error(
      'Sign-in mail needs SEND_EMAIL_HOOK_SECRET, MS_GRAPH_TENANT_ID, MS_GRAPH_CLIENT_ID, ' +
        'MS_GRAPH_CLIENT_SECRET, MAIL_SENDER_MAILBOX and MAIL_FROM_ADDRESS, or none of them',
    );
  }
  return null;
}

function appleSignIn(env: z.infer<typeof envSchema>): Config['appleSignIn'] {
  const { APPLE_TEAM_ID: teamId, APPLE_KEY_ID: keyId, APPLE_PRIVATE_KEY: privateKey } = env;
  const clientIds = env.APPLE_CLIENT_IDS;
  if (teamId && keyId && privateKey) return { key: { teamId, keyId, privateKey }, clientIds };
  if (teamId || keyId || privateKey) {
    throw new Error(
      'Sign in with Apple needs APPLE_TEAM_ID, APPLE_KEY_ID and APPLE_PRIVATE_KEY, or none of them',
    );
  }
  return { key: null, clientIds };
}

function oauth(env: z.infer<typeof envSchema>): Config['oauth'] {
  const { PUBLIC_API_URL: api, PUBLIC_MCP_URL: mcp } = env;
  if (api === undefined || mcp === undefined) return null;
  return { issuer: api.replace(/\/+$/, ''), resource: mcp.replace(/\/+$/, '') };
}

function databaseSsl(env: z.infer<typeof envSchema>): DatabaseSsl {
  if (env.DATABASE_CA_CERT || env.DATABASE_CA_CERT_PATH) {
    return { mode: 'verify', caCert: env.DATABASE_CA_CERT, caCertPath: env.DATABASE_CA_CERT_PATH };
  }
  if (env.DATABASE_SSL_INSECURE === 'true') return { mode: 'insecure' };
  if (env.NODE_ENV === 'production') {
    throw new Error(
      'Production needs DATABASE_CA_CERT (or DATABASE_CA_CERT_PATH) for database TLS',
    );
  }
  return { mode: 'default' };
}

/** Reads and checks the environment; a server with a wrong configuration does not start. */
export function loadConfig(source: NodeJS.ProcessEnv = process.env): Config {
  // `NAME=` in a .env file (as in .env.example) means "not set", not an empty value.
  const set = Object.fromEntries(Object.entries(source).filter(([, value]) => value !== ''));
  const env = envSchema.parse(set);
  const supabaseUrl = env.SUPABASE_URL.replace(/\/+$/, '');
  const supabaseInternalUrl = env.SUPABASE_INTERNAL_URL?.replace(/\/+$/, '') ?? supabaseUrl;
  return {
    env: set,
    port: env.PORT,
    host: env.HOST,
    logLevel: env.LOG_LEVEL,
    databaseUrl: env.DATABASE_URL,
    databaseSsl: databaseSsl(env),
    supabaseUrl,
    supabaseInternalUrl,
    jwtIssuer: env.SUPABASE_JWT_ISSUER ?? `${supabaseUrl}/auth/v1`,
    jwksUrl: env.SUPABASE_JWKS_URL ?? `${supabaseInternalUrl}/auth/v1/.well-known/jwks.json`,
    jwtSecret: env.SUPABASE_JWT_SECRET,
    corsOrigins: env.CORS_ORIGINS,
    webUrl: env.PUBLIC_WEB_URL.replace(/\/+$/, ''),
    sync: { pushMaxRows: env.SYNC_PUSH_MAX_ROWS, pullMaxRows: env.SYNC_PULL_MAX_ROWS },
    rateLimit: {
      perKeyPerMinute: env.RATE_LIMIT_KEY_PER_MINUTE,
      perUserPerMinute: env.RATE_LIMIT_USER_PER_MINUTE,
      publicPerMinute: env.PUBLIC_RATE_LIMIT_PER_MINUTE,
    },
    trustProxy: env.TRUST_PROXY === 'true',
    apiKeys: { maxPerUser: env.API_KEYS_MAX_PER_USER },
    exerciseLibraryPath: env.EXERCISE_LIBRARY_PATH,
    planCatalog: { path: env.PLAN_CATALOG_PATH, ownerUserIds: env.PLAN_CATALOG_OWNER_IDS },
    serviceRoleKey: env.SUPABASE_SERVICE_ROLE_KEY,
    commit: env.RENDER_GIT_COMMIT ?? null,
    instance: {
      name: env.INSTANCE_NAME,
      publishableKey: env.SUPABASE_PUBLISHABLE_KEY ?? null,
      authProviders: [...new Set(env.AUTH_PROVIDERS)],
      mcpUrl: env.PUBLIC_MCP_URL?.replace(/\/+$/, '') ?? null,
      sourceUrl: env.SOURCE_URL ?? null,
    },
    entitlementsMode: env.ENTITLEMENTS_MODE,
    oauth: oauth(env),
    signInMail: signInMail(env),
    appleSignIn: appleSignIn(env),
    review: { email: env.REVIEW_EMAIL ?? null, code: env.REVIEW_LOGIN_CODE ?? null },
  };
}
