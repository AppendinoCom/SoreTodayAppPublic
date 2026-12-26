import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { withoutReadiness } from '../../engine/coaching/health-redaction.js';
import { actsForClient, currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { calendarDay, rowId } from '../../model/primitives.js';
import { workoutResource } from '../../model/resources.js';
import type { WorkoutsService } from './workouts.service.js';

const listQuery = z.object({
  limit: z.coerce.number().int().min(1).max(100).default(20),
  before: z.string().max(400).optional().describe('`next` of the previous page'),
  from: calendarDay.optional().describe("The first of the lifter's days to list"),
  to: calendarDay.optional().describe('The last day to list'),
});

const listResponse = z
  .object({
    workouts: z.array(workoutResource),
    next: z.string().nullable().describe('Pass as `before` for the next page; null at the end'),
  })
  .meta({ id: 'WorkoutPage' });

export function registerWorkoutsRoutes(app: FastifyInstance, service: WorkoutsService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();

  typed.get(
    '/v1/workouts',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['workouts'],
        operationId: 'listWorkouts',
        summary: 'Workouts with their exercises and sets, latest first',
        security,
        querystring: listQuery,
        response: { 200: listResponse, ...authErrors },
      },
    },
    async (request) => {
      const page = await service.list(currentUser(request).id, request.query);
      if (!actsForClient(request)) return page;
      return { ...page, workouts: page.workouts.map(withoutReadiness) };
    },
  );

  typed.get(
    '/v1/workouts/:id',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['workouts'],
        operationId: 'getWorkout',
        summary: 'One workout with its exercises and sets',
        security,
        params: z.object({ id: rowId }),
        response: { 200: workoutResource, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => {
      const workout = await service.get(currentUser(request).id, request.params.id);
      if (workout === null) throw new ApiError(404, 'not_found', 'No such workout');
      return actsForClient(request) ? withoutReadiness(workout) : workout;
    },
  );
}
