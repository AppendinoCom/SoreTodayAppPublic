import { z } from 'zod';
import { instant, rowId } from './primitives.js';

/** A note of the lifter on an exercise, as the API answers it: in their order, the first shown. */
export const exerciseNoteResource = z
  .object({
    id: rowId,
    text: z.string(),
    created_at: instant,
    edited_at: instant.nullable(),
    cycle: z.number().int().nullable().describe('Where in the program it was written'),
    week_number: z.number().int().nullable(),
  })
  .meta({ id: 'ExerciseNote' });

export type ExerciseNoteResource = z.output<typeof exerciseNoteResource>;

export const noteText = z.string().trim().min(1).max(20_000);
