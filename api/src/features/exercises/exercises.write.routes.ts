import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { parseInstant } from '../../engine/sync/instant.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { instant, rowId } from '../../model/primitives.js';
import { exerciseResource } from '../../model/resources.js';
import type { ExerciseWritesService } from './exercises.write.service.js';

const muscles = z.array(z.string().trim().min(1).max(200)).max(50);
const fields = {
  primary_muscles: muscles.optional().describe('Muscle names as the library spells them'),
  secondary_muscles: muscles.optional(),
  equipment: z.array(z.string().trim().min(1).max(200)).max(50).optional(),
  input_mode: z
    .enum(['numeric', 'text', 'time', 'distance'])
    .nullable()
    .optional()
    .describe(
      'How its sets are logged by default: weight and reps (numeric, also null), a load in words, ' +
        'time, or time and distance',
    ),
  note: z.string().max(5000).nullable().optional().describe('Null or blank for none'),
  video_url: z.url().max(2000).nullable().optional().describe('A link to a video of it'),
};

const newExerciseBody = z
  .object({
    id: rowId.optional().describe('Made by the server when left out'),
    name: z.string().trim().min(1).max(500),
    ...fields,
  })
  .meta({ id: 'NewExercise' });

const exerciseChangeBody = z
  .object({
    name: z.string().trim().min(1).max(500).optional(),
    ...fields,
    is_archived: z.boolean().optional().describe('An archived exercise leaves the lists'),
  })
  .meta({ id: 'ExerciseChange' });

const writeErrors = { ...authErrors, 404: problemSchema, 409: problemSchema };

export function registerExerciseWritesRoutes(app: FastifyInstance, service: ExerciseWritesService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { tags: ['exercises'], security };
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };

  typed.post(
    '/v1/exercises',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'createExercise',
        summary: 'Create an exercise of your own, to use in routines and workouts',
        body: newExerciseBody,
        response: { 201: exerciseResource, ...writeErrors },
      },
    },
    async (request, reply) =>
      reply.status(201).send(await service.create(currentUser(request).id, request.body)),
  );

  typed.patch(
    '/v1/exercises/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'changeExercise',
        summary:
          'Change or archive an exercise of your own; any other takes only another `video_url`',
        params: z.object({ id: rowId }),
        body: exerciseChangeBody,
        response: { 200: exerciseResource, ...writeErrors },
      },
    },
    async (request) => {
      const changed = await service.change(
        currentUser(request).id,
        request.params.id,
        request.body,
      );
      if (changed === null) throw new ApiError(404, 'not_found', 'No such exercise');
      return changed;
    },
  );
  registerPairingRoutes(app, service);
}

/** What any exercise can be told besides its own fields: its library twin and where it counts from. */
function registerPairingRoutes(app: FastifyInstance, service: ExerciseWritesService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { tags: ['exercises'], security, params: z.object({ id: rowId }) };
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  const notThere = () => new ApiError(404, 'not_found', 'No such exercise');

  typed.put(
    '/v1/exercises/:id/library',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'pairExercise',
        summary:
          'Say which library exercise an own or a program one is: its picture, steps and what it lacks come from there',
        body: z.object({
          exercise_id: rowId
            .nullable()
            .describe('`lib.<id>`, or an exercise paired with one; null takes the pairing back'),
        }),
        response: { 200: exerciseResource, ...writeErrors },
      },
    },
    async (request) => {
      const { id } = request.params;
      const paired = await service.pair(currentUser(request).id, id, request.body.exercise_id);
      if (paired === null) throw notThere();
      return paired;
    },
  );

  const reference = z.object({ counts_from: instant.nullable() }).meta({ id: 'ProgressReference' });
  typed.put(
    '/v1/exercises/:id/reference',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'setProgressReference',
        summary: 'Count the workouts of an exercise for tips from a moment on, or all of them',
        body: reference,
        response: { 200: reference, ...writeErrors },
      },
    },
    async (request) => {
      const { counts_from: written } = request.body;
      const from = written === null ? null : parseInstant(written);
      if (!(await service.countFrom(currentUser(request).id, request.params.id, from)))
        throw notThere();
      return { counts_from: from };
    },
  );
}
