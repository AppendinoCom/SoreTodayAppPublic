import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { calendarDay, rowId } from '../../model/primitives.js';
import { programRunData } from '../../model/rows.js';
import type { ProgramRunsService } from './program-runs.service.js';

const runResource = programRunData
  .safeExtend({ program_id: rowId, program_name: z.string(), updated_at: z.string() })
  .meta({ id: 'ProgramRunView' });

const startBody = z
  .object({
    program_id: rowId,
    start_day: calendarDay
      .optional()
      .describe('The day the run starts; today when left out. Stored as when it started'),
    restart: z
      .boolean()
      .optional()
      .describe(
        "Start the program's next cycle from its first day instead of going on where its run was left",
      ),
  })
  .meta({ id: 'ProgramRunStart' });

const params = z.object({ programId: rowId });
const base = { tags: ['programs'], security };
const errors = { ...authErrors, 404: problemSchema, 409: problemSchema };

function registerReadAndStart(app: FastifyInstance, service: ProgramRunsService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/program-runs',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'listProgramRuns',
        summary: 'Runs of programs: the active one first, with cycle, week, pause and pointer',
        response: { 200: z.object({ runs: z.array(runResource) }), ...authErrors },
      },
    },
    async (request) => ({ runs: await service.list(currentUser(request).id) }),
  );
  typed.post(
    '/v1/program-runs',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'startProgramRun',
        summary:
          'Follow a program: start it, switch to it where it was left, or restart it in a new cycle',
        body: startBody,
        response: { 200: runResource, ...errors },
      },
    },
    (request) => service.start(currentUser(request).id, request.body),
  );
}

function registerChanges(app: FastifyInstance, service: ProgramRunsService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  typed.patch(
    '/v1/program-runs/:programId',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'pauseProgramRun',
        summary: 'Pause the run of a program, or go on with it; one that starts later starts now',
        params,
        body: z.object({ paused: z.boolean() }).meta({ id: 'ProgramRunPause' }),
        response: { 200: runResource, ...errors },
      },
    },
    (request) =>
      service.setPaused(currentUser(request).id, request.params.programId, request.body.paused),
  );
  typed.delete(
    '/v1/program-runs/:programId',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'stopProgramRun',
        summary: 'Stop following the program; its run keeps where it was',
        params,
        response: { 204: z.null(), ...errors },
      },
    },
    async (request, reply) => {
      await service.stop(currentUser(request).id, request.params.programId);
      return reply.status(204).send(null);
    },
  );
}

function registerCycles(app: FastifyInstance, service: ProgramRunsService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  typed.post(
    '/v1/program-runs/:programId/cycles',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'startNextProgramCycle',
        summary:
          'Start the next cycle of a program from its first day; what was logged before stays in the history',
        params,
        response: { 200: runResource, ...errors },
      },
    },
    (request) => service.startNextCycle(currentUser(request).id, request.params.programId),
  );
  typed.post(
    '/v1/program-runs/:programId/restart',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'restartProgramCycle',
        summary:
          'Start the current cycle over: DELETES every workout logged in it, begun or finished, and its skips; only for the lifter themself',
        params,
        body: z
          .object({
            cycle: z
              .number()
              .int()
              .min(1)
              .describe('The cycle the run is in, to be sure which log goes'),
          })
          .meta({ id: 'ProgramCycleRestart' }),
        response: {
          200: runResource.safeExtend({ deleted_workouts: z.number().int() }),
          ...errors,
        },
      },
    },
    (request) => {
      // The log is the lifter's: a coach plans the next cycle, they do not delete this one.
      if (request.clientId !== null)
        throw new ApiError(403, 'own_only', 'Only the lifter may delete the log of their cycle');
      return service.restartCycle(
        currentUser(request).id,
        request.params.programId,
        request.body.cycle,
      );
    },
  );
}

export function registerProgramRunsRoutes(app: FastifyInstance, service: ProgramRunsService): void {
  registerReadAndStart(app, service);
  registerChanges(app, service);
  registerCycles(app, service);
}
