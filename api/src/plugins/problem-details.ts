import type { FastifyError, FastifyInstance } from 'fastify';
import { hasZodFastifySchemaValidationErrors } from 'fastify-type-provider-zod';
import { RowConflictError } from '../db/row-writer.js';
import { ApiError } from './api-error.js';

/** Error format of the whole API: RFC 9457 `application/problem+json` with a machine-readable `code`. */
export interface ProblemDetails {
  type: string;
  title: string;
  status: number;
  code: string;
  request_id: string;
  [extension: string]: unknown;
}

const PROBLEM_CONTENT_TYPE = 'application/problem+json';

function describe(error: FastifyError): { status: number; code: string } {
  if (error instanceof ApiError) return { status: error.status, code: error.code };
  if (error instanceof RowConflictError) return { status: 409, code: 'conflict' };
  if (hasZodFastifySchemaValidationErrors(error)) return { status: 400, code: 'validation_failed' };
  const status = error.statusCode ?? 500;
  if (status >= 500) return { status, code: 'internal_error' };
  return { status, code: error.code ? error.code.toLowerCase() : 'bad_request' };
}

/**
 * The error as it may be logged. A database error's `detail` can quote the row it failed on
 * ("Failing row contains ..."), which may be health data (ENGINEERING_STANDARDS §7), so it stays out.
 */
export function loggableError(error: Error): Error {
  if (!('detail' in error)) return error;
  const rest = Object.fromEntries(Object.entries(error).filter(([key]) => key !== 'detail'));
  return Object.assign(new Error(error.message), rest, { name: error.name, stack: error.stack });
}

export function registerProblemDetails(app: FastifyInstance): void {
  app.setErrorHandler((error: FastifyError, request, reply) => {
    const { status, code } = describe(error);
    if (status >= 500) request.log.error({ err: loggableError(error) }, 'unhandled error');
    const extensions = error instanceof ApiError ? error.extensions : {};
    const body: ProblemDetails = {
      ...extensions,
      type: `urn:soretoday:problem:${code}`,
      title: status >= 500 ? 'Internal server error' : error.message,
      status,
      code,
      request_id: request.id,
    };
    return reply.status(status).type(PROBLEM_CONTENT_TYPE).send(body);
  });

  app.setNotFoundHandler((request, reply) => {
    const body: ProblemDetails = {
      type: 'urn:soretoday:problem:not_found',
      title: 'Not found',
      status: 404,
      code: 'not_found',
      request_id: request.id,
    };
    return reply.status(404).type(PROBLEM_CONTENT_TYPE).send(body);
  });
}
