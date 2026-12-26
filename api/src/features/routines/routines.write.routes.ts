import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { choiceScaleDocument, plannedSetDocument } from '../../model/documents.js';
import { checkPercents } from '../../model/percent-check.js';
import { rowId } from '../../model/primitives.js';
import { routineResource } from '../../model/resources.js';
import type { RoutineWritesService } from './routines.write.service.js';

const slotInput = z
  .looseObject({
    id: rowId.optional().describe('Made by the server when left out'),
    exercise: rowId.describe("`lib.<id>` for a library exercise, or one of the lifter's own"),
    warmups: z.array(plannedSetDocument).optional(),
    sets: z.array(plannedSetDocument).optional(),
    input: z
      .enum(['numeric', 'time', 'text', 'distance', 'choice'])
      .optional()
      .describe('How its sets are logged; weight and reps when left out'),
    choices: choiceScaleDocument
      .optional()
      .describe("With `input: choice`, the values a set's load is picked from"),
    percentOf: rowId
      .nullable()
      .optional()
      .describe(
        'Id of the exercise whose one-rep max the `percent` of the sets counts from; the exercise of the slot when left out',
      ),
  })
  .describe(
    'A slot as the app writes it: planned sets `{ "x": 3, "reps": "8-10", "rir": 2, "rest": 120 }`, or by weight `{ "x": 3, "reps": "5", "percent": "75-80" }`; other fields are kept',
  )
  .meta({ id: 'SlotInput' });

const progression = z
  .string()
  .max(40)
  .nullable()
  .optional()
  .describe('Progression rule of the routine (e.g. linear, double); null or none for none');

const note = z
  .string()
  .max(2000)
  .nullable()
  .optional()
  .describe("The lifter's note, shown at the top of each workout of it; null or blank for none");

const effort = z
  .enum(['on', 'off'])
  .nullable()
  .optional()
  .describe("Whether its workouts ask for effort: on, off, or null to follow the lifter's setting");

const newRoutineBody = z
  .object({
    id: rowId.optional(),
    name: z.string().trim().min(1).max(500),
    slots: z.array(slotInput).max(100).optional(),
    progression,
    note,
    effort,
    folder_id: rowId.nullable().optional().describe('The folder to file it in; none when left out'),
    origin: z
      .string()
      .min(1)
      .max(200)
      .optional()
      .describe(
        'The `origin` of the routine this is a copy of, so it stays known where it came from',
      ),
  })
  .superRefine(checkPercents)
  .meta({ id: 'NewRoutine' });

const routineChangeBody = z
  .object({
    name: z.string().trim().min(1).max(500).optional(),
    slots: z.array(slotInput).max(100).optional(),
    progression,
    note,
    effort,
    sort_order: z.number().int().min(0).optional(),
    folder_id: rowId.nullable().optional().describe('Another folder, or null for none'),
  })
  .superRefine(checkPercents)
  .meta({ id: 'RoutineChange' });

const writeErrors = { ...authErrors, 404: problemSchema, 409: problemSchema };

const found = <T>(routine: T | null): T => {
  if (routine === null) throw new ApiError(404, 'not_found', 'No such routine');
  return routine;
};

export function registerRoutineWritesRoutes(app: FastifyInstance, service: RoutineWritesService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { tags: ['routines'], security };
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };

  typed.post(
    '/v1/routines',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'createRoutine',
        summary: 'Create a routine; it goes to the end of the list',
        body: newRoutineBody,
        response: { 201: routineResource, ...writeErrors },
      },
    },
    async (request, reply) =>
      reply.status(201).send(await service.create(currentUser(request).id, request.body)),
  );

  typed.patch(
    '/v1/routines/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'changeRoutine',
        summary:
          'Change a routine: name, slots (replaced whole), progression, place in the list or folder',
        params: z.object({ id: rowId }),
        body: routineChangeBody,
        response: { 200: routineResource, ...writeErrors },
      },
    },
    async (request) =>
      found(await service.change(currentUser(request).id, request.params.id, request.body)),
  );

  typed.delete(
    '/v1/routines/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'deleteRoutine',
        summary: 'Delete a routine; workouts started from it keep their copy of the plan',
        params: z.object({ id: rowId }),
        response: { 204: z.null(), ...writeErrors },
      },
    },
    async (request, reply) => {
      if (!(await service.remove(currentUser(request).id, request.params.id)))
        throw new ApiError(404, 'not_found', 'No such routine');
      return reply.status(204).send(null);
    },
  );
}
