import { z } from 'zod';

/** The part a planned set plays in a cardio session and how hard, as the API stores it. */
export const cardioTarget = z.looseObject({
  kind: z.enum(['warmup', 'steady', 'work', 'recovery', 'cooldown']),
  effort: z.number().int().min(1).max(10).describe('1–10; 4 is zone 2, 7 zone 4, 9 zone 5'),
  zoneTo: z.number().int().min(1).max(5).optional().describe('Top zone of a span'),
  block: z
    .number()
    .int()
    .min(1)
    .optional()
    .describe(
      'Same number on every part of one interval set: work and recovery alternate, rounds = its work parts',
    ),
});
