import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { localDay } from '../../engine/calendar/lifter-calendar.js';
import {
  compositionPoints,
  measureSeries,
  type MeasureEntry,
} from '../../engine/stats/body-measures.js';
import { groupBy } from '../../engine/stats/log.js';
import { isWithin, periodOf } from '../../engine/stats/period.js';
import { periodDay, periodWeeks, statsPeriod } from '../../model/period.js';
import { calendarDay, rowId } from '../../model/primitives.js';
import { MEASUREMENT_KINDS, measurementKind } from '../../model/rows.js';
import { snake } from '../../model/snake.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import type { BodyMeasurementsRepository } from './body-measurements.repository.js';

/** Body measurements over a period, each kind its own series, and what they say of composition. */

const point = z.object({ day: calendarDay, value: z.number() });
const change = z.object({ change: z.number(), since: calendarDay }).nullable();

const view = z
  .object({
    period: statsPeriod,
    series: z
      .array(
        z.object({
          kind: measurementKind,
          latest: point,
          since_previous: change,
          since_start: change,
          over_period: change.describe(
            'Since the last one before the period, else since the first in it; null without a measurement in it',
          ),
          lowest: point,
          highest: point,
          points: z.array(point.extend({ id: rowId })).describe('Of the whole log, oldest first'),
        }),
      )
      .describe('Head to toe; only the kinds ever measured'),
    composition: z
      .array(
        z.object({
          day: calendarDay,
          kilograms: z.number(),
          body_fat: z.number().describe('Percent'),
          fat_mass: z.number().describe('Kilograms'),
          lean_mass: z.number().describe('Kilograms'),
        }),
      )
      .describe('The days of the period with both a weigh-in and a body fat, oldest first'),
  })
  .meta({ id: 'BodyMeasurementTrend' });

export interface MeasurementTrendDeps {
  scope: UserScope;
  repository: BodyMeasurementsRepository;
  /** The weigh-ins of the lifter, one a day. */
  weighIns(trx: UserTransaction): Promise<{ day: string; kilograms: number }[]>;
  now: () => Date;
}

export interface TrendQuery {
  weeks: number | null;
  day?: string | undefined;
}

/** Known kinds head to toe, then the ones only the app knows by name. */
function rankOf(kind: string): number {
  const at = (MEASUREMENT_KINDS as readonly string[]).indexOf(kind);
  return at === -1 ? MEASUREMENT_KINDS.length : at;
}

export function createMeasurementTrend(deps: MeasurementTrendDeps) {
  const read = async (trx: UserTransaction, { weeks, day }: TrendQuery) => {
    const calendar = await readLifterCalendar(trx);
    const today = day ?? localDay(deps.now(), calendar);
    const entries: MeasureEntry[] = (await deps.repository.every(trx)).filter(
      (entry) => entry.day <= today,
    );
    const period = periodOf(weeks, today, entries[0]?.day ?? null, calendar);
    const bodyFat = entries.filter((entry) => entry.kind === 'body_fat');
    return {
      period,
      series: [...groupBy(entries, (entry) => entry.kind)]
        .sort(([a], [b]) => rankOf(a) - rankOf(b) || (a < b ? -1 : 1))
        .flatMap(([, own]) => measureSeries(own, period) ?? []),
      composition: compositionPoints(await deps.weighIns(trx), bodyFat).filter((entry) =>
        isWithin(entry.day, period),
      ),
    };
  };
  return (userId: string, query: TrendQuery) => deps.scope(userId, (trx) => read(trx, query));
}

export type MeasurementTrend = ReturnType<typeof createMeasurementTrend>;

export function registerMeasurementTrendRoute(app: FastifyInstance, trend: MeasurementTrend): void {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/body-measurements/trend',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['body-measurements'],
        security,
        operationId: 'bodyMeasurementTrend',
        summary: 'Every kind of body measurement over time, with its changes, and body composition',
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
