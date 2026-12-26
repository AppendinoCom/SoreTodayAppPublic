import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import {
  acceptBody,
  answerBody,
  changeBody,
  weekPlan,
  weekPlanQuery,
} from './week-planner.schemas.js';
import type { WeekPlannerService } from './week-planner.service.js';

const base = { tags: ['plan'], security };

export function registerWeekPlannerRoutes(app: FastifyInstance, service: WeekPlannerService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  typed.get(
    '/v1/week-plan',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getWeekPlan',
        summary:
          'A week of lifting, cardio and rest: what is planned, where each item stands and what the planner proposes for the rest of this week',
        querystring: weekPlanQuery,
        response: { 200: weekPlan, ...authErrors, 400: problemSchema },
      },
    },
    (request) => service.get(currentUser(request).id, request.query),
  );
  typed.post(
    '/v1/week-plan/accept',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'acceptWeekPlan',
        summary:
          "Keep the planner's proposal for the rest of this week, or plan the rest of an accepted week again; the lifter's own items stay",
        body: acceptBody,
        response: { 200: weekPlan, ...authErrors, 400: problemSchema, 409: problemSchema },
      },
    },
    (request) => service.accept(currentUser(request).id, request.body.today),
  );
  typed.post(
    '/v1/week-plan/changes',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'changeWeekPlan',
        summary: 'Move or remove an item of this week, or swap two of its days',
        body: changeBody,
        response: {
          200: weekPlan,
          ...authErrors,
          400: problemSchema,
          404: problemSchema,
          409: problemSchema,
        },
      },
    },
    (request) => service.change(currentUser(request).id, request.body.change, request.body.today),
  );
  registerAnswerRoute(app, service);
}

/** Answering what an activity that matters proposes about a day of the program. */
function registerAnswerRoute(app: FastifyInstance, service: WeekPlannerService): void {
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  app.withTypeProvider<ZodTypeProvider>().post(
    '/v1/week-plan/proposals',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'answerWeekPlanProposal',
        summary:
          'Take what an activity that matters proposes about a program day, decline it, or take the answer back',
        body: answerBody,
        response: {
          200: weekPlan,
          ...authErrors,
          400: problemSchema,
          404: problemSchema,
          409: problemSchema,
        },
      },
    },
    (request) => service.answer(currentUser(request).id, request.body),
  );
}
