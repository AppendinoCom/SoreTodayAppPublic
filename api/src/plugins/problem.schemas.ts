import { z } from 'zod';
import { CAPABILITY_NAMES } from '../model/capabilities.js';

/** Zod description of {@link ProblemDetails}, used to document error responses in OpenAPI. */
export const problemSchema = z
  .object({
    type: z.string(),
    title: z.string(),
    status: z.number().int(),
    code: z.string().describe('Machine-readable error code; clients translate it to user text'),
    request_id: z.string(),
  })
  .meta({ id: 'Problem' });

export const batchTooLargeProblemSchema = problemSchema
  .extend({ code: z.literal('batch_too_large'), max_rows: z.number().int() })
  .meta({ id: 'BatchTooLargeProblem' });

/**
 * A refusal: `insufficient_scope`, `session_required`, `not_your_client`, `managed_by_coach`, or
 * `capability_required` with the capability this account lacks on this server (ADR 0002).
 */
export const forbiddenProblemSchema = problemSchema
  .extend({
    capability: z
      .enum(CAPABILITY_NAMES)
      .optional()
      .describe('With capability_required: what the account may not use on this server'),
    help_url: z
      .string()
      .optional()
      .describe('With capability_required: where the lifter sees and changes what they may use'),
  })
  .meta({ id: 'ForbiddenProblem' });

export const security = [{ bearerAuth: [] }];

/**
 * Error answers every authenticated endpoint may give: 403 for an API key without the scope (or
 * where only a session will do), 429 past the rate limit (with `Retry-After`).
 */
export const authErrors = {
  400: problemSchema,
  401: problemSchema,
  403: forbiddenProblemSchema,
  429: problemSchema,
};
