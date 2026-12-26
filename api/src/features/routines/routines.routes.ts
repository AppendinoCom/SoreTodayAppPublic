import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { rowId } from '../../model/primitives.js';
import { routineResource } from '../../model/resources.js';
import type { RoutinesService } from './routines.service.js';

export function registerRoutinesRoutes(app: FastifyInstance, service: RoutinesService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();

  typed.get(
    '/v1/routines',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['routines'],
        operationId: 'listRoutines',
        summary: "The lifter's routines outside programs, in their order",
        security,
        response: { 200: z.object({ routines: z.array(routineResource) }), ...authErrors },
      },
    },
    async (request) => ({ routines: await service.list(currentUser(request).id) }),
  );

  typed.get(
    '/v1/routines/:id',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['routines'],
        operationId: 'getRoutine',
        summary: 'One routine',
        security,
        params: z.object({ id: rowId }),
        response: { 200: routineResource, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => {
      const routine = await service.get(currentUser(request).id, request.params.id);
      if (routine === null) throw new ApiError(404, 'not_found', 'No such routine');
      return routine;
    },
  );
}
