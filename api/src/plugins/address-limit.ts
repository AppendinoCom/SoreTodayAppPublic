import type { FastifyReply, FastifyRequest } from 'fastify';
import { createRateLimiter } from '../engine/limits/rate-limit.js';
import { ApiError } from './api-error.js';

export interface AddressLimitOptions {
  /** Requests per minute and client address. */
  perMinute: number;
  nowMs?: () => number;
}

/** An `onRequest` hook for routes without a sign-in: each address may make `perMinute` a minute. */
export function perAddressLimit(options: AddressLimitOptions) {
  const limiter = createRateLimiter(options.perMinute, 60_000);
  const nowMs = options.nowMs ?? Date.now;
  return async (request: FastifyRequest, reply: FastifyReply) => {
    const check = limiter.take(request.ip, nowMs());
    if (check.allowed) return;
    reply.header('retry-after', String(Math.ceil(check.retryAfterMs / 1000)));
    throw new ApiError(429, 'rate_limited', 'Too many requests; try again later');
  };
}
