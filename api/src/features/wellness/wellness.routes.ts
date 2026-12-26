import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import {
  DEFAULT_WELLNESS_DAYS,
  MAX_WELLNESS_RANGE_DAYS,
  wellnessRange,
} from '../../engine/wellness/wellness-range.js';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { calendarDay } from '../../model/primitives.js';
import { checkInAnswers, wellnessDayResource as wellnessDay } from '../../model/wellness.js';
import { SNAPSHOT_DETAILS } from '../../model/wellness-snapshot.js';
import type { CheckInService } from './check-in.service.js';
import type { WellnessService } from './wellness.service.js';

const NO_DETAILS = 'none';

/** `strain,load` as the blocks it names; `none` for the numbers alone, nothing for all of them. */
const detailsQuery = z
  .string()
  .max(200)
  .optional()
  .transform((text) => text?.split(',').filter((name) => name !== NO_DETAILS))
  .pipe(z.array(z.enum(SNAPSHOT_DETAILS)).optional())
  .describe(
    `Which blocks of \`scores\` that say what the numbers are made of to answer with, separated by commas: ${SNAPSHOT_DETAILS.join(', ')}; ${NO_DETAILS} for the numbers alone. All of them when left out`,
  );

const rangeQuery = z.object({
  from: calendarDay.optional().describe('First day; give it with `to`'),
  to: calendarDay
    .optional()
    .describe(`Last day, at most ${MAX_WELLNESS_RANGE_DAYS} days counted from \`from\``),
  day: calendarDay
    .optional()
    .describe(
      `Without from and to, this one day; without it the ${DEFAULT_WELLNESS_DAYS} days that end today (UTC)`,
    ),
  details: detailsQuery,
});

const RANGE_ERRORS = {
  range_incomplete: 'Give both from and to, or neither',
  range_reversed: 'from is after to',
  range_too_long: `A range covers at most ${MAX_WELLNESS_RANGE_DAYS} days`,
} as const;

const tonightResource = z
  .object({
    day: calendarDay.describe('The day the night follows'),
    sleep_goal_minutes: z.number().int(),
    needed_minutes: z
      .number()
      .int()
      .describe("Sleep needed: the goal, and more for the day's training and for the sleep debt"),
    debt_minutes: z
      .number()
      .int()
      .describe(
        'Sleep missing over the last seven nights, recent nights counting most; 0 for none',
      ),
    bedtime: z
      .string()
      .regex(/^\d{2}:\d{2}$/)
      .nullable()
      .describe(
        'When to be in bed on the wall clock: the usual wake time less the sleep needed; null with fewer than three known nights in the last seven days',
      ),
  })
  .meta({ id: 'Tonight' });

const clockOf = (minute: number): string =>
  [Math.floor(minute / 60), minute % 60].map((part) => String(part).padStart(2, '0')).join(':');

function registerTonight(app: FastifyInstance, service: WellnessService): void {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/wellness/tonight',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['wellness'],
        security,
        operationId: 'getTonight',
        summary:
          'Tonight: sleep needed, the sleep debt and when to be in bed, by the rules of the app',
        querystring: z.object({
          day: calendarDay.optional().describe("Default today on the lifter's calendar"),
        }),
        response: { 200: tonightResource, ...authErrors },
      },
    },
    async (request) => {
      const night = await service.tonight(currentUser(request).id, request.query.day);
      return {
        day: night.day,
        sleep_goal_minutes: night.goalMinutes,
        needed_minutes: night.neededMinutes,
        debt_minutes: night.debtMinutes,
        bedtime: night.bedtimeMinute === null ? null : clockOf(night.bedtimeMinute),
      };
    },
  );
}

function registerCheckIn(app: FastifyInstance, service: CheckInService): void {
  app.withTypeProvider<ZodTypeProvider>().put(
    '/v1/wellness/check-ins/:day',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        tags: ['wellness'],
        security,
        operationId: 'putCheckIn',
        summary:
          "Answer the morning check-in of a day, or change it: every answer is replaced. The day's scores count it once the phone has worked them out again",
        params: z.object({ day: calendarDay.describe('The day the lifter woke up on') }),
        body: checkInAnswers,
        response: { 200: wellnessDay, ...authErrors, 400: problemSchema },
      },
    },
    (request) => service.save(currentUser(request).id, request.params.day, request.body),
  );
}

/**
 * Wellness in the public API and MCP (docs/WELLNESS.md 1.7). Health data: nothing of a body or an
 * answer is logged.
 */
export function registerWellnessRoutes(
  app: FastifyInstance,
  service: WellnessService,
  checkIns: CheckInService,
  now: () => Date,
): void {
  registerTonight(app, service);
  registerCheckIn(app, checkIns);
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/wellness/days',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['wellness'],
        security,
        operationId: 'listWellnessDays',
        summary:
          "Wellness days, newest first: the night's sleep and the body's signals from the phone's health store, the scores the phone computed (Sleep, Readiness, Strain and load, Energy, biomarkers, biological age) with what they are made of, and the morning check-in",
        querystring: rangeQuery,
        response: { 200: z.object({ days: z.array(wellnessDay) }), ...authErrors },
      },
    },
    async (request) => {
      const { from, to, day, details } = request.query;
      const answer = wellnessRange({ from, to, day, today: now().toISOString().slice(0, 10) });
      if (!answer.ok) throw new ApiError(400, answer.code, RANGE_ERRORS[answer.code]);
      return { days: await service.days(currentUser(request).id, answer.range, details) };
    },
  );
}
