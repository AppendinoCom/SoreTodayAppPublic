import { z } from 'zod';

/**
 * The weights a gym has, all in kilograms: a document the app writes as one piece. Every part is
 * optional (a gym says only what the lifter told it), and unknown keys are kept as they come, so a
 * newer app can add a kind of weight without a server release.
 */

/** Heaviest load the server takes for any one weight or stack, in kilograms. */
const MAX_KG = 1000;
/** Most entries of one list of weights. */
const MAX_WEIGHTS = 200;

/** A weight that exists: above zero. */
const load = z.number().gt(0).max(MAX_KG);
/** A weight that may be nothing, such as a bar the gym does not use. */
const tare = z.number().min(0).max(MAX_KG);
const loads = z.array(load).max(MAX_WEIGHTS);

/** Bars and plates; the same shape as the app's `PlatesConfig` JSON. */
export const gymPlates = z
  .looseObject({
    bar: tare.optional().describe('The barbell'),
    dumbbell: tare.optional().describe('The empty handle of one loadable dumbbell'),
    otherBar: tare.optional().describe('A second bar, such as an EZ bar'),
    plates: loads.optional().describe('One plate of each size'),
  })
  .meta({ id: 'GymPlates' });

/** The weight stack of the gym's machines: from `min` to `max` in steps of `step`. */
export const gymStack = z
  .looseObject({
    min: tare,
    max: load,
    step: load,
  })
  .refine((stack) => stack.max > stack.min, { message: 'max is above min', path: ['max'] })
  .meta({ id: 'GymStack' });

/** Most kettlebells of one weight a gym can say it has. */
const MAX_COUNT = 50;

/** How many kettlebells of one weight the gym has, when it is more than one. */
export const gymWeightCount = z
  .looseObject({
    kg: load,
    count: z.int().min(1).max(MAX_COUNT),
  })
  .meta({ id: 'GymWeightCount' });

/** Most bands a gym can list. */
const MAX_BANDS = 40;

/**
 * One band the gym has; the app's `GymBand`. Bands are told apart by colour; the resistance is the
 * range of pull it is sold with (`minKg` = `maxKg` for one value) and is often not known.
 */
export const gymBand = z
  .looseObject({
    color: z
      .string()
      .regex(/^#[0-9a-fA-F]{6}$/)
      .describe('#RRGGBB'),
    name: z.string().min(1).max(60).optional().describe('What the lifter calls it, e.g. "Light"'),
    minKg: load.optional().describe('Least pull, in kilograms'),
    maxKg: load.optional().describe('Most pull, in kilograms'),
    count: z.int().min(1).max(MAX_COUNT).optional().describe('How many; one when absent'),
  })
  .meta({ id: 'GymBand' });

export const gymWeights = z
  .looseObject({
    dumbbells: loads.optional().describe('Each fixed dumbbell, once per pair'),
    kettlebells: loads.optional().describe('Each kettlebell weight, once'),
    kettlebellCounts: z
      .array(gymWeightCount)
      .max(MAX_WEIGHTS)
      .optional()
      .describe(
        'How many kettlebells of a weight there are; a weight not listed counts one. ' +
          'Absent when the gym has not said, and then nothing is limited by how many there are',
      ),
    plates: gymPlates.optional(),
    stack: gymStack.optional(),
    bands: z
      .array(gymBand)
      .max(MAX_BANDS)
      .optional()
      .describe(
        'The bands, lightest first: the order is the ladder a set picks a band from. Absent when ' +
          'the gym has not listed them (bands of any colour)',
      ),
  })
  .describe('Weights the gym has, in kilograms')
  .meta({ id: 'GymWeights' });

export type GymWeights = z.output<typeof gymWeights>;
