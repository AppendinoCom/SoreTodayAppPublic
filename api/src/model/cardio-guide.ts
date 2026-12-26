import { z } from 'zod';
import { SEGMENT_KINDS } from '../engine/cardio/segment.js';

/** A cardio session as it is led, part by part: of a workout in progress and of a suggestion. */

const place = z.object({ at: z.number().int().describe('From 1'), of: z.number().int() });

export const guidePart = z.object({
  kind: z.enum(SEGMENT_KINDS),
  seconds: z.number().int().nullable().describe('Null for a part ended by the lifter'),
  meters: z.number().nullable(),
  estimated_seconds: z.number().int().describe('Its time, or its distance at its pace'),
  effort: z.number().int().describe('1 (very easy) to 10 (all out)'),
  zone_from: z.number().int(),
  zone_to: z.number().int(),
  pace: z.array(z.number()).nullable().describe('Seconds per kilometre, the faster end first'),
  incline: z.number().nullable().describe('Percent'),
  round: place.nullable().describe('The round of its interval set, a rest with its work'),
  block: place,
});
