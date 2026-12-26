import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { MAX_PLAN_RANGE_DAYS, planRange } from '../../engine/plan/plan-range.js';
import { ApiError } from '../../plugins/api-error.js';
import { currentActor } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { calendarDay } from '../../model/primitives.js';
import {
  clientCalendarResource,
  clientSummaryResource,
  coachOverviewResource,
} from './coach-overview.schemas.js';
import type { CoachOverviewService } from './coach-overview.service.js';
import { overviewView, summaryView } from './coach-overview.views.js';

const base = { tags: ['coaching'], security };
const clientParams = z.object({ clientId: z.uuid() });
const noSuchClient = () => new ApiError(404, 'not_found', 'No active client with this id');

function registerCalendarRoute(app: FastifyInstance, service: CoachOverviewService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const read = { onRequest: [app.auth('read'), app.requires('coach')] };
  typed.get(
    '/v1/coach/clients/:clientId/calendar',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'getCoachClientCalendar',
        summary: "A client's workouts, planned sessions and the coach's day notes between two days",
        params: clientParams,
        querystring: z.object({
          from: calendarDay,
          to: calendarDay.describe(`At most ${MAX_PLAN_RANGE_DAYS} days after from`),
        }),
        response: { 200: clientCalendarResource, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => {
      const answer = planRange({ ...request.query, day: request.query.from });
      if (!answer.ok) throw new ApiError(400, answer.code, 'from and to make no valid range');
      const calendar = await service.calendar(
        currentActor(request).id,
        request.params.clientId,
        answer.range.from,
        answer.range.to,
      );
      if (calendar === null) throw noSuchClient();
      return calendar;
    },
  );
}

export function registerCoachOverviewRoutes(
  app: FastifyInstance,
  service: CoachOverviewService,
): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const read = { onRequest: [app.auth('read'), app.requires('coach')] };
  typed.get(
    '/v1/coach/overview',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'getCoachOverview',
        summary: "Every client's last workout, week, records and program, and what happened lately",
        response: { 200: coachOverviewResource, ...authErrors },
      },
    },
    async (request) => overviewView(await service.overview(currentActor(request).id)),
  );
  typed.get(
    '/v1/coach/clients/:clientId',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'getCoachClient',
        summary: "One client's last workout, week, records and program",
        params: clientParams,
        response: { 200: clientSummaryResource, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => {
      const summary = await service.client(currentActor(request).id, request.params.clientId);
      if (summary === null) throw noSuchClient();
      return summaryView(summary);
    },
  );
  registerCalendarRoute(app, service);
}
