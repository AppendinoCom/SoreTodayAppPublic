import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { rowId } from '../../../model/primitives.js';
import { ApiError } from '../../../plugins/api-error.js';
import { currentUser } from '../../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../../plugins/problem.schemas.js';
import { workoutSummary } from './summary.schemas.js';
import type { WorkoutSummaryService } from './summary.service.js';

const base = { tags: ['workouts'], security };
const params = z.object({ id: rowId });
const errors = { ...authErrors, 404: problemSchema };
const kept = z.object({ routine_id: rowId });

const found = <T>(value: T | null): T => {
  if (value === null) throw new ApiError(404, 'not_found', 'No such workout');
  return value;
};

/** What a workout came to, and keeping it as a routine. */
export function registerWorkoutSummaryRoutes(app: FastifyInstance, service: WorkoutSummaryService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();

  typed.get(
    '/v1/workouts/:id/summary',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getWorkoutSummary',
        summary: 'What a workout came to: totals, records, sets per muscle, the time before',
        params,
        response: { 200: workoutSummary, ...errors },
      },
    },
    async (request) => found(await service.summary(currentUser(request).id, request.params.id)),
  );

  typed.post(
    '/v1/workouts/:id/routine',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'saveWorkoutAsRoutine',
        summary: 'Keep a workout outside a program as a new routine',
        params,
        body: z.object({ name: z.string().trim().min(1).max(200) }),
        response: { 201: kept, ...errors, 409: problemSchema },
      },
    },
    async (request, reply) => {
      const { id } = currentUser(request);
      const saved = await service.saveAsRoutine(id, request.params.id, request.body.name);
      return reply.code(201).send({ routine_id: found(saved) });
    },
  );

  typed.put(
    '/v1/workouts/:id/routine',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'updateRoutineFromWorkout',
        summary: 'Bring the routine a workout was trained from up to what was done in it',
        params,
        response: { 200: kept, ...errors, 409: problemSchema },
      },
    },
    async (request) => ({
      routine_id: found(await service.updateRoutine(currentUser(request).id, request.params.id)),
    }),
  );
}
