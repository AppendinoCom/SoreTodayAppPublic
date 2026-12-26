import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { rowId } from '../../model/primitives.js';
import {
  programResource,
  programSummaryResource,
  programWeekResource,
} from '../../model/resources.js';
import type { ProgramsService } from './programs.service.js';

export function registerProgramsRoutes(app: FastifyInstance, service: ProgramsService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();

  typed.get(
    '/v1/programs',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['programs'],
        operationId: 'listPrograms',
        summary: "The lifter's programs with where they stand in each",
        security,
        response: { 200: z.object({ programs: z.array(programSummaryResource) }), ...authErrors },
      },
    },
    async (request) => ({ programs: await service.list(currentUser(request).id) }),
  );

  typed.get(
    '/v1/programs/:id',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['programs'],
        operationId: 'getProgram',
        summary: "One program: its document, the original, the run and the lifter's changes",
        security,
        params: z.object({ id: rowId }),
        response: { 200: programResource, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => {
      const program = await service.get(currentUser(request).id, request.params.id);
      if (program === null) throw new ApiError(404, 'not_found', 'No such program');
      return program;
    },
  );

  typed.get(
    '/v1/programs/:id/weeks/:week',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['programs'],
        operationId: 'getProgramWeek',
        summary:
          'One week of a program: its days as the lifter trains them, their changes included',
        security,
        params: z.object({ id: rowId, week: z.coerce.number().int().min(1) }),
        response: { 200: programWeekResource, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => {
      const { id, week } = request.params;
      const view = await service.week(currentUser(request).id, id, week);
      if (view === null) throw new ApiError(404, 'not_found', 'No such week of a program');
      return view;
    },
  );
}
