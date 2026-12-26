import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { authErrors, security } from '../../plugins/problem.schemas.js';

const access = z
  .object({
    kind: z.enum(['session', 'api_key', 'connected_app']),
    scopes: z.array(z.enum(['read', 'write'])),
    resource: z
      .string()
      .nullable()
      .describe('The address a connected app’s token is for; null for a session or a key'),
    expires_at: z.string().nullable(),
  })
  .meta({ id: 'Access' });

/** Lets the MCP server tell a good token from a dead one before it answers. */
export function registerAccessRoutes(app: FastifyInstance): void {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/access',
    {
      onRequest: [app.auth('read'), app.requires()],
      schema: {
        tags: ['system'],
        security,
        operationId: 'getAccess',
        summary: 'What the token or key of this request may do',
        response: { 200: access, ...authErrors },
      },
    },
    async ({ credential }, reply) => {
      void reply.header('cache-control', 'no-store');
      if (credential === null || credential.kind === 'limited_app')
        throw new Error('GET /v1/access without auth');
      const none = { resource: null, expires_at: null };
      if (credential.kind === 'session')
        return { kind: credential.kind, scopes: ['read' as const, 'write' as const], ...none };
      if (credential.kind === 'api_key')
        return { kind: credential.kind, scopes: credential.scopes, ...none };
      const { kind, scopes, resource, expiresAt } = credential;
      return { kind, scopes, resource, expires_at: expiresAt };
    },
  );
}
