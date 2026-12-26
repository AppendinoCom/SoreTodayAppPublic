import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { programDocument } from '../../model/documents.js';
import { checkPercents } from '../../model/percent-check.js';
import { rowId } from '../../model/primitives.js';
import { programResource } from '../../model/resources.js';
import { ProgramIdTakenError, type ProgramWritesService } from './programs.write.service.js';

const newProgramBody = z
  .object({
    document: programDocument.describe(
      'The whole program document; its `id` is the row id and its `name` the row name',
    ),
  })
  .superRefine(checkPercents)
  .meta({ id: 'NewProgram' });

const programChangeBody = z
  .object({
    name: z.string().trim().min(1).max(500).optional(),
    document: programDocument.optional().describe('The whole program document, from now on'),
    weeks_from: z
      .array(z.number().int().min(1).nullable())
      .max(200)
      .optional()
      .describe(
        'For each week of the document, the number it had before the edit, null for a new one. ' +
          "The lifter's changes go with their week; without it every week is taken to be where " +
          'it was',
      ),
  })
  .refine((body) => body.name !== undefined || body.document !== undefined, {
    message: 'Give a name or a document',
  })
  .superRefine(checkPercents)
  .meta({ id: 'ProgramChange' });

const params = z.object({ id: rowId });
const base = { tags: ['programs'], security };
const writeErrors = { ...authErrors, 404: problemSchema, 409: problemSchema };

const found = <T>(program: T | null): T => {
  if (program === null) throw new ApiError(404, 'not_found', 'No such program');
  return program;
};

function registerCreateRoute(app: FastifyInstance, service: ProgramWritesService): void {
  app.withTypeProvider<ZodTypeProvider>().post(
    '/v1/programs',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'createProgram',
        summary: 'Create a program; its document carries the id',
        body: newProgramBody,
        response: { 201: programResource, ...writeErrors },
      },
    },
    async (request, reply) => {
      try {
        return reply.status(201).send(await service.create(currentUser(request).id, request.body));
      } catch (error) {
        if (error instanceof ProgramIdTakenError)
          throw new ApiError(409, 'id_taken', 'A program with this id exists');
        throw error;
      }
    },
  );
}

function registerChangeAndDeleteRoutes(app: FastifyInstance, service: ProgramWritesService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };

  typed.patch(
    '/v1/programs/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'changeProgram',
        summary: 'Change a program: rename it or replace its whole document',
        description:
          'A day with a workout stays in the program (`trained_day`) and a week trained in the ' +
          'current cycle keeps its number (`trained_week`), so the log stays with them.',
        params,
        body: programChangeBody,
        response: { 200: programResource, ...writeErrors },
      },
    },
    async (request) =>
      found(await service.change(currentUser(request).id, request.params.id, request.body)),
  );

  typed.delete(
    '/v1/programs/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'deleteProgram',
        summary: 'Delete a program with its run and changes; workouts keep their own copy',
        description:
          'Answers 409 `program_is_active` for the program being followed: stop it first.',
        params,
        response: { 204: z.null(), ...writeErrors },
      },
    },
    async (request, reply) => {
      if (!(await service.remove(currentUser(request).id, request.params.id)))
        throw new ApiError(404, 'not_found', 'No such program');
      return reply.status(204).send(null);
    },
  );
}

export function registerProgramWritesRoutes(
  app: FastifyInstance,
  service: ProgramWritesService,
): void {
  registerCreateRoute(app, service);
  registerChangeAndDeleteRoutes(app, service);
}
