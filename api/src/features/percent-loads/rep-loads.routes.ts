import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { rowId } from '../../model/primitives.js';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import type { RepLoadsService } from './rep-loads.service.js';

const repLoads = z
  .object({
    loads: z
      .array(z.object({ reps: z.number().int(), weight: z.number().describe('Kilograms') }))
      .describe('For 1 to 12 reps, by Epley, each the nearest weight that can be loaded'),
  })
  .meta({ id: 'RepLoads' });

export function registerRepLoadsRoutes(app: FastifyInstance, service: RepLoadsService): void {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/exercises/:id/loads',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['exercises'],
        operationId: 'loadsForReps',
        summary:
          'What to load for 1 to 12 reps of an exercise at a one-rep max, by the gym trained at, the plates and the step of the settings',
        security,
        params: z.object({ id: rowId }),
        querystring: z.object({
          one_rep_max: z.coerce.number().positive().max(2000).describe('Kilograms'),
        }),
        response: { 200: repLoads, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => {
      const { params, query } = request;
      const loads = await service.loads(currentUser(request).id, params.id, query.one_rep_max);
      if (loads === null) throw new ApiError(404, 'not_found', 'No such exercise');
      return { loads };
    },
  );
}
