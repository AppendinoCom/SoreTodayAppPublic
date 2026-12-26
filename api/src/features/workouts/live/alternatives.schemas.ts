import { z } from 'zod';
import { movementId, rowId } from '../../../model/primitives.js';

const alternative = z
  .object({
    exercise_id: rowId,
    name: z.string(),
    primary_muscles: z.array(z.string()),
    equipment: z.array(z.string()),
    movement_id: movementId,
    thumbnail_url: z.string().nullable(),
    trained: z.boolean().describe('The lifter has logged sets of it'),
    missing: z
      .array(z.string())
      .describe('Ids of the equipment it needs that the gym does not have; none without a gym'),
  })
  .meta({ id: 'ExerciseAlternative' });

export const exerciseAlternatives = z
  .object({
    gym: z
      .object({ id: z.string(), name: z.string() })
      .nullable()
      .describe('Where the lifter trains today; null without a gym, then nothing is ruled out'),
    original_exercise_id: rowId
      .nullable()
      .describe('The exercise the program itself has in the slot; null outside a program'),
    current: alternative.nullable().describe('What is done in the slot now'),
    planned: z
      .array(alternative)
      .describe("The program's own exercise when another is done, then the plan's alternatives"),
    suggested: z
      .array(alternative)
      .describe('Others for the same muscle that the gym allows, best first'),
  })
  .meta({ id: 'ExerciseAlternatives' });

export type ExerciseAlternatives = z.output<typeof exerciseAlternatives>;
