import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { MAX_PLAN_RANGE_DAYS, planRange } from '../../engine/plan/plan-range.js';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { plannedSessionDocument } from '../../model/documents.js';
import { calendarDay, rowId } from '../../model/primitives.js';
import { plannedSessionResource as sessionResource } from '../../model/resources.js';
import { plannedSessionKind } from '../../model/rows.js';
import type { PlannedSessionView, PlannedSessionsService } from './planned-sessions.service.js';

const sessionBody = z
  .object({
    day: calendarDay.describe("The lifter's calendar day"),
    kind: plannedSessionKind,
    sort_order: z.number().int().min(0).optional().describe('Place within the day, from 0'),
    document: plannedSessionDocument.optional(),
  })
  .meta({ id: 'PlannedSessionPut' });

const rangeQuery = z.object({
  from: calendarDay.optional().describe('First day; give it with `to`'),
  to: calendarDay.optional().describe(`Last day, at most ${MAX_PLAN_RANGE_DAYS} days after from`),
  day: calendarDay
    .optional()
    .describe(
      'Without from and to, the week (Monday to Sunday) of this day; today in UTC when left out',
    ),
});

const RANGE_ERRORS = {
  range_incomplete: 'Give both from and to, or neither',
  range_reversed: 'from is after to',
  range_too_long: `A range covers at most ${MAX_PLAN_RANGE_DAYS} days`,
} as const;

const params = z.object({ id: rowId });
const base = { tags: ['plan'], security };

const found = (session: PlannedSessionView | null): PlannedSessionView => {
  if (session === null) throw new ApiError(404, 'not_found', 'No such planned session');
  return session;
};

function registerReads(app: FastifyInstance, service: PlannedSessionsService, now: () => Date) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const read = { onRequest: [app.auth('read'), app.requires('sync')] };
  typed.get(
    '/v1/planned-sessions',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'listPlannedSessions',
        summary:
          'The weekly plan: strength sessions, cardio sessions and rest days by day, each day in its order',
        querystring: rangeQuery,
        response: { 200: z.object({ sessions: z.array(sessionResource) }), ...authErrors },
      },
    },
    async (request) => {
      const { from, to, day } = request.query;
      const answer = planRange({ from, to, day: day ?? now().toISOString().slice(0, 10) });
      if (!answer.ok) throw new ApiError(400, answer.code, RANGE_ERRORS[answer.code]);
      const { range } = answer;
      return { sessions: await service.between(currentUser(request).id, range.from, range.to) };
    },
  );
  typed.get(
    '/v1/planned-sessions/:id',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'getPlannedSession',
        summary: 'One item of the weekly plan',
        params,
        response: { 200: sessionResource, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => found(await service.get(currentUser(request).id, request.params.id)),
  );
}

function registerWrites(app: FastifyInstance, service: PlannedSessionsService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  typed.put(
    '/v1/planned-sessions/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'putPlannedSession',
        summary: 'Plan a strength or cardio session or a rest day on a day, or replace the item',
        params,
        body: sessionBody,
        response: { 200: sessionResource, 201: sessionResource, ...authErrors, 409: problemSchema },
      },
    },
    async (request, reply) => {
      const { session, created } = await service.put(
        currentUser(request).id,
        request.params.id,
        request.body,
      );
      return reply.status(created ? 201 : 200).send(session);
    },
  );
  typed.delete(
    '/v1/planned-sessions/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'deletePlannedSession',
        summary: 'Take an item off the weekly plan',
        params,
        response: { 204: z.null(), ...authErrors, 404: problemSchema },
      },
    },
    async (request, reply) => {
      if (!(await service.remove(currentUser(request).id, request.params.id)))
        throw new ApiError(404, 'not_found', 'No such planned session');
      return reply.status(204).send(null);
    },
  );
}

export function registerPlannedSessionsRoutes(
  app: FastifyInstance,
  service: PlannedSessionsService,
  now: () => Date,
): void {
  registerReads(app, service, now);
  registerWrites(app, service);
}
