import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import { calendarDay } from '../../model/primitives.js';
import { planLoadResource, plannedSessionResource } from '../../model/resources.js';
import type { PlanService } from './plan.service.js';
import { weekLeftoverSchema } from './run-day.schemas.js';

const today = z
  .object({
    day: calendarDay,
    program: z
      .object({
        program_id: z.string(),
        program_name: z.string(),
        cycle: z.number().int(),
        week_number: z.number().int().describe('From 1; 0 once the cycle is done'),
        day_id: z.string(),
        day_name: z.string().nullable(),
        week_kind: z
          .enum(['normal', 'intro', 'deload'])
          .nullable()
          .describe(
            'The kind of the week, explicit or read from its label; in intro and deload weeks the RIR/RPE target is not chased and the sets are not judged as progress. Null once the cycle is done',
          ),
        paused: z.boolean(),
        paused_at: z.string().nullable().describe('When it was paused; null while it runs'),
        starts_on: calendarDay
          .nullable()
          .describe(
            'The day it begins while that lies ahead: until then it waits like a paused one',
          ),
        days_total: z.number().int().describe('Training days of the cycle'),
        days_done: z.number().int().describe('How many of them are trained'),
        effort: z
          .enum(['on', 'off'])
          .nullable()
          .describe('Whether the program tracks effort (RIR, RPE); null follows `trackEffort`'),
        has_next_day: z.boolean().describe('False once every training day of the cycle is done'),
        slots: z.array(
          z.object({
            slot_id: z.string(),
            exercise_id: z.string().nullable(),
            exercise_name: z.string().nullable(),
            slot: z
              .record(z.string(), z.unknown())
              .describe('The slot document: planned sets, rir, rest, notes'),
          }),
        ),
        leftover: weekLeftoverSchema.nullable(),
        percent_loads: z
          .array(planLoadResource)
          .optional()
          .describe('What the planned percentages of the day come to; left out without any'),
      })
      .nullable()
      .describe('The day the active program run is up to; null without an active run'),
    week_plan: z.object({
      routine_id: z.string().nullable().describe('The routine of the standing week for the day'),
      routine_name: z.string().nullable(),
      week: z.array(z.object({ day: calendarDay, routine_id: z.string().nullable() })),
    }),
    planned_sessions: z
      .array(plannedSessionResource)
      .describe('The items of the weekly plan on the day (strength, cardio, rest), in their order'),
  })
  .meta({ id: 'TodayPlan' });

export function registerPlanRoutes(
  app: FastifyInstance,
  service: PlanService,
  now: () => Date,
): void {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/plan/today',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['plan'],
        operationId: 'planToday',
        summary:
          'What to train on a day: the program day up next and the routine of the standing week',
        security,
        querystring: z.object({
          day: calendarDay
            .optional()
            .describe("The lifter's local day; today in UTC when left out"),
        }),
        response: { 200: today, ...authErrors },
      },
    },
    (request) =>
      service.today(currentUser(request).id, request.query.day ?? now().toISOString().slice(0, 10)),
  );
}
