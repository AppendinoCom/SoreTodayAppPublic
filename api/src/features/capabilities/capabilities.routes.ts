import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { currentActor } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import {
  CAPABILITY_NAMES,
  CAPABILITY_SOURCES,
  ENTITLEMENTS_MODES,
  type CapabilityProvider,
} from './capabilities.js';

const capabilityResource = z
  .object({
    name: z
      .enum(CAPABILITY_NAMES)
      .describe(
        'sync: data on the server and the web portal; api: API keys, the public API and MCP; coach: managing clients; coach_api: the same with an API key or through MCP; publish: public links',
      ),
    granted: z.boolean(),
    source: z
      .enum(CAPABILITY_SOURCES)
      .nullable()
      .describe('Why the account has it; null when it does not'),
    until: z
      .string()
      .nullable()
      .describe('When the grant ends; null when it does not, or when a trial has not begun yet'),
  })
  .meta({ id: 'Capability' });

export const capabilitiesResource = z
  .object({
    mode: z
      .enum(ENTITLEMENTS_MODES)
      .describe(
        'open: everyone may do everything on this server; managed: each account what it has',
      ),
    capabilities: z.array(capabilityResource),
  })
  .meta({ id: 'AccountCapabilities' });

/** `GET /v1/account/capabilities`: never locked, so a client can always tell what is missing. */
export function registerCapabilitiesRoutes(
  app: FastifyInstance,
  provider: CapabilityProvider,
): void {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/account/capabilities',
    {
      onRequest: [app.auth('read'), app.requires()],
      schema: {
        tags: ['account'],
        operationId: 'getAccountCapabilities',
        summary:
          'What this account may do on this server; clients show, hide or disable features by it',
        security,
        response: { 200: capabilitiesResource, ...authErrors },
      },
    },
    async (request) => ({
      mode: provider.mode,
      capabilities: await provider.of(currentActor(request).id),
    }),
  );
}
