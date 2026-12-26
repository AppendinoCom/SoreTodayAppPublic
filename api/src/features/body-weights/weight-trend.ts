import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { localDay } from '../../engine/calendar/lifter-calendar.js';
import { weightTrend } from '../../engine/stats/body-weight.js';
import { periodOf } from '../../engine/stats/period.js';
import { periodDay, periodWeeks, statsPeriod, statsSpan } from '../../model/period.js';
import { calendarDay, rowId } from '../../model/primitives.js';
import { snake } from '../../model/snake.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import type { BodyWeightsRepository } from './body-weights.repository.js';

/** The body weight over a period: the trend, its changes and the way to the goal. */

const point = z.object({
  id: rowId,
  day: calendarDay,
  kilograms: z.number(),
  average: z.number().describe('The mean of the weigh-ins of the seven days up to it'),
});

const change = z
  .object({
    change: z.number().describe('Kilograms, between the moving averages'),
    since: calendarDay,
    direction: z.enum(['toward', 'away', 'neutral']).describe('Against the goal'),
  })
  .nullable();

const extreme = z.object({ day: calendarDay, kilograms: z.number() });

const range = z
  .object({
    weigh_ins: z.number().int(),
    average: z.number(),
    lowest: extreme,
    highest: extreme,
    change: z.number().nullable().describe('From the first weigh-in to the last'),
  })
  .nullable();

const averages = z
  .array(
    statsSpan.extend({
      weigh_ins: z.number().int(),
      average: z.number(),
      change: z.number().nullable().describe('Against the last one before it with a weigh-in'),
    }),
  )
  .describe('Of the period, oldest first');

const view = z
  .object({
    period: statsPeriod,
    latest: point.nullable(),
    points: z.array(point).describe('The weigh-ins of the period, oldest first'),
    week_change: change,
    month_change: change,
    rate: z
      .object({
        kilograms_per_week: z.number(),
        weigh_ins: z.number().int(),
        days: z.number().int(),
      })
      .nullable()
      .describe('Of the last four weeks; null with too few weigh-ins'),
    goal: z
      .object({
        goal: z.number(),
        left: z.number(),
        weeks: z
          .number()
          .nullable()
          .describe('At the present rate; null when it does not lead there'),
      })
      .nullable(),
    range,
    range_before: range,
    range_ever: range,
    weeks: averages,
    months: averages,
  })
  .meta({ id: 'BodyWeightTrend' });

export interface WeightTrendDeps {
  scope: UserScope;
  repository: BodyWeightsRepository;
  now: () => Date;
}

export interface TrendQuery {
  weeks: number | null;
  day?: string | undefined;
}

export function createWeightTrend({ scope, repository, now }: WeightTrendDeps) {
  const read = async (trx: UserTransaction, { weeks, day }: TrendQuery) => {
    const calendar = await readLifterCalendar(trx);
    const today = day ?? localDay(now(), calendar);
    const weighIns = await repository.everyDay(trx);
    const period = periodOf(weeks, today, weighIns[0]?.day ?? null, calendar);
    const goal = await repository.goal(trx);
    return { period, ...weightTrend({ weighIns, goal, today, period, calendar }) };
  };
  return (userId: string, query: TrendQuery) => scope(userId, (trx) => read(trx, query));
}

export type WeightTrend = ReturnType<typeof createWeightTrend>;

export function registerWeightTrendRoute(app: FastifyInstance, trend: WeightTrend): void {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/body-weights/trend',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['body-weight'],
        security,
        operationId: 'bodyWeightTrend',
        summary:
          'Body weight over a period: moving average, changes, range and the way to the goal',
        querystring: z.object({ weeks: periodWeeks, day: periodDay }),
        response: { 200: view, ...authErrors },
      },
    },
    async (request) => {
      const { weeks = null, day } = request.query;
      return snake(await trend(currentUser(request).id, { weeks, day }));
    },
  );
}
