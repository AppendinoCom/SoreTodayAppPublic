import { z } from 'zod';
import { cardioTarget } from './cardio-target.js';

/** What a tool takes as an exercise of a routine or a program day: the slot with its sets. */

const id = z.string().min(1).max(200);

export const plannedSet = z
  .looseObject({
    x: z.number().int().min(1).max(20).optional().describe('How many sets like this'),
    reps: z.string().max(40).optional().describe('"8", "8-10", "AMRAP"'),
    rir: z.number().min(0).max(10).optional().describe('Only when the plan asks for one'),
    percent: z
      .string()
      .max(20)
      .optional()
      .describe('Weight in percent of the one-rep max, "75" or "75-80"; may stand next to a rir'),
    rest: z.number().int().min(0).optional().describe('Rest in seconds'),
    seconds: z.number().int().min(1).optional().describe("Cardio: the part's time in seconds"),
    meters: z.number().positive().optional().describe("Cardio: the part's distance in metres"),
    cardio: cardioTarget
      .optional()
      .describe('Cardio (input "distance"): the part this set plays; one set per part, in order'),
  })
  .describe(
    'Planned sets, e.g. { "x": 3, "reps": "8-10", "rir": 2 }; a cardio interval set is one set per work and recovery part, e.g. { "seconds": 30, "cardio": { "kind": "work", "effort": 9, "block": 1 } }',
  );

const choices = z
  .object({
    laterIs: z
      .enum(['harder', 'easier'])
      .optional()
      .describe('Whether values further down the list are harder (default) or easier'),
    source: z
      .enum(['own', 'gymBands'])
      .optional()
      .describe(
        '"gymBands": pick from the bands of the gym the workout is in instead of these values (then values may be [])',
      ),
    band: z
      .enum(['assistance', 'resistance'])
      .optional()
      .describe(
        'With source "gymBands": assistance (a lighter band is harder, "No band" hardest) or resistance (the band is the load)',
      ),
    target: z
      .string()
      .min(1)
      .max(60)
      .optional()
      .describe('The band or value the plan aims at, e.g. "Red"'),
    values: z
      .array(
        z.object({
          label: z.string().min(1).max(60),
          color: z
            .string()
            .regex(/^#[0-9a-fA-F]{6}$/)
            .optional()
            .describe('#RRGGBB'),
        }),
      )
      .max(30),
  })
  .describe(
    'With input "choice": the values a set\'s load is picked from, in order, e.g. band colours; reps stay numbers and a logged set names its value in weight_text',
  );

export const slotInput = z.looseObject({
  id: id.optional(),
  exercise: id.describe('Exercise id from search_exercises'),
  warmups: z.array(plannedSet).optional(),
  sets: z.array(plannedSet).optional(),
  input: z
    .enum(['numeric', 'time', 'text', 'distance', 'choice'])
    .optional()
    .describe('How sets are logged; weight and reps when left out'),
  choices: choices.optional(),
  percentOf: id
    .optional()
    .describe('Exercise whose one-rep max `percent` counts from, when not the one of the slot'),
});
