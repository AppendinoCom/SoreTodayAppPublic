import { z } from 'zod';
import { MODALITY_IDS } from '../../engine/cardio/modality.js';
import { TRAINING_GOALS } from '../../engine/cardio/prefs.js';
import { BLOCK_CHOICES } from '../../engine/generator/conditioning.js';
import { ADVICE_REASONS } from '../../engine/generator/day-advice.js';
import { LOAD_SOURCES } from '../../engine/generator/load-advice.js';
import { LEVELS } from '../../engine/generator/prescription.js';
import { FOCUSES } from '../../engine/week-planner/item.js';
import { plannedSessionDocument, slotDocument } from '../../model/documents.js';
import { calendarDay, movementId, rowId } from '../../model/primitives.js';
import { plannedSessionKind } from '../../model/rows.js';

const text = z.string().min(1).max(500);
const count = z.number().int().min(0);
const minutes = z.number().int().min(1).max(1000);
const focus = z.enum(FOCUSES);
const muscles = z.array(z.string().trim().min(1).max(200)).min(1).max(20);
const placement = z.enum(['warmUp', 'finisher', 'zone2']);
const slotId = text.describe('The slot of the exercise in `plan.lifts`');

const load = z
  .object({
    kilograms: z.number().min(0),
    source: z
      .enum(LOAD_SOURCES)
      .describe(
        'Where it comes from: the next step of the progression, the best sets lately, a like exercise, or a light start',
      ),
    is_held: z
      .boolean()
      .describe('The progression asked for more and the day’s Readiness kept the last weight'),
  })
  .meta({ id: 'SmartLoad' });

const block = z
  .object({ minutes, placement, modality: z.enum(MODALITY_IDS), slot: slotDocument })
  .meta({ id: 'SmartCardioBlock' });

/** The workout itself: what a client sends back as it got it. */
export const smartPlan = z
  .object({
    day: calendarDay,
    gym_id: text.nullable().describe('Null when made of every exercise'),
    minutes,
    goal: z.enum(TRAINING_GOALS),
    level: z.enum(LEVELS),
    with_rir: z.boolean(),
    focus: focus.nullable().describe('The day of a split; null for muscles picked by hand'),
    muscles: z.array(text).max(50),
    lifts: z
      .array(z.object({ slot: slotDocument, muscle: z.string().max(200), load: load.nullable() }))
      .max(40),
    cardio: block.nullable(),
    readiness: z
      .object({
        level: z.enum(['hold', 'lighter']),
        band: z.enum(['low', 'moderate', 'high']).nullable(),
        score: z.number().int().min(0).max(100).nullable(),
        sets_before: z.record(text, count).describe('Working sets before the cut, by slot'),
        patched: z.array(text).max(40),
        cardio_before: block.nullable(),
      })
      .nullable()
      .describe('What the day’s Readiness answer changed; null for a workout as usual'),
  })
  .meta({ id: 'SmartPlan', description: 'Send it back as it is to change it or to start it' });
export type SmartPlanJson = z.output<typeof smartPlan>;

const lift = z
  .object({
    slot_id: z.string(),
    exercise_id: z.string(),
    name: z.string(),
    movement_id: movementId,
    thumbnail_url: z.string().nullable(),
    equipment: z.array(z.string()),
    muscle: z.string().describe('The muscle it was chosen for'),
    superset: z.string().nullable(),
    work_sets: count,
    work_sets_before: count.describe('More than `work_sets` when Readiness took some off'),
    warmup_sets: count,
    reps: z.string().nullable().describe('As planned: `6-10`'),
    rir: z.number().nullable(),
    rest_seconds: count.nullable(),
    load: load.nullable().describe('Null where there is no weight to suggest'),
  })
  .meta({ id: 'SmartLift' });

export const smartWorkoutView = z
  .object({
    plan: smartPlan,
    title: z.string().describe('The day of the split, or the muscles picked'),
    lifts: z.array(lift),
    cardio: z
      .object({
        placement,
        minutes,
        exercise_id: z.string(),
        name: z.string(),
        before: z.object({ placement, minutes }).nullable().describe('Before Readiness eased it'),
      })
      .nullable(),
    work_sets: count,
    work_sets_before: count,
    estimated_minutes: count,
    estimated_minutes_before: count,
  })
  .meta({ id: 'SmartWorkout' });
export type SmartWorkoutJson = z.output<typeof smartWorkoutView>;

export const plannedRef = z
  .object({
    id: z.string(),
    day: calendarDay,
    kind: plannedSessionKind,
    document: plannedSessionDocument,
  })
  .meta({ id: 'SmartPlannedItem' });

export const doneToday = z
  .object({
    workout_id: z.string(),
    kind: z.enum(['lifting', 'cardio']),
    name: z.string().nullable().describe('Of the workout; null when it has none'),
    modality: z.enum(MODALITY_IDS).nullable(),
    minutes: count,
    meters: z.number().min(0),
    covers_day: z.boolean().describe('Enough that nothing more is needed today'),
  })
  .meta({ id: 'SmartDoneToday' });

