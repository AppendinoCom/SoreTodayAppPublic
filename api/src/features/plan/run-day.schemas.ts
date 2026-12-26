import { z } from 'zod';

/** A day of a program run, named as the plan of its week names it. */
export const runDayRef = z
  .object({
    week_number: z.number().int().min(1),
    day_id: z.string(),
    day_name: z.string().nullable(),
  })
  .meta({ id: 'RunDayRef' });

export const weekLeftoverSchema = z
  .object({
    week_number: z.number().int().min(1),
    days: z.array(runDayRef).describe('The open days of that week, in order'),
    next_week_day: runDayRef
      .nullable()
      .describe('Where skipping the rest of the week leads; null when that ends the cycle'),
    prompt: z
      .enum(['none', 'ask', 'carried_on', 'skip_rest'])
      .describe(
        "What Today does by the setting program.weekLeftover and the answer in program.weekLeftoverAnswer: ask the lifter, say the week goes on (carried_on), or skip its rest (skip_rest: the day offered is then already the next week's). none once answered",
      ),
  })
  .meta({ id: 'WeekLeftover' })
  .describe(
    'The week up next began in an earlier calendar week of the lifter and has days left, now that a new one started (ADR 0007); null otherwise',
  );
