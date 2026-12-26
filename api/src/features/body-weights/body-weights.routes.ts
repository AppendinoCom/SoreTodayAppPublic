import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { calendarDay, instant, rowId } from '../../model/primitives.js';
import { bodyWeightData } from '../../model/rows.js';
import type { BodyWeightsService } from './body-weights.service.js';

const weighIn = bodyWeightData
  .safeExtend({ id: rowId, updated_at: instant })
  .meta({ id: 'WeighIn' });

export function registerBodyWeightsRoutes(app: FastifyInstance, service: BodyWeightsService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { tags: ['body-weight'], security };

  typed.post(
    '/v1/body-weights',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'logBodyWeight',
        summary: "Log the body weight of a day in kilograms; it replaces that day's weigh-in",
        body: z.object({ day: calendarDay, kilograms: z.number().gt(0).lt(1000) }),
        response: { 200: weighIn, 201: weighIn, ...authErrors, 409: problemSchema },
      },
    },
    async (request, reply) => {
      const { weighIn: logged, created } = await service.log(currentUser(request).id, request.body);
      return reply.status(created ? 201 : 200).send(logged);
    },
  );

  typed.get(
    '/v1/body-weights',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'listBodyWeights',
        summary: 'Weigh-ins, latest day first',
        querystring: z.object({
          from: calendarDay.optional(),
          to: calendarDay.optional(),
          limit: z.coerce.number().int().min(1).max(1000).default(100),
        }),
        response: { 200: z.object({ weigh_ins: z.array(weighIn) }), ...authErrors },
      },
    },
    async (request) => ({ weigh_ins: await service.list(currentUser(request).id, request.query) }),
  );

  typed.delete(
    '/v1/body-weights/:id',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'deleteBodyWeight',
        summary: 'Delete a weigh-in',
        params: z.object({ id: rowId }),
        response: { 204: z.null(), ...authErrors, 404: problemSchema },
      },
    },
    async (request, reply) => {
      if (!(await service.remove(currentUser(request).id, request.params.id)))
        throw new ApiError(404, 'not_found', 'No such weigh-in');
      return reply.status(204).send(null);
    },
  );
}
