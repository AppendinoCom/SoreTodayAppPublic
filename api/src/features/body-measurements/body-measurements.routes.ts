import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { calendarDay, instant, rowId } from '../../model/primitives.js';
import { bodyMeasurementData, MEASUREMENT_KINDS, measurementKind } from '../../model/rows.js';
import type { BodyMeasurementsService } from './body-measurements.service.js';

const measurement = bodyMeasurementData
  .safeExtend({ id: rowId, updated_at: instant })
  .meta({ id: 'BodyMeasurement' });

const kind = z.enum(MEASUREMENT_KINDS);

/** What a client may write: a known kind, and body fat as a percentage below 100. */
const logBody = z
  .object({ day: calendarDay, kind, value: z.number().gt(0).lt(1000) })
  .refine((input) => input.kind !== 'body_fat' || input.value < 100, {
    message: 'Body fat is a percentage below 100',
    path: ['value'],
  });

const base = { tags: ['body-measurements'], security };

function registerLogRoute(app: FastifyInstance, service: BodyMeasurementsService) {
  app.withTypeProvider<ZodTypeProvider>().post(
    '/v1/body-measurements',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'logBodyMeasurement',
        summary:
          "Log a body measurement (centimetres, percent for body_fat); it replaces that day's measurement of the kind",
        body: logBody,
        response: { 200: measurement, 201: measurement, ...authErrors, 409: problemSchema },
      },
    },
    async (request, reply) => {
      const { measurement: logged, created } = await service.log(
        currentUser(request).id,
        request.body,
      );
      return reply.status(created ? 201 : 200).send(logged);
    },
  );
}

export function registerBodyMeasurementsRoutes(
  app: FastifyInstance,
  service: BodyMeasurementsService,
) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  registerLogRoute(app, service);

  typed.get(
    '/v1/body-measurements',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'listBodyMeasurements',
        summary: 'Body measurements, latest day first',
        querystring: z.object({
          from: calendarDay.optional(),
          to: calendarDay.optional(),
          kind: measurementKind.optional(),
          limit: z.coerce.number().int().min(1).max(1000).default(100),
        }),
        response: { 200: z.object({ measurements: z.array(measurement) }), ...authErrors },
      },
    },
    async (request) => ({
      measurements: await service.list(currentUser(request).id, request.query),
    }),
  );

  typed.delete(
    '/v1/body-measurements/:id',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'deleteBodyMeasurement',
        summary: 'Delete a body measurement',
        params: z.object({ id: rowId }),
        response: { 204: z.null(), ...authErrors, 404: problemSchema },
      },
    },
    async (request, reply) => {
      if (!(await service.remove(currentUser(request).id, request.params.id)))
        throw new ApiError(404, 'not_found', 'No such body measurement');
      return reply.status(204).send(null);
    },
  );
}
