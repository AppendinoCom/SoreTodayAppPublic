import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import type { SlotDocument } from '../../model/documents.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import {
  answerBody,
  easedBody,
  easedPlan,
  readinessToday,
  todayQuery,
} from './readiness.schemas.js';
import type { ReadinessService } from './readiness.service.js';

const base = { tags: ['wellness'], security };

/** Health data: nothing of a body or an answer is logged, and a coach never gets here. */
export function registerReadinessRoutes(app: FastifyInstance, service: ReadinessService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/wellness/readiness',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getReadinessToday',
        summary:
          "What today's Readiness asks of the plan, by the rules of the app, and the lifter's answer. The score is the phone's: a day it has not sent asks nothing",
        querystring: todayQuery,
        response: { 200: readinessToday, ...authErrors, 400: problemSchema },
      },
    },
    (request) => service.today(currentUser(request).id, request.query),
  );
  typed.put(
    '/v1/wellness/readiness/answer',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'answerReadiness',
        summary:
          "Answer what today's Readiness asks: keep the weights, go lighter, move the session to tomorrow, rest or train as planned; the day's first workout is then started that way, on whichever device",
        body: answerBody,
        response: { 200: readinessToday, ...authErrors, 400: problemSchema, 409: problemSchema },
      },
    },
    (request) => {
      const { choice, ...asked } = request.body;
      return service.answer(currentUser(request).id, choice, asked);
    },
  );
  typed.post(
    '/v1/wellness/readiness/eased',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'previewEasedPlan',
        summary:
          "What the lifter's answer to today's Readiness makes of a plan: its exercises as a workout started now would have them. Changes nothing",
        body: easedBody,
        response: { 200: easedPlan, ...authErrors, 400: problemSchema },
      },
    },
    async (request) => {
      const slots = await service.eased(currentUser(request).id, request.body.slots);
      return { slots: slots as SlotDocument[] | null };
    },
  );
}
