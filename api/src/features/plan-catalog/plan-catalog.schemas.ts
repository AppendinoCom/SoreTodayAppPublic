import { z } from 'zod';
import {
  PLAN_AUDIENCES,
  PLAN_FORMS,
  PLAN_GOALS,
  PLAN_LEVELS,
  PLAN_SPLITS,
  PLAN_TYPES,
  PLAN_VISIBILITIES,
} from '../../engine/catalog/plan-offer.js';
import { planDay, planTechnique, weekHead } from '../../model/plan-week.js';
import { rowId } from '../../model/primitives.js';

/** A query value with several values separated by commas; any of them will do. */
const listOf = <T>(item: z.ZodType<T, string>) =>
  z
    .string()
    .transform((text) =>
      text
        .split(',')
        .map((part) => part.trim())
        .filter((part) => part !== ''),
    )
    .pipe(z.array(item));

const commas = 'several separated by commas, any will do';

export const catalogQuery = z.object({
  q: z.string().max(200).optional().describe('Words of the name; every one has to be in it'),
  type: listOf(z.enum(PLAN_TYPES))
    .optional()
    .describe(
      `\`program\`, \`specialization\` (one muscle group or lift), \`routines\`; ${commas}`,
    ),
  days: listOf(z.coerce.number<string>().int().min(1).max(7))
    .optional()
    .describe(`Training days a week; ${commas}. A plan for 3 to 6 days fits each of them`),
  level: listOf(z.enum(PLAN_LEVELS))
    .optional()
    .describe(`\`beginner\`, \`intermediate\`, \`advanced\`; ${commas}`),
  audience: z
    .enum(PLAN_AUDIENCES)
    .optional()
    .describe('`women` or `men`: plans written for them and those for everyone'),
});

export const catalogPlanResource = z
  .object({
    id: rowId,
    form: z
      .enum(PLAN_FORMS)
      .describe(
        'What adding it makes: `program` a program under this id, `folder` a folder of routines, `starter_program` and `starter_routine` a copy of a small plan',
      ),
    type: z.enum(PLAN_TYPES),
    name: z.string(),
    summary: z.string(),
    version: z.string().nullable(),
    weeks: z.number().int().describe('0 for a plan without weeks'),
    cycle_days: z
      .number()
      .int()
      .nullable()
      .describe('How many days a week of the plan takes where it is not seven, e.g. 10'),
    days_per_week: z
      .object({ fewest: z.number().int(), most: z.number().int() })
      .nullable()
      .describe('Training days a week; null for a single routine'),
    levels: z.array(z.enum(PLAN_LEVELS)).describe('Empty when it is not known'),
    audience: z.enum(PLAN_AUDIENCES),
    goals: z.array(z.enum(PLAN_GOALS)),
    split: z.array(z.enum(PLAN_SPLITS)),
    equipment: z.array(z.string()),
    visibility: z
      .enum(PLAN_VISIBILITIES)
      .describe('`owner`: only the accounts of the owner of this server see it'),
    is_owned: z.boolean().describe('Whether the lifter has it, or something left of a copy of it'),
    owned_program_id: rowId.nullable().describe("The lifter's program made of it"),
  })
  .meta({ id: 'CatalogPlan' });

const planExercise = z
  .object({
    id: z.string(),
    name: z.string(),
    primary_muscles: z.array(z.string()),
    secondary_muscles: z.array(z.string()),
    equipment: z.array(z.string()),
    note: z.string().nullable(),
    video_url: z.string().nullable(),
    library_id: z.string().nullable(),
    substitution_ids: z
      .array(z.string())
      .describe('What the plan offers instead of it where a slot has no `subs` of its own'),
  })
  .meta({ id: 'PlanExercise' });

export const catalogPlanDetail = catalogPlanResource
  .safeExtend({
    description: z.string().nullable(),
    techniques: z.array(planTechnique),
    week_list: z.array(z.object(weekHead)).describe('Every week; ask for one with `week`'),
    week: z
      .object({ ...weekHead, days: z.array(planDay) })
      .describe('The week asked for, with the days it trains; the routines of a folder'),
    exercises: z
      .array(planExercise)
      .describe(
        'The exercises of the week, then those offered instead of them and those named by `percentOf`',
      ),
  })
  .meta({ id: 'CatalogPlanDetail' });

export const planAddBody = z
  .object({
    routine: z
      .string()
      .min(1)
      .max(200)
      .optional()
      .describe('Id of the one day of a folder to add, in no folder; left out: the whole plan'),
  })
  .nullish()
  .meta({ id: 'CatalogPlanAdd' });

export const planAddedResource = z
  .object({
    outcome: z
      .enum(['added', 'started', 'already_owned'])
      .describe('`started`: added, and the program the lifter follows now'),
    program_id: rowId.nullable(),
    folder_id: rowId.nullable(),
    routine_ids: z.array(rowId),
    exercises: z.number().int().describe('How many exercises the lifter did not have before'),
  })
  .meta({ id: 'CatalogPlanAdded' });
