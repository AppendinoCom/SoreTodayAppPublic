import { z } from 'zod';
import { calendarDay } from './primitives.js';

/** The stretch of the log a statistic looks at, as the API asks for it and answers with it. */

export const periodWeeks = z.coerce
  .number()
  .int()
  .min(1)
  .max(520)
  .optional()
  .describe('Whole weeks up to the running one; the whole log when left out');

export const periodDay = calendarDay
  .optional()
  .describe("The day to count as today; the lifter's when left out");

export const statsSpan = z.object({
  from: calendarDay,
  to: calendarDay.describe('The last day, included'),
});

/** It never begins before the week the log did. */
export const statsPeriod = statsSpan
  .extend({
    days: z.number().int(),
    weeks: z
      .number()
      .describe('What the per-week figures divide by: its weeks, the running one whole'),
    before: statsSpan
      .extend({
        weeks: z.number(),
        is_partial: z.boolean().describe('The log begins inside it: less than a whole period'),
      })
      .nullable()
      .describe(
        'As many days right before it; null for the whole log and when the log covers less than half of it',
      ),
  })
  .meta({ id: 'StatsPeriod' });
