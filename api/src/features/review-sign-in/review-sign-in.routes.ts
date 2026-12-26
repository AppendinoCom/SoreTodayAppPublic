import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { perAddressLimit, type AddressLimitOptions } from '../../plugins/address-limit.js';
import { ApiError } from '../../plugins/api-error.js';
import { OneTimeCodeError } from './one-time-codes.js';
import type { ReviewSignInService } from './review-sign-in.service.js';

export const REVIEW_SIGN_IN = '/v1/auth/review-sign-in';

const typed = z.object({ email: z.string().max(320), code: z.string().max(100) });

/**
 * The reviewers' way in; not part of the public API. Whatever does not match gets the answer of a
 * path that does not exist, as it does on a server without a review account.
 */
export function registerReviewSignInRoutes(
  app: FastifyInstance,
  service: ReviewSignInService,
  limit: AddressLimitOptions,
): void {
  const options = { onRequest: [perAddressLimit(limit)], schema: { hide: true } };
  app.post(REVIEW_SIGN_IN, options, async (request, reply) => {
    const { data } = typed.safeParse(request.body);
    if (data === undefined) return reply.callNotFound();
    try {
      const code = await service.exchange(data.email, data.code);
      if (code === null) return reply.callNotFound();
      return await reply.header('cache-control', 'no-store').send({ code });
    } catch (error) {
      if (!(error instanceof OneTimeCodeError)) throw error;
      request.log.error({ reason: error.message }, 'review sign-in: no one-time code');
      throw new ApiError(502, 'sign_in_unavailable', 'Signing in does not work right now');
    }
  });
}
