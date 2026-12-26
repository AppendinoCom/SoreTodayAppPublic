import { z } from 'zod';

/**
 * Documents the app reads and writes as one piece. The server checks their frame and keeps
 * everything else as it comes, so a newer app can add fields without a server release.
 */

/**
 * The part a planned set plays in a structured cardio session and how hard; the app's
 * `CardioTarget`. `kind` is `warmup`, `steady`, `work`, `recovery` or `cooldown`; `effort` 1–10
 * stands for a heart-rate zone and `zoneTo` is the top zone of a span. The parts of one interval
 * set carry the same `block` number (1, 2, … per session): work and rest alternate, the set's
 * rounds are its work parts and it may end on a rest, so the app reopens it as one block
 * (`7 × 0:30 / 0:30`). Parts outside an interval set have no `block`.
 */
export const cardioTargetDocument = z
  .looseObject({
    kind: z.string().optional(),
    effort: z.number().optional(),
    zoneTo: z.number().int().optional(),
    guide: z.string().optional(),
    block: z.number().int().min(1).optional(),
  })
  .meta({ id: 'CardioTargetDocument' });

/**
 * A planned set of a slot; the app's `PlannedSet`. `rir` is optional: a warm-up never has one. A
 * cardio set has its time (`seconds`) or distance (`meters`) and, in a structured session,
 * `cardio`. A stored `percent` is not checked here: one no reader understands counts as none, and
 * a synced plan is never turned away for it. Writes through REST are (`percent-check.ts`).
 */
export const plannedSetDocument = z
  .looseObject({
    type: z.string().optional(),
    rir: z.number().nullable().optional(),
    percent: z
      .string()
      .optional()
      .describe(
        'How heavy the set is, in percent of the one-rep max: `75` or a range, `75-80`; over 100 is allowed. The max is that of the slot’s exercise, or of its `percentOf`. A set may have this and a `rir`. What it comes to in kilograms is told by `percent_loads` of the routine, the program or the plan of the day',
      ),
    cardio: cardioTargetDocument.optional(),
  })
  .meta({ id: 'PlannedSetDocument' });

/**
 * An ordered list of labelled values a set's load is picked from instead of a weight (band
 * colours, machine levels); the app's `ChoiceScale`. `laterIs` says whether a value further down
 * the list is harder or easier. A logged set keeps the label it was picked as in `weight_text`;
 * `aka` holds a value's former labels, so renamed values still find their sets. With `source`
 * `gymBands` the values are the bands of the gym the workout is in (`GymWeights.bands`), `band`
 * says what the band does (`assistance`: a lighter band is harder, `No band` hardest;
 * `resistance`: the band is the load) and `values` is only a plain colour ladder for readers
 * that do not know gyms. `target` is the value the plan aims at.
 */
