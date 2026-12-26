import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import type { ApiKeysService } from './api-keys.service.js';

const scope = z.enum(['read', 'write']);

const apiKey = z
  .object({
    id: z.uuid(),
    name: z.string(),
    prefix: z.string().describe('Visible start of the key, to tell keys apart'),
    scopes: z.array(scope).describe('`write` always comes with `read`'),
    created_at: z.string(),
    last_used_at: z.string().nullable().describe('Kept to within a minute'),
    revoked_at: z.string().nullable(),
  })
  .meta({ id: 'ApiKey' });

const createdKey = apiKey
  .extend({
    key: z
      .string()
      .describe('The key itself. Shown only now: store it, the server cannot show it again'),
  })
  .meta({ id: 'CreatedApiKey' });

export function registerApiKeysRoutes(app: FastifyInstance, service: ApiKeysService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { tags: ['api-keys'], security };

  typed.post(
    '/v1/api-keys',
    {
      onRequest: [app.auth('session'), app.requires('api')],
      schema: {
        ...base,
        operationId: 'createApiKey',
        summary: 'Make an API key for the public API and the MCP server (signed-in session only)',
        body: z.object({
          name: z.string().trim().min(1).max(100),
          scopes: z.array(scope).min(1).default(['read']),
        }),
        response: { 201: createdKey, ...authErrors, 409: problemSchema },
      },
    },
    async (request, reply) => {
      const created = await service.create(currentUser(request).id, request.body);
      return reply.status(201).send(created);
    },
  );

  typed.get(
    '/v1/api-keys',
    {
      onRequest: [app.auth('session'), app.requires()],
      schema: {
        ...base,
        operationId: 'listApiKeys',
        summary: "The lifter's API keys, newest first, revoked ones included",
        response: { 200: z.object({ api_keys: z.array(apiKey) }), ...authErrors },
      },
    },
    async (request) => ({ api_keys: await service.list(currentUser(request).id) }),
  );

  typed.delete(
    '/v1/api-keys/:id',
    {
      onRequest: [app.auth('session'), app.requires()],
      schema: {
        ...base,
        operationId: 'revokeApiKey',
        summary: 'Revoke an API key; it stops working at once',
        params: z.object({ id: z.uuid() }),
        response: { 204: z.null(), ...authErrors, 404: problemSchema },
      },
    },
    async (request, reply) => {
      const revoked = await service.revoke(currentUser(request).id, request.params.id);
      if (!revoked) throw new ApiError(404, 'not_found', 'No such live API key');
      return reply.status(204).send(null);
    },
  );
}
