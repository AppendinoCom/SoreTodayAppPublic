import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { adaptedDayOffer, programDayQuery, startProgramDayBody } from './program-day.schemas.js';
import type { ProgramDayService } from './program-day.service.js';
import { started } from './smart-workout.schemas.js';

const base = { tags: ['smart workout'], security };
const errors = { ...authErrors, 400: problemSchema, 404: problemSchema };

/** Today's program day, adapted to the gym the lifter is in. */
export function registerProgramDayRoutes(app: FastifyInstance, service: ProgramDayService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/smart-workout/program-day',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getAdaptedProgramDay',
        summary: 'The program day up next made fit for the gym: the same sets, other exercises',
        querystring: programDayQuery,
        response: { 200: adaptedDayOffer, ...errors },
      },
    },
    async (request) => ({ offer: await service.offer(currentUser(request).id, request.query) }),
  );
  typed.post(
    '/v1/smart-workout/program-day/start',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'startAdaptedProgramDay',
        summary: 'Start a program day with other exercises in some of its slots, this once',
        description:
          'The program itself stays as it is. The day of a paused program becomes a workout of its own, so the program does not move.',
        body: startProgramDayBody,
        response: { 201: started, ...errors, 409: problemSchema },
      },
    },
    async (request, reply) => {
      const id = await service.start(currentUser(request).id, request.body);
      return reply.code(201).send({ workout_id: id });
    },
  );
}
