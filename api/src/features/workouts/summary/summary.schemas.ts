import { z } from 'zod';
import { GUIDED_INTENTS } from '../../../engine/cardio/segment.js';
import { exerciseNoteResource } from '../../../model/exercise-note.js';
import { instant, rowId } from '../../../model/primitives.js';
import { workoutTotalsResource } from '../../../model/resources.js';

/** A best the workout beat; the first time an exercise is done sets none. */
const workoutRecord = z
  .object({
    exercise_id: rowId,
    name: z.string().nullable(),
    kind: z.enum(['weight', 'oneRepMax', 'reps', 'volume', 'distance', 'duration', 'pace']),
    value: z.number().describe('Kilograms, reps, meters or seconds (per kilometer for a pace)'),
    previous: z.number().describe('The best it beat'),
    weight: z.number().nullable().describe('The set behind it, where one set is'),
    reps: z.number().int().nullable(),
    seconds: z.number().int().nullable(),
    meters: z.number().nullable(),
  })
  .meta({ id: 'WorkoutRecord' });

export const workoutSummary = z
  .object({
    totals: workoutTotalsResource,
    records: z.array(workoutRecord),
    muscles: z
      .array(
        z.object({
          muscle: z.string(),
          sets: z.number().describe("Credited sets: a set's credit times the muscle's share of it"),
          direct_sets: z.number().int(),
          indirect_sets: z.number().int(),
        }),
      )
      .describe('Sets per muscle, most first'),
    guided: z
      .object({
        intent: z.enum(GUIDED_INTENTS).describe('What the session was for'),
        in_range_seconds: z.number().describe('In the zones its main parts asked for'),
        measured_seconds: z.number().describe('Of the main parts with a heart rate'),
      })
      .meta({ id: 'GuidedResult' })
      .nullable()
      .describe('How a guided cardio session kept to its range; null without a heart rate'),
    notes: z
      .array(z.object({ exercise_id: rowId, note: exerciseNoteResource }))
      .describe('Notes written on its exercises during it, one an exercise: the latest'),
    previous: z
      .object({ id: rowId, started_at: instant, totals: workoutTotalsResource })
      .nullable()
      .describe('The same workout the time before: of the program day or of the routine'),
    routine_offer: z
      .enum(['save', 'update'])
      .nullable()
      .describe(
        'What a finished workout outside a program can do for the routines: become one, or bring ' +
          'the one it was trained from up to what was done',
      ),
  })
  .meta({ id: 'WorkoutSummary' });

export type WorkoutSummary = z.output<typeof workoutSummary>;
