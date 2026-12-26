import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { COLLECTIONS } from '../../engine/sync/collections.js';
import type { Instant } from '../../engine/sync/instant.js';
import type { IncomingRow, StoredRow } from '../../engine/sync/rows.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, batchTooLargeProblemSchema, security } from '../../plugins/problem.schemas.js';
import { eraseBody, pullQuery, pullResponse, pushBody, pushResponse } from './sync.schemas.js';
import type { SyncService } from './sync.service.js';

/** The batch as the sync rules take it, collections in the order of {@link COLLECTIONS}. */
export function incomingRows(body: z.output<typeof pushBody>): IncomingRow[] {
  return COLLECTIONS.flatMap((collection) =>
    (body.rows[collection] ?? []).map((row): IncomingRow => {
      const base = { collection, id: row.id, updatedAt: row.updated_at as Instant };
      if (row.deleted) return { ...base, deleted: true };
      const whole = 'whole' in row && row.whole === true;
      return { ...base, deleted: false, data: row.data, ...(whole && { whole }) };
    }),
  );
}

export function wireRow(row: StoredRow) {
  return {
    id: row.id,
    updated_at: row.updatedAt,
    deleted: row.deleted,
    data: row.deleted ? null : { ...row.data },
  };
}

const overviewResponse = z
  .object({
    cursor: z.number().int().min(0),
    collections: z.array(
      z.object({
        collection: z.enum(COLLECTIONS),
        rows: z.number().int().min(0).describe('Live rows on the server'),
        last_updated_at: z
          .string()
          .nullable()
          .describe('Latest write of a live row, or null when the collection is empty'),
      }),
    ),
  })
  .meta({ id: 'SyncOverview' });

function registerPushRoute(app: FastifyInstance, service: SyncService): void {
  app.withTypeProvider<ZodTypeProvider>().post(
    '/v1/sync/push',
    {
      onRequest: [app.auth('session'), app.requires('sync')],
      schema: {
        tags: ['sync'],
        operationId: 'syncPush',
        summary: 'Send changed rows; the server keeps the latest write of each row',
        security,
        body: pushBody,
        response: { 200: pushResponse, ...authErrors, 413: batchTooLargeProblemSchema },
      },
    },
    async (request) => {
      const rows = incomingRows(request.body);
      const result = await service.push(currentUser(request).id, rows);
      const rejected = result.outcomes.flatMap((outcome, index) => {
        const row = rows[index];
        if (outcome.status !== 'rejected' || row === undefined) return [];
        const current = outcome.current === null ? null : wireRow(outcome.current);
        return [{ collection: row.collection, id: row.id, reason: outcome.reason, current }];
      });
      const count = (status: string) => result.outcomes.filter((o) => o.status === status).length;
      return {
        applied: count('applied'),
        unchanged: count('unchanged'),
        rejected,
        cursor: result.head,
      };
    },
  );
}

function registerEraseRoute(app: FastifyInstance, service: SyncService): void {
  app.withTypeProvider<ZodTypeProvider>().post(
    '/v1/sync/erase',
    {
      onRequest: [app.auth('session'), app.requires('sync')],
      schema: {
        tags: ['sync'],
        operationId: 'syncErase',
        summary:
          'Erases the content of what is already deleted, after a lifter deleted their history or wellness data on a device; live rows stay',
        security,
        body: eraseBody,
        response: { 204: z.null().describe('Erased'), ...authErrors },
      },
    },
    async (request, reply) => {
      await service.erase(currentUser(request).id, request.body.parts);
      return reply.code(204).send(null);
    },
  );
}

function registerPullRoutes(app: FastifyInstance, service: SyncService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();

  typed.get(
    '/v1/sync/overview',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['sync'],
        operationId: 'syncOverview',
        summary: 'What the server holds: live rows and the latest write of each collection',
        security,
        response: { 200: overviewResponse, ...authErrors },
      },
    },
    (request) => service.overview(currentUser(request).id),
  );

  typed.get(
    '/v1/sync/pull',
    {
      onRequest: [app.auth('session'), app.requires('sync')],
      schema: {
        tags: ['sync'],
        operationId: 'syncPull',
        summary: 'Rows changed since the cursor, oldest change first',
        security,
        querystring: pullQuery,
        response: { 200: pullResponse, ...authErrors },
      },
    },
    async (request) => {
      const { cursor, limit } = request.query;
      const page = await service.pull(currentUser(request).id, cursor, limit);
      const rows: Record<string, ReturnType<typeof wireRow>[]> = {};
      for (const row of page.rows)
        rows[row.collection] = [...(rows[row.collection] ?? []), wireRow(row)];
      return { rows, cursor: page.cursor, has_more: page.hasMore };
    },
  );
}

export function registerSyncRoutes(app: FastifyInstance, service: SyncService): void {
  registerPushRoute(app, service);
  registerEraseRoute(app, service);
  registerPullRoutes(app, service);
}