export const choiceScaleDocument = z
  .looseObject({
    laterIs: z.enum(['harder', 'easier']).optional(),
    source: z.enum(['own', 'gymBands']).optional(),
    band: z.enum(['assistance', 'resistance', 'addedToWeight']).optional(),
    target: z.string().min(1).optional(),
    values: z.array(
      z.looseObject({
        label: z.string().min(1),
        color: z
          .string()
          .regex(/^#[0-9a-fA-F]{6}$/)
          .optional(),
        aka: z.array(z.string()).optional(),
      }),
    ),
  })
  .meta({ id: 'ChoiceScaleDocument' });

/**
 * One exercise position in a routine, with a stable id the log and notes refer to. `input` is how
 * its sets are logged (`numeric` when absent, `time`, `text`, `distance` or `choice`); in `choice`
 * the load is one value of `choices`.
 */
export const slotDocument = z
  .looseObject({
    id: z.string().min(1),
    exercise: z.string().optional(),
    sets: z.array(plannedSetDocument).optional(),
    input: z.string().optional(),
    choices: choiceScaleDocument.optional(),
    percentOf: z
      .string()
      .optional()
      .describe(
        'Id of the exercise whose one-rep max the `percent` of its sets counts from, e.g. the back squat for a pause squat. Left out: the exercise of the slot. Another exercise in the slot takes it away',
      ),
  })
  .meta({ id: 'SlotDocument' });
export type SlotDocument = z.output<typeof slotDocument>;

/**
 * Whether a program, or a standalone routine, tracks effort (RIR/RPE) whatever the lifter's
 * setting says: `on` or `off`. Left out, it follows the setting (`trackEffort` in the app
 * settings). Where effort is not tracked, no set asks for it and targets are not shown; targets
 * and logged effort stay in the data.
 */
const effortTracking = z
  .enum(['on', 'off'])
  .optional()
  .describe("`on` or `off` whatever the lifter's setting says; left out: follows the setting");

/** A routine: slots with their planned sets; the app's `Routine`. */
export const routineDocument = z
  .looseObject({
    id: z.string().min(1),
    name: z.string(),
    slots: z.array(slotDocument).optional(),
    effort: effortTracking,
    note: z
      .string()
      .max(2000)
      .optional()
      .describe("The lifter's note on the routine, shown at the top of each workout of it"),
    origin: z
      .string()
      .optional()
      .describe(
        'Id of the ready-made routine or day this is a copy of (`GET /v1/catalog/plans`); it stays when the copy is renamed, edited or copied again',
      ),
  })
  .meta({ id: 'RoutineDocument' });

/**
 * A week of a program; the app's `ProgramWeek`. `kind` says whether it is a `normal`, an `intro`
 * or a `deload` week. Without `kind` the week's label decides: one containing "deload" (any case)
 * makes a deload week, "intro" as a word an intro week, anything else a normal week; an explicit
 * `kind` always wins over the label. In intro and deload weeks the lifter is not meant to chase
 * the RIR/RPE target, and the sets logged in them count neither as progress nor as a regression.
 */
export const programWeekDocument = z
  .looseObject({
    label: z.string().nullable().optional(),
    note: z.string().nullable().optional(),
    kind: z
      .enum(['normal', 'intro', 'deload'])
      .optional()
      .describe('Left out: read from the label ("deload" → deload, the word "intro" → intro)'),
  })
  .meta({
    id: 'ProgramWeekDocument',
    description:
      'A week of a program. `kind` is normal, intro or deload; without it the label decides ("deload" anywhere → deload, the word "intro" → intro, else normal) and an explicit kind always wins. Intro and deload weeks do not chase the RIR/RPE target; their sets count neither as progress nor as a regression.',
  });

/** A program: days (routines) in a cycle and weeks that change them; the app's `Program`. */
export const programDocument = z
  .looseObject({
    id: z.string().min(1),
    name: z.string(),
    days: z.array(routineDocument),
    weeks: z.array(programWeekDocument).optional(),
    effort: effortTracking,
  })
  .meta({ id: 'ProgramDocument' });

export type ProgramDocumentInput = z.output<typeof programDocument>;

/** A JSON merge patch of a slot. */
export const slotPatch = z.record(z.string(), z.json()).meta({ id: 'SlotPatch' });

/** What a strength item of the weekly plan trains: a program day, a routine or a smart pick. */
export const plannedStrengthDocument = z
  .looseObject({
    source: z.enum(['program', 'routine', 'smart']).optional(),
    programId: z.string().max(200).optional(),
    weekNumber: z.number().int().optional(),
    dayId: z.string().max(200).optional(),
    routineId: z.string().max(200).optional(),
    focus: z.enum(['fullBody', 'upper', 'lower', 'push', 'pull', 'legs']).optional(),
    easyWeek: z.enum(['intro', 'deload']).optional(),
    legHeavy: z.boolean().optional(),
  })
  .meta({ id: 'PlannedStrengthDocument' });

/**
 * A part of a planned cardio session, as a planned set of a slot has it; the app's
 * `CardioSegment`. The parts of one interval set carry the same `cardio.block` number.
 */
export const cardioSegmentDocument = z
  .looseObject({
    seconds: z.number().int().min(1).max(86_400).optional(),
    meters: z.number().gt(0).max(1_000_000).optional(),
    cardio: cardioTargetDocument,
  })
  .refine((part) => part.seconds !== undefined || part.meters !== undefined, {
    message: 'A part needs its time (seconds) or its distance (meters)',
  })
  .refine((part) => !('x' in part), { message: 'Write every part out; `x` is not read here' })
  .meta({ id: 'CardioSegmentDocument' });

/** The most parts one session has: 100 blocks with a few long interval sets among them. */
const MAX_SEGMENTS = 1000;

/** The kind of cardio of a cardio item of the weekly plan. */
export const plannedCardioDocument = z
  .looseObject({
    type: z
      .enum(['easy', 'long', 'tempo', 'intervals', 'hills', 'hiit', 'recoveryWalk', 'runWalk'])
      .optional(),
    modality: z.string().max(100).optional().describe('Id of the modality, e.g. run, bike, row'),
    zone: z.number().int().min(1).max(5).optional().describe('Heart rate zone, 1 to 5'),
    afterLifting: z
      .boolean()
      .optional()
      .describe('A block right after the lifting of its day, not a session of its own'),
    segments: z
      .array(cardioSegmentDocument)
      .min(1)
      .max(MAX_SEGMENTS)
      .optional()
      .describe(
        'The session as it was built from blocks: every part written out in order, warm-ups first, in the shape of the planned sets of a slot. Left out, the session is laid out from `type`, `modality` and the minutes on the day. Whoever changes the activity or the minutes writes new parts or leaves them out',
      ),
  })
  .meta({ id: 'PlannedCardioDocument' });

/** The activity type of an item the lifter planned themselves. */
export const activityTypes = [
  'run',
  'ride',
  'swim',
  'hike',
  'sport',
  'strength',
  'hardDay',
  'rest',
] as const;

/** An activity the lifter planned themselves: what, how far and how hard, and how it went. */
export const plannedActivityDocument = z
  .looseObject({
    type: z.enum(activityTypes),
    modality: z
      .string()
      .max(100)
      .optional()
      .describe(
        'Id of the cardio modality when more exact than the type, e.g. rowing, treadmill, bike, ski-erg (a sport with a rower is a row)',
      ),
    distanceKm: z.number().min(0).max(1000).optional(),
    effort: z.enum(['easy', 'moderate', 'hard']).optional(),
    importance: z
      .enum(['routine', 'key', 'race'])
      .optional()
      .describe(
        'How much it matters: routine (default) only nudges the plan; key keeps the 48 hours before it free of heavy work for the part it loads; race also makes the lifting of the two weeks before it lighter',
      ),
    repeat: z
      .looseObject({
        every: z.literal('week'),
        until: z.iso.date().optional().describe('The last day a week of it may fall on'),
      })
      .optional()
      .describe(
        'Makes the item the template of a weekly series on its weekday from its day: reads list each week as `<id>@<YYYY-MM-DD>` and never the template; put an item of that id to change, skip or move one week',
      ),
    proposals: z
      .record(z.string().max(40), z.enum(['swapped', 'lighter', 'applied', 'declined']))
      .optional()
      .describe(
        "The lifter's answers to the app's proposals about program days this activity raised, by `day:<YYYY-MM-DD>`",
      ),
    skipped: z.boolean().optional(),
    done: z.boolean().optional(),
  })
  .meta({ id: 'PlannedActivityDocument' });

/**
 * The details of an item of the weekly plan; the app's planned session. `reason` is a code the
 * app words (`programSchedule`, `zone2Base`, `restAfterHard`, …); the server never sends text.
 */
export const plannedSessionDocument = z
  .looseObject({
    title: z.string().max(500).optional().describe('Name of the routine or program day'),
    minutes: z.number().int().min(0).max(1440).optional(),
    reason: z
      .string()
      .max(60)
      .optional()
      .describe(
        'Why it is planned, as a code: programSchedule, programNext, routinePlan, splitRotation, zone2Base, zone2Support, hardSession, longSession, easyWeek, restAfterHard, restBeforeHard, restDay, added, yourPlan',
      ),
    strength: plannedStrengthDocument.optional(),
    cardio: plannedCardioDocument.optional(),
    workoutId: z.string().max(200).optional().describe('The workout started from it'),
    fixed: z
      .boolean()
      .optional()
      .describe('The lifter put it there: the planner plans around it and never moves it'),
    activity: plannedActivityDocument.optional(),
    seriesId: z
      .string()
      .max(200)
      .optional()
      .describe('The template of the weekly series this item is one week of'),
  })
  .meta({ id: 'PlannedSessionDocument' });
