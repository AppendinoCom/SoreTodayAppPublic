import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ENTITLEMENTS_MODES, type EntitlementsMode } from '../../model/capabilities.js';

/** The contract version the app checks; raise it only for a change old apps cannot follow. */
export const API_VERSION = 1;

export const AUTH_PROVIDERS = ['email', 'apple', 'google'] as const;
export type AuthProvider = (typeof AUTH_PROVIDERS)[number];

/** What the server says about itself; built once from the configuration, never from a request. */
export interface InstanceSettings {
  name: string;
  commit: string | null;
  authUrl: string;
  publishableKey: string | null;
  providers: AuthProvider[];
  webUrl: string;
  mcpUrl: string | null;
  /** The MCP server takes a sign-in in the browser, not only API keys (ADR 0008). */
  mcpSignIn: boolean;
  sourceUrl: string | null;
  entitlementsMode: EntitlementsMode;
}

export const instanceResource = z
  .object({
    name: z.string().describe('Shown to the lifter before they sign in here'),
    api_version: z.number().int(),
    commit: z.string().nullable(),
    auth: z.object({
      kind: z.literal('supabase'),
      url: z.string(),
      publishable_key: z
        .string()
        .nullable()
        .describe(
          'Public by design; null when the operator has not set it (no sign-in from the app)',
        ),
      providers: z.array(z.enum(AUTH_PROVIDERS)),
    }),
    urls: z.object({
      web: z.string(),
      mcp: z.string().nullable(),
      account: z.string().describe('Where a lifter manages the account on this instance'),
      source: z.string().nullable().describe('Source code of the running version (AGPL-3.0 §13)'),
    }),
    mcp_sign_in: z
      .boolean()
      .describe('An app connects to the MCP server by signing in; otherwise it needs an API key'),
    entitlements: z.object({ mode: z.enum(ENTITLEMENTS_MODES) }),
  })
  .meta({ id: 'Instance' });

export function instanceDocument(settings: InstanceSettings): z.output<typeof instanceResource> {
  return {
    name: settings.name,
    api_version: API_VERSION,
    commit: settings.commit,
    auth: {
      kind: 'supabase',
      url: settings.authUrl,
      publishable_key: settings.publishableKey,
      providers: settings.providers,
    },
    urls: {
      web: settings.webUrl,
      mcp: settings.mcpUrl,
      account: `${settings.webUrl}/profile/sync`,
      source: settings.sourceUrl,
    },
    mcp_sign_in: settings.mcpSignIn,
    entitlements: { mode: settings.entitlementsMode },
  };
}

/**
 * `GET /v1/instance` (ADR 0003): no sign-in, no secrets, cacheable. The app reads it to connect to
 * a server it was not built for; the web reads the name and the source link.
 */
export function registerInstanceRoutes(app: FastifyInstance, settings: InstanceSettings): void {
  const document = instanceDocument(settings);
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/instance',
    {
      schema: {
        tags: ['system'],
        operationId: 'getInstance',
        summary: 'Who this server is and how to sign in to it',
        response: { 200: instanceResource },
      },
    },
    async (_request, reply) => {
      void reply.header('cache-control', 'public, max-age=300');
      return document;
    },
  );
}
