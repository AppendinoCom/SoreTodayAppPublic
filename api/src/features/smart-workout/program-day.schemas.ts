import { z } from 'zod';
import { movementId, rowId } from '../../model/primitives.js';

const exercise = z
  .object({
    exercise_id: z.string(),
    name: z.string(),
    movement_id: movementId,
    thumbnail_url: z.string().nullable(),
  })
  .meta({ id: 'AdaptedExercise' });

const week = z.coerce.number().int().min(1);
const together = (at: { week_number?: number | undefined; day_id?: string | undefined }) =>
  (at.week_number === undefined) === (at.day_id === undefined);
const message = 'Give the week and the day together';

export const programDayQuery = z
  .object({
    week_number: week.optional().describe('With `day_id`: this day instead of the one up next'),
    day_id: rowId.optional(),
    gym_id: rowId.optional().describe('The gym trained at now when left out'),
  })
  .refine(together, { message });

/** A program day made fit for a gym. */
const adaptedDay = z
  .object({
    ...{ program_id: z.string(), program_name: z.string(), cycle: z.number().int() },
    ...{ week_number: z.number().int(), day_id: z.string(), day_name: z.string().nullable() },
    is_paused: z
      .boolean()
      .describe('The program is paused: the day is then trained as a workout of its own'),
    gym: z.object({ id: z.string(), name: z.string() }).nullable(),
    exercise_count: z.number().int().min(0),
    swaps: z
      .array(
        z.object({
          slot_id: z.string(),
          from: exercise,
          to: exercise.nullable().describe('Null when nothing the gym has trains the same muscle'),
          missing: z.array(z.string()).describe('Ids of the equipment the gym lacks for it'),
        }),
      )
      .describe('The exercises the gym cannot do, and what stands in for each'),
  })
  .meta({ id: 'AdaptedDay' });
export type AdaptedDayJson = z.infer<typeof adaptedDay>;

export const adaptedDayOffer = z
  .object({
    offer: adaptedDay
      .nullable()
      .describe('Null without a program day, or when the gym can do it as it is planned'),
  })
  .meta({ id: 'AdaptedDayOffer' });

export const startProgramDayBody = z
  .object({
    id: rowId.optional().describe('Of the workout; made by the server when left out'),
    ...{ week_number: week.optional(), day_id: rowId.optional() },
    swaps: z
      .array(z.object({ slot_id: rowId, exercise_id: rowId }))
      .max(40)
      .describe('The exercise to do in each slot instead, as offered; for this workout only'),
  })
  .refine(together, { message })
  .meta({ id: 'StartAdaptedDay' });
export type StartAdaptedDay = z.infer<typeof startProgramDayBody>;
