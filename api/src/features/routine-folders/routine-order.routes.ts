import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { rowId } from '../../model/primitives.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import type { RoutineOrderService } from './routine-order.service.js';

const shelf = z
  .object({
    folder_ids: z.array(rowId).max(500).describe('The folders in their order'),
    routines: z
      .array(z.object({ id: rowId, folder_id: rowId.nullable() }))
      .max(2000)
      .describe('The routines in their order, each with its folder or null for none'),
  })
  .meta({ id: 'RoutineShelf' });

export function registerRoutineOrderRoutes(app: FastifyInstance, service: RoutineOrderService) {
  app.withTypeProvider<ZodTypeProvider>().put(
    '/v1/routines/order',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        tags: ['routines'],
        security,
        operationId: 'arrangeRoutines',
        summary:
          'Put the folders and the routines in order, moving routines between folders; what is left out stays after the rest',
        body: shelf,
        response: { 200: shelf, ...authErrors },
      },
    },
    (request) => service.arrange(currentUser(request).id, request.body),
  );
}