const advice = z
  .object({
    day: calendarDay.describe('The day the suggestion is for'),
    reason: z.enum(ADVICE_REASONS),
    workout_id: z.string().nullable().describe('The workout in progress'),
    planned: plannedRef.nullable().describe('The plan’s lifting on a later day'),
    done_today: z.array(doneToday),
    from_week_plan: z.boolean().describe('The lifter’s accepted week counted'),
  })
  .meta({ id: 'SmartAdvice' });

const AHEAD_KINDS = [
  'taper',
  'harder',
  'lighterUpper',
  'lighterLegs',
  'easyCardio',
  'noCardio',
] as const;
export type AheadKind = (typeof AHEAD_KINDS)[number];

export const smartProposal = z
  .object({
    today: calendarDay,
    advice,
    goal: z.enum(TRAINING_GOALS),
    has_profile: z.boolean().describe('False until the lifter sets their goal and experience'),
    gym: z.object({ id: z.string(), name: z.string() }).nullable(),
    minutes,
    minutes_choices: z.array(minutes),
    focus: focus.nullable().describe('What was asked for, or what the plan has on that day'),
    muscles: z.array(z.string()).describe('Asked for by hand; empty otherwise'),
    again_today: z.boolean(),
    plan_as_usual: z.boolean(),
    targets: z
      .array(
        z.object({
          muscle: z.string(),
          percent: count.describe('How recovered it is'),
          weekly_sets: count.describe('Hard sets of the last seven days'),
          weekly_target: count,
        }),
      )
      .describe('The muscles the workout trains, the most important first'),
    ahead: z
      .object({
        change: z
          .object({
            kind: z.enum(AHEAD_KINDS),
            planned: plannedRef.nullable(),
            done: doneToday.nullable().describe('Cardio of today, instead of a plan'),
          })
          .nullable()
          .describe('What the plans ahead changed about the workout; null for nothing'),
        planned: z.array(plannedRef).describe('The lifter’s own activities of the next days'),
      })
      .meta({ id: 'SmartAhead' }),
    workout: smartWorkoutView.nullable().describe('Null while a workout is in progress'),
  })
  .meta({ id: 'SmartProposal' });
export type SmartProposalJson = z.output<typeof smartProposal>;

export const smartWish = z
  .object({
    today: calendarDay.optional().describe('The lifter’s day where they are'),
    gym_id: text.nullable().optional().describe('Left out: where they train now; null: no gym'),
    minutes: minutes.optional().describe('The closest offered length is taken'),
    focus: focus.optional(),
    muscles: muscles.optional().describe('Instead of a focus, the most important first'),
    shuffles: z
      .number()
      .int()
      .min(0)
      .max(10_000)
      .optional()
      .describe('Another number, another workout'),
    plan_as_usual: z.boolean().optional().describe('As if nothing were planned ahead'),
    again_today: z.boolean().optional().describe('A second session on a day already trained'),
  })
  .refine(({ focus: asked, muscles: picked }) => asked === undefined || picked === undefined, {
    message: 'Ask for a focus or for muscles, not both',
  })
  .meta({ id: 'SmartWish' });
export type SmartWish = z.output<typeof smartWish>;

const change = z
  .discriminatedUnion('kind', [
    z.object({ kind: z.literal('remove'), slot_id: slotId }),
    z.object({ kind: z.literal('move'), slot_id: slotId, to: count.max(40) }),
    z.object({ kind: z.literal('sets'), slot_id: slotId, count: z.number().int().min(1).max(10) }),
    z.object({ kind: z.literal('replace'), slot_id: slotId, exercise_id: rowId }),
    z.object({ kind: z.literal('add'), exercise_id: rowId }),
    z.object({ kind: z.literal('cardio'), choice: z.enum(BLOCK_CHOICES) }),
  ])
  .meta({ id: 'SmartChange' });
export type SmartChange = z.output<typeof change>;

export const smartChangeBody = z
  .object({ plan: smartPlan, change })
  .meta({ id: 'SmartChangeRequest' });

export const substitutesBody = z
  .object({ plan: smartPlan, slot_id: slotId })
  .meta({ id: 'SmartSubstitutesRequest' });

export const substitutes = z
  .object({
    exercises: z.array(
      z.object({
        exercise_id: z.string(),
        name: z.string(),
        primary_muscles: z.array(z.string()),
        equipment: z.array(z.string()),
        movement_id: movementId,
        thumbnail_url: z.string().nullable(),
        trained: z.boolean().describe('The lifter has done it before'),
      }),
    ),
  })
  .meta({ id: 'SmartSubstitutes' });
export type SubstitutesJson = z.output<typeof substitutes>;

export const startBody = z
  .object({
    id: rowId.optional().describe('Of the workout; the same start sent twice makes one'),
    plan: smartPlan,
    planned_session_id: rowId
      .optional()
      .describe('The item of the weekly plan it was made for; begun early, the item is done by it'),
  })
  .meta({ id: 'SmartStartRequest' });
export type StartSmart = z.output<typeof startBody>;

export const started = z.object({ workout_id: z.string() }).meta({ id: 'SmartStarted' });
export const saveBody = z.object({ plan: smartPlan }).meta({ id: 'SmartSaveRequest' });
export const saved = z.object({ routine_id: z.string() }).meta({ id: 'SmartSaved' });
