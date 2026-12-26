import type { FastifyInstance, FastifyRequest } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { rowId } from '../../../model/primitives.js';
import { ApiError } from '../../../plugins/api-error.js';
import { actsForClient, currentUser } from '../../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../../plugins/problem.schemas.js';
import type { AlternativesService } from './alternatives.js';
import { exerciseAlternatives } from './alternatives.schemas.js';
import {
  liveWorkoutResource,
  sheetChange,
  type LiveWorkout,
  type SheetChange,
} from './live.schemas.js';
import type { LiveWorkoutService } from './live.service.js';

const base = { tags: ['workouts'], security };
const byId = z.object({ id: rowId });
const errors = { ...authErrors, 404: problemSchema };

const found = <T>(value: T | null): T => {
  if (value === null) throw new ApiError(404, 'not_found', 'No such workout');
  return value;
};

const OF_READINESS: readonly string[] = ['readinessHold', 'readinessLighter'];

/** The workout as the caller may see it: a coach gets nothing that tells the day's Readiness. */
function shown(request: FastifyRequest, workout: LiveWorkout): LiveWorkout {
  if (!actsForClient(request)) return workout;
  const exercises = workout.exercises.map((exercise) => ({
    ...exercise,
    lines: exercise.lines.map((line) =>
      line.tip !== null && OF_READINESS.includes(line.tip.reason) ? { ...line, tip: null } : line,
    ),
  }));
  return { ...workout, readiness: null, exercises };
}

/** What a coach may change of a client's workout: not what the client's Readiness did to it. */
function requireCoached(changes: readonly SheetChange[]): void {
  if (changes.some(({ kind }) => kind === 'undo_readiness'))
    throw new ApiError(403, 'not_yours', 'Only the lifter takes back what their Readiness did');
}

/** Training a workout: what is going on, how it is laid out, and changing it set by set. */
export function registerLiveWorkoutRoutes(app: FastifyInstance, service: LiveWorkoutService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();

  typed.get(
    '/v1/workouts/running',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getRunningWorkout',
        summary: 'The unfinished workout started in the last 12 hours, on any device',
        response: {
          200: z.object({ workout: liveWorkoutResource.nullable() }),
          ...authErrors,
        },
      },
    },
    async (request) => {
      const running = await service.running(currentUser(request).id);
      return { workout: running && shown(request, running) };
    },
  );

  typed.get(
    '/v1/workouts/:id/sheet',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getWorkoutSheet',
        summary: 'A workout laid out to be trained: its plan, every set, what was done last time',
        params: byId,
        response: { 200: liveWorkoutResource, ...errors },
      },
    },
    async (request) =>
      shown(request, found(await service.sheet(currentUser(request).id, request.params.id))),
  );

  typed.post(
    '/v1/workouts/:id/sheet/changes',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'changeWorkoutSheet',
        summary: 'Log, add, remove or skip sets and exercises of a workout, by their place in it',
        description:
          'Changes are applied in order, all or none. Each says what the workout should be like ' +
          'afterwards, so sending one again after a lost answer changes nothing.',
        params: byId,
        body: z.object({ changes: z.array(sheetChange).min(1).max(100) }),
        response: { 200: liveWorkoutResource, ...errors, 409: problemSchema },
      },
    },
    async (request) => {
      const { params, body } = request;
      if (actsForClient(request)) requireCoached(body.changes);
      const workout = await service.change(currentUser(request).id, params.id, body.changes);
      return shown(request, found(workout));
    },
  );
}

/** What an exercise of a workout can be swapped for. */
export function registerAlternativesRoute(app: FastifyInstance, service: AlternativesService) {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/workouts/:id/alternatives',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getExerciseAlternatives',
        summary: 'What to do in a slot of a workout instead of its exercise, by plan and by gym',
        params: byId,
        querystring: z.object({ slot_id: rowId }),
        response: { 200: exerciseAlternatives, ...errors },
      },
    },
    async (request) =>
      found(await service.of(currentUser(request).id, request.params.id, request.query.slot_id)),
  );
}
