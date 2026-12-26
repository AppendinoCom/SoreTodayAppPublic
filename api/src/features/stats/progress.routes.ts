import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { periodDay, periodWeeks } from '../../model/period.js';
import { calendarDay, rowId } from '../../model/primitives.js';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import type { MusclesQuery, PeriodQuery } from './progress-views.js';
import {
  activityView,
  cardioView,
  exercisesView,
  exerciseView,
  musclesView,
  muscleView,
  progressView,
  recordEventsView,
  recoveryView,
  trainingView,
  workoutRecordsView,
} from './progress.schemas.js';
import type { ProgressService } from './progress.service.js';
import { snake } from '../../model/snake.js';

/** From this many weeks on a series is by month unless asked otherwise. */
const MONTHS_FROM_WEEKS = 60;

const query = z.object({
  weeks: periodWeeks,
  by: z
    .enum(['week', 'month'])
    .optional()
    .describe('What a series is split by; by week when left out, by month over 60 weeks'),
  day: periodDay,
});

/** The muscles also of weeks that are over, or of days picked by hand. */
const musclesQuery = query
  .extend({
    by: z
      .enum(['day', 'week', 'month'])
      .optional()
      .describe('What a series is split by; by week when left out, by month over 60 weeks'),
    past: z
      .stringbool()
      .optional()
      .describe('The last `weeks` whole weeks, without the running one; one when left out'),
    from: calendarDay.optional().describe('The first of picked days, in place of `weeks`'),
    to: calendarDay.optional().describe('The last of them, included; with `from`'),
  })
  .refine(({ from, to }) => (from === undefined) === (to === undefined), {
    message: '`from` and `to` come together',
    path: ['to'],
  })
  .refine(({ from, to }) => from === undefined || to === undefined || from <= to, {
    message: '`to` is not before `from`',
    path: ['to'],
  });

function musclesPeriodOf({
  from,
  to,
  past,
  by,
  ...query
}: z.output<typeof musclesQuery>): MusclesQuery {
  const days = from === undefined || to === undefined ? undefined : { from, to };
  const period = periodOf({ ...query, by: by === 'day' ? undefined : by });
  return { ...period, by: by ?? period.by, days, isPast: past };
}

function periodOf({ weeks, by, day }: z.output<typeof query>): PeriodQuery {
  return {
    weeks: weeks ?? null,
    by: by ?? ((weeks ?? 0) > MONTHS_FROM_WEEKS ? 'month' : 'week'),
    day,
  };
}

const describePeriod =
  'Counts by the rules of the app. The period is whole weeks up to today and is compared with as many days right before it.';
const reads = (app: FastifyInstance) => ({ onRequest: [app.auth('read'), app.requires('sync')] });
const base = { tags: ['stats'], security };

function trainingRoutes(app: FastifyInstance, service: ProgressService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/stats/training',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'trainingOverTime',
        summary: 'Workouts, time, sets, volume, records and plan adherence over a period',
        description: describePeriod,
        querystring: query,
        response: { 200: trainingView, ...authErrors },
      },
    },
    async (request) =>
      snake(await service.training(currentUser(request).id, periodOf(request.query))),
  );
  typed.get(
    '/v1/stats/progress',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'trainingProgress',
        summary: 'Whether the lifter progresses toward their goal, and what stands out',
        description:
          'The verdict, the key lifts and the muscles compare the last four weeks with the four before, as the app does; the insights are about the period.',
        querystring: query.omit({ by: true }),
        response: { 200: progressView, ...authErrors },
      },
    },
    async (request) =>
      snake(await service.progress(currentUser(request).id, periodOf(request.query))),
  );
  typed.get(
    '/v1/stats/activity',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'activityYear',
        summary: 'The training days of a year, each shaded by its work sets',
        querystring: z.object({
          year: z.coerce.number().int().min(1970).max(2200).optional(),
        }),
        response: { 200: activityView, ...authErrors },
      },
    },
    async (request) => snake(await service.activity(currentUser(request).id, request.query.year)),
  );
}

function muscleRoutes(app: FastifyInstance, service: ProgressService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/stats/muscles',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'musclesOverTime',
        summary: 'Sets, frequency, recovery and progress of every muscle, against the program too',
        description: describePeriod,
        querystring: musclesQuery,
        response: { 200: musclesView, ...authErrors },
      },
    },
    async (request) =>
      snake(await service.muscles(currentUser(request).id, musclesPeriodOf(request.query))),
  );
  typed.get(
    '/v1/stats/recovery',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'bodyRecovery',
        summary: 'How fresh the legs, the pushing and the pulling muscles are right now',
        description: 'By the rules of the app: from what the last two weeks of the log worked.',
        response: { 200: recoveryView, ...authErrors },
      },
    },
    async (request) => snake(await service.recovery(currentUser(request).id)),
  );
  typed.get(
    '/v1/stats/muscles/:muscle',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'muscleOverTime',
        summary: 'One muscle and the exercises and workouts its sets came from',
        description: describePeriod,
        params: z.object({ muscle: z.string().min(1).max(60) }),
        querystring: musclesQuery,
        response: { 200: muscleView, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => {
      const { muscle } = request.params;
      const view = await service.muscle(
        currentUser(request).id,
        muscle,
        musclesPeriodOf(request.query),
      );
      if (view === null) throw new ApiError(404, 'not_found', 'No such muscle');
      return snake(view);
    },
  );
}

function exerciseRoutes(app: FastifyInstance, service: ProgressService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/stats/exercises',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'exercisesOverTime',
        summary: 'Every exercise of the log with its sessions, best set and change in a period',
        description: describePeriod,
        querystring: query.omit({ by: true }),
        response: { 200: exercisesView, ...authErrors },
      },
    },
    async (request) =>
      snake(await service.exercises(currentUser(request).id, periodOf(request.query))),
  );
  typed.get(
    '/v1/stats/exercises/:id',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'exerciseProgress',
        summary: 'Every session of an exercise with its sets, its records and how it moves',
        params: z.object({ id: rowId }),
        querystring: query.omit({ by: true }),
        response: { 200: exerciseView, ...authErrors },
      },
    },
    async (request) =>
      snake(
        await service.exercise(currentUser(request).id, request.params.id, periodOf(request.query)),
      ),
  );
}

function recordRoutes(app: FastifyInstance, service: ProgressService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/stats/record-events',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'recordEvents',
        summary: 'Every record that fell in a period and what it beat, newest first',
        querystring: query.omit({ by: true }),
        response: { 200: recordEventsView, ...authErrors },
      },
    },
    async (request) =>
      snake(await service.recordEvents(currentUser(request).id, periodOf(request.query))),
  );
  typed.get(
    '/v1/stats/workout-records',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'workoutRecords',
        summary: 'How many records each workout set, for a list of workouts',
        response: { 200: workoutRecordsView, ...authErrors },
      },
    },
    async (request) => snake(await service.workoutRecords(currentUser(request).id)),
  );
}

export function registerProgressRoutes(app: FastifyInstance, service: ProgressService): void {
  trainingRoutes(app, service);
  muscleRoutes(app, service);
  exerciseRoutes(app, service);
  recordRoutes(app, service);
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/stats/cardio',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'cardioOverTime',
        summary: 'Cardio of a period: time, distance and zones over time, and each activity',
        description: describePeriod,
        querystring: query,
        response: { 200: cardioView, ...authErrors },
      },
    },
    async (request) =>
      snake(await service.cardio(currentUser(request).id, periodOf(request.query))),
  );
}
