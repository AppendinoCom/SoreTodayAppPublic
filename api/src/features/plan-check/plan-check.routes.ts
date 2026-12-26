import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { rowId } from '../../model/primitives.js';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { planCheckBody, planCheckQuery, planCheckSchema } from './plan-check.schemas.js';
import type { PlanCheckService } from './plan-check.service.js';

const WHAT =
  "Graded by the goal and experience of the training profile, the time for a session once there is one, and the plan itself: sets per muscle, days, movements, reps, session size and time, progression and lighter weeks. The app's plan check, in its words.";

const found = <T>(view: T | null, what: string): T => {
  if (view === null) throw new ApiError(404, 'not_found', `No such ${what}`);
  return view;
};

const common = { tags: ['plan'], description: WHAT, security, querystring: planCheckQuery };
const gates = (app: FastifyInstance) => [app.auth('read'), app.requires('sync')];

function registerCurrentAndDraft(app: FastifyInstance, service: PlanCheckService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();

  typed.get(
    '/v1/plan-check',
    {
      onRequest: gates(app),
      schema: {
        ...common,
        operationId: 'checkCurrentPlan',
        summary: 'How the plan the lifter follows measures up against their goal',
        response: {
          200: z.object({
            check: planCheckSchema
              .nullable()
              .describe('The program followed, else the week of routines; null without either'),
          }),
          ...authErrors,
        },
      },
    },
    async (request) => ({
      check: await service.current(currentUser(request).id, request.query.detail),
    }),
  );

  typed.post(
    '/v1/plan-check',
    {
      onRequest: gates(app),
      schema: {
        ...common,
        operationId: 'checkPlanDraft',
        summary: 'How a program or a routine nobody saved yet measures up',
        body: planCheckBody,
        response: { 200: planCheckSchema, ...authErrors },
      },
    },
    async (request) => service.draft(currentUser(request).id, request.body, request.query.detail),
  );
}

function registerSaved(app: FastifyInstance, service: PlanCheckService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const params = z.object({ id: rowId });

  typed.get(
    '/v1/routine-week/check',
    {
      onRequest: gates(app),
      schema: {
        ...common,
        operationId: 'checkRoutineWeek',
        summary: "How the lifter's week of routines measures up against their goal",
        response: { 200: planCheckSchema, ...authErrors },
      },
    },
    async (request) => service.week(currentUser(request).id, request.query.detail),
  );

  typed.get(
    '/v1/programs/:id/check',
    {
      onRequest: gates(app),
      schema: {
        ...common,
        operationId: 'checkProgram',
        summary: "How a program measures up against the lifter's goal",
        params,
        response: { 200: planCheckSchema, ...authErrors, 404: problemSchema },
      },
    },
    async (request) =>
      found(
        await service.program(currentUser(request).id, request.params.id, request.query.detail),
        'program',
      ),
  );

  typed.get(
    '/v1/routines/:id/check',
    {
      onRequest: gates(app),
      schema: {
        ...common,
        operationId: 'checkRoutine',
        summary: 'What one session of a routine can say: sets per muscle, its size and time',
        params,
        response: { 200: planCheckSchema, ...authErrors, 404: problemSchema },
      },
    },
    async (request) =>
      found(
        await service.routine(currentUser(request).id, request.params.id, request.query.detail),
        'routine',
      ),
  );
}

/** The plan check of a program, of the week of routines, of a routine, and of a draft of one. */
export function registerPlanCheckRoutes(app: FastifyInstance, service: PlanCheckService): void {
  registerCurrentAndDraft(app, service);
  registerSaved(app, service);
}
