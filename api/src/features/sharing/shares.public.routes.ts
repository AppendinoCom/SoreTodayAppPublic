import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { perAddressLimit, type AddressLimitOptions } from '../../plugins/address-limit.js';
import { problemSchema } from '../../plugins/problem.schemas.js';
import { publicShare, publicShareSummary } from './shares.schemas.js';
import type { PublicSharesService } from './shares.public.js';

/** Cached by browsers and proxies for a minute: a revoked share may show that long, no longer. */
const CACHE = 'public, max-age=60';

/** Shared plans read by anyone, no one signed in (ADR 0004), limited per address. */
export function registerPublicSharesRoutes(
  app: FastifyInstance,
  service: PublicSharesService,
  options: AddressLimitOptions,
): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const limit = perAddressLimit(options);
  const base = { tags: ['sharing'] };
  const errors = { 400: problemSchema, 404: problemSchema, 429: problemSchema };

  typed.get(
    '/v1/public/shares',
    {
      onRequest: [limit],
      schema: {
        ...base,
        operationId: 'listPublicShares',
        summary: 'The public library: listed shares, newest first, no sign-in',
        querystring: z.object({
          q: z.string().max(200).optional().describe('Words in the name or the author'),
          cursor: z.string().max(200).optional().describe('`next_cursor` of the page before'),
          limit: z.coerce.number().int().min(1).max(50).default(20),
        }),
        response: {
          200: z.object({
            shares: z.array(publicShareSummary),
            next_cursor: z.string().nullable(),
          }),
          ...errors,
        },
      },
    },
    async (request, reply) => {
      reply.header('cache-control', CACHE);
      return service.library(request.query);
    },
  );

  typed.get(
    '/v1/public/shares/:slug',
    {
      onRequest: [limit],
      schema: {
        ...base,
        operationId: 'getPublicShare',
        summary: 'A shared plan by the slug of its link, no sign-in; a revoked one is not found',
        params: z.object({ slug: z.string().max(40) }),
        response: { 200: publicShare, ...errors },
      },
    },
    async (request, reply) => {
      const share = await service.get(request.params.slug);
      reply.header('cache-control', CACHE);
      return share;
    },
  );
}
