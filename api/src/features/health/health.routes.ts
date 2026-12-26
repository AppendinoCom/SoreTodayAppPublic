import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';

const healthResponse = z.object({
  status: z.enum(['ok', 'degraded']),
  database: z.enum(['ok', 'unreachable']),
  // The git commit the running build came from (Render's RENDER_GIT_COMMIT); null when unknown.
  commit: z.string().nullable(),
});

/** Asks the database whether it answers; never throws. */
export type DatabaseProbe = () => Promise<boolean>;

/** How long the database may take to answer before the check reports it unreachable. */
export const DEFAULT_PROBE_TIMEOUT_MS = 5_000;

/** The probe's answer, or false when it has not answered within `timeoutMs`. */
export async function probeWithin(probe: DatabaseProbe, timeoutMs: number): Promise<boolean> {
  let timer: NodeJS.Timeout | undefined;
  const late = new Promise<boolean>((resolve) => {
    timer = setTimeout(() => resolve(false), timeoutMs);
  });
  try {
    return await Promise.race([probe().catch(() => false), late]);
  } finally {
    clearTimeout(timer);
  }
}

export interface HealthOptions {
  /** How long the database may take to answer. */
  timeoutMs?: number;
  /** The commit of the running build, so anyone can tell whether a deploy has `main`. */
  commit?: string | null;
}

/**
 * `GET /health` (and `HEAD`, which Fastify adds for every GET route) for Render's health check and
 * uptime monitors: no authentication, no rate limit (both live in the auth plugin, which this route
 * does not use), 200 while the database answers, 503 when it does not or is too slow. A ping is
 * logged only when it fails, so a monitor every few minutes does not fill the log.
 */
export function registerHealthRoutes(
  app: FastifyInstance,
  probe: DatabaseProbe,
  { timeoutMs = DEFAULT_PROBE_TIMEOUT_MS, commit = null }: HealthOptions = {},
): void {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/health',
    {
      logLevel: 'warn',
      schema: {
        tags: ['system'],
        operationId: 'health',
        summary: 'Liveness and the database connection',
        response: { 200: healthResponse, 503: healthResponse },
      },
    },
    async (request, reply) => {
      const database = (await probeWithin(probe, timeoutMs)) ? 'ok' : 'unreachable';
      void reply.header('cache-control', 'no-store');
      if (database === 'ok') return reply.status(200).send({ status: 'ok', database, commit });
      request.log.warn('health check: database unreachable');
      return reply.status(503).send({ status: 'degraded', database, commit });
    },
  );
}
