import { z } from 'zod';
import { weekKinds } from '../engine/plan/week-kind.js';
import { slotDocument } from './documents.js';

/** One week of a plan as it is read: of a ready-made one and of the lifter's own. */

export const weekHead = {
  number: z.number().int(),
  label: z.string().nullable(),
  note: z.string().nullable(),
  kind: z.enum(weekKinds),
};

export const planDay = z
  .object({
    id: z.string(),
    name: z.string(),
    note: z.string().optional(),
    effort: z.unknown().optional(),
    progression: z.unknown().optional(),
    slots: z.array(slotDocument).describe('As the week has them; none on a day of rest'),
  })
  .meta({ id: 'CatalogPlanDay' });

export const planTechnique = z.object({
  id: z.string(),
  name: z.string(),
  description: z.string().nullable(),
});
