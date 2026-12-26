import { z } from 'zod';
import type { Collection } from '../engine/sync/collections.js';
import {
  plannedSessionDocument,
  programDocument,
  routineDocument,
  slotPatch,
} from './documents.js';
import { gymWeights } from './gym-weights.js';
import {
  calendarDay,
  instant,
  nullableInstant,
  nullableInt,
  nullableText,
  programPositionFields,
  rowId,
  setType,
  stepList,
  textList,
  wholePosition,
} from './primitives.js';
import { DAY_KEYED, wellnessCheckInData, wellnessDayData } from './wellness.js';

/**
 * The fields of each kind of row besides `id`, `updated_at` and `deleted`, named as the database
 * columns. One description serves the sync contract, the read endpoints and the OpenAPI document.
 */

export const exerciseData = z
  .object({
    name: z.string().min(1).max(500),
    primary_muscles: textList,
    secondary_muscles: textList,
    equipment: textList,
    video_url: nullableText,
    note: nullableText,
    substitution_ids: textList,
    input_mode: z
      .string()
      .max(40)
      .nullable()
      .default(null)
      .describe(
        'How sets are recorded by default: numeric, text, time, distance; null is weight and reps',
      ),
    source: z.enum(['library', 'program', 'own']),
    library_id: z.string().max(200).nullable().default(null),
    instructions: stepList,
    is_archived: z.boolean().default(false),
  })
  .meta({ id: 'ExerciseData' });

export const gymData = z
  .object({
    name: z.string().min(1).max(500),
    equipment: textList.describe(
      'Ids of the equipment catalogue (such as dumbbell, leg-press); any id is kept',
    ),
    position: z.number().int().min(0).default(0),
    note: nullableText,
    weights: gymWeights.nullable().default(null),
  })
  .meta({ id: 'GymData' });

export const settingData = z
  .object({ value: z.json().describe('Any JSON value') })
  .meta({ id: 'SettingData' });

export const programData = z
  .object({
    name: z.string().min(1).max(500),
    document: programDocument,
    original: programDocument.nullable().default(null),
  })
  .meta({ id: 'ProgramData' });

/** A day of a run the lifter skipped; training it anyway takes the entry away. */
export const skippedDay = z
  .object({
    cycle: z.number().int().min(1),
    week_number: z.number().int().min(1),
    day_id: z.string().min(1).max(200),
    skipped_at: instant,
  })
  .meta({ id: 'SkippedDay' });

export const programRunData = z
  .object({
    cycle: z.number().int().min(1),
    is_active: z.boolean(),
    started_at: instant,
    paused_at: nullableInstant,
    next_week_number: nullableInt,
    next_day_id: z.string().max(200).nullable().default(null),
    next_set_at: nullableInstant,
    skipped_days: z
      .array(skippedDay)
      .max(2000)
      .default([])
      .describe(
        'Days the lifter chose not to train, of every cycle; up next steps over them (ADR 0007)',
      ),
  })
  .meta({ id: 'ProgramRunData' });

export const slotChangeData = z
  .object({
    program_id: rowId,
    slot_id: rowId,
    cycle: z.number().int(),
    week_number: z.number().int(),
    day_id: rowId,
    patch: slotPatch.nullable().default(null),
    changed_at: nullableInstant,
  })
  .meta({ id: 'SlotChangeData' });

export const routineFolderData = z
  .object({
    name: z.string().min(1).max(200),
    sort_order: z.number().int().min(0).default(0).describe('Place among the folders, from 0'),
    created_at: instant,
    edited_at: instant,
  })
  .meta({ id: 'RoutineFolderData' });

export const routineData = z
  .object({
    name: z.string().min(1).max(500),
    document: routineDocument,
    sort_order: z.number().int().min(0).default(0),
    created_at: instant,
    edited_at: instant,
    folder_id: rowId
      .nullable()
      .default(null)
      .describe('The folder it is filed in; null for none (or a folder that is gone)'),
  })
  .meta({ id: 'RoutineData' });

/**
 * A workout's Readiness mark (docs/wellness/READINESS_PLAN.md §11.8). Health data: never logged.
 * Keys the server does not know are kept as they come.
 */
export const workoutReadiness = z
  .looseObject({
    level: z.enum(['hold', 'lighter']).describe('How the workout was eased'),
    band: z
      .enum(['low', 'moderate', 'high'])
      .optional()
      .describe('The morning’s Readiness band the level came from'),
    score: z.number().int().min(0).max(100).optional().describe('The morning’s Readiness score'),
    removed: z
      .record(z.string().min(1).max(500), z.array(z.number().int().min(0)).max(500))
      .optional()
      .describe('Working sets the app took out, by slot id: their indexes among the working sets'),
    patched: z
      .array(z.string().min(1).max(500))
      .max(500)
      .optional()
      .describe('Slots the app gave one more rep in reserve'),
    cardio: z
      .record(z.string().min(1).max(500), slotPatch)
      .optional()
      .describe(
        'Cardio slots the app made easier (zone 2, shorter), by slot id: their set lists as ' +
          'they were before (`warmups`, `sets`, `extensions`), so Undo puts them back',
      ),
  })
  .meta({ id: 'WorkoutReadiness' });

export const workoutData = z
  .object({
    started_at: instant,
    completed_at: nullableInstant,
    ...programPositionFields,
    plan: routineDocument.nullable().default(null),
    routine_id: z.string().max(200).nullable().default(null),
    name: nullableText,
    exercise_order: z
      .array(z.string().min(1).max(500))
      .max(500)
      .nullable()
      .default(null)
      .describe(
        'The order the lifter put the exercises in for this workout: plan slot ids, `/exerciseId` ' +
          'for one outside the plan; null keeps the plan order',
      ),
    slot_patches: z
      .record(z.string().min(1).max(500), slotPatch)
      .nullable()
      .default(null)
      .describe(
        "What the lifter changed about a program day's exercises for this workout only: a JSON " +
          'merge patch of slot fields per slot id, laid over the day as the run plans it; null ' +
          'for none',
      ),
    imported_from: z
      .enum(['apple_health', 'health_connect'])
      .nullable()
      .default(null)
      .describe(
        'The health store another app recorded this workout in, when the app imported it from ' +
          'there; null for a workout logged in the app',
      ),
    readiness: workoutReadiness
      .nullable()
      .default(null)
      .describe(
        "The workout's Readiness mark: started at last time's weights (`hold`) or made lighter " +
          '(`lighter`) for the day’s Readiness; null for an ordinary workout, and always null ' +
          'for a coach acting for the client (health data)',
      ),
    note: z
      .string()
      .max(5000)
      .nullable()
      .default(null)
      .describe(
        "The lifter's note on the whole workout: how it went, what to change; null for none",
      ),
    paused_seconds: z
      .number()
      .int()
      .min(0)
      .default(0)
      .describe("Seconds in pauses already ended; the workout's time leaves them out"),
    paused_at: instant
      .nullable()
      .default(null)
      .describe('When the pause going on now began; null while the workout runs'),
  })
  .superRefine(wholePosition)
  .meta({ id: 'WorkoutData' });

export const workoutExerciseData = z
  .object({
    workout_id: rowId,
    position: z.number().int().min(0),
    exercise_id: rowId,
    slot_id: z.string().max(200).nullable().default(null),
    skipped: z.boolean().default(false),
    extra_sets: z.record(z.string(), z.number().int().min(0)).nullable().default(null),
    removed_sets: z
      .record(z.string(), z.array(z.number().int().min(0)).max(500))
      .nullable()
      .default(null)
      .describe(
        'Sets taken out of this workout only, per set type: their indexes among the sets of that ' +
          'type, planned or added. They are neither shown nor asked for, and count as not done. ' +
          'Null when none',
      ),
    completed_at: nullableInstant.describe(
      'When the lifter completed the exercise with planned sets left undone; the sets not logged ' +
        'were not done (neither performed nor failed). Null when not completed early',
    ),
  })
  .meta({ id: 'WorkoutExerciseData' });

/** Details of a cardio set beyond its time and distance; every field optional. */
export const cardioDetails = z
  .object({
    incline: z.number().min(-10).max(40).optional().describe('Treadmill or walk incline, %'),
    level: z.number().min(0).max(100).optional().describe('Machine level or resistance'),
    cadence: z
      .number()
      .min(0)
      .max(400)
      .optional()
      .describe('Steps, strokes or revolutions a minute'),
    hr: z.number().int().min(20).max(250).optional().describe('Average heart rate, beats a minute'),
    kcal: z.number().min(0).max(10000).optional().describe('Calories the machine shows'),
    elev: z.number().min(0).max(20000).optional().describe('Metres climbed on a ride or a hike'),
    pool: z.number().int().min(1).max(200).optional().describe('Pool length of a swim, metres'),
    laps: z.number().int().min(0).max(10000).optional().describe('Pool lengths swum'),
    stroke: z
      .enum(['freestyle', 'breaststroke', 'backstroke', 'butterfly', 'mixed'])
      .optional()
      .describe('Swimming stroke used most'),
    effort: z
      .number()
      .int()
      .min(1)
      .max(10)
      .optional()
      .describe('How hard it felt, 1 to 10 (a session without pace or machine)'),
    splits: z
      .array(z.number().int().min(0).max(86400))
      .max(1000)
      .optional()
      .describe('Moving seconds of each split of a GPS-recorded outing; the last may be partial'),
    splitM: z
      .number()
      .int()
      .min(100)
      .max(10000)
      .optional()
      .describe('Length of a split in metres: 1000 (km) or 1609 (mile)'),
    zones: z
      .array(z.number().int().min(0).max(86400))
      .length(5)
      .optional()
      .describe('Seconds a watch measured in each heart-rate zone, zone 1 first'),
    hrMax: z
      .number()
      .int()
      .min(20)
      .max(250)
      .optional()
      .describe('Highest heart rate a watch measured, beats a minute'),
  })
  .describe(
    'Cardio details (incline, level, cadence, heart rate, calories; pool, lengths and stroke of a swim; climb; effort; splits of a GPS-recorded outing; time in heart-rate zones; the route itself stays on the phone); null for most sets',
  )
  .meta({ id: 'CardioDetails' });

const field = cardioDetails.shape;
/** The details a lifter types; null takes one off. What a watch measured is not among them. */
export const cardioDetailsChange = cardioDetails.extend({
  incline: field.incline.nullable().optional(),
  level: field.level.nullable().optional(),
  cadence: field.cadence.nullable().optional(),
  hr: field.hr.nullable().optional(),
  kcal: field.kcal.nullable().optional(),
  elev: field.elev.nullable().optional(),
  pool: field.pool.nullable().optional(),
  laps: field.laps.nullable().optional(),
  stroke: field.stroke.nullable().optional(),
  effort: field.effort.nullable().optional(),
});

export const loggedSetData = z
  .object({
    workout_exercise_id: rowId,
    type: setType,
    set_index: z.number().int().min(0),
    weight: z.number().nullable().default(null),
    weight_text: z.string().max(200).nullable().default(null),
    reps: nullableInt,
    seconds: nullableInt,
    rir: z
      .number()
      .nullable()
      .default(null)
      .describe('Reps in reserve; null when the set has none (always for a warm-up)'),
    rest_seconds_actual: nullableInt,
    meters: z
      .number()
      .min(0)
      .nullable()
      .default(null)
      .describe('Distance of the set in meters (cardio); null when it has none'),
    cardio: cardioDetails.nullable().default(null),
    logged_at: instant,
    modified_at: nullableInstant,
  })
  .meta({ id: 'LoggedSetData' });

export const exerciseNoteData = z
  .object({
    exercise_id: rowId,
    body: z.string().max(20_000),
    created_at: instant,
    edited_at: nullableInstant,
    ...programPositionFields,
    sort_order: z
      .number()
      .int()
      .min(0)
      .nullable()
      .default(null)
      .describe(
        "The note's place among the exercise's notes, from 0; the first is the one a workout " +
          'shows. Null for a note never placed: those follow the placed ones, newest first',
      ),
  })
  .superRefine(wholePosition)
  .meta({ id: 'ExerciseNoteData' });

export const progressResetData = z.object({ reset_at: instant }).meta({ id: 'ProgressResetData' });

/** The id of a day of the standing week: its weekday, `1` (Monday) to `7` (Sunday). */
export const weekday = z
  .string()
  .regex(/^[1-7]$/)
  .describe('Weekday: 1 is Monday, 7 is Sunday');

/** A day of the standing week; the row's `id` is the weekday ({@link weekday}). */
export const weekPlanDayData = z
  .object({ routine_id: rowId.describe('The routine trained that weekday; it may be gone') })
  .meta({ id: 'WeekPlanDayData' });

export const dayMoveData = z
  .object({ from_day: calendarDay, to_day: calendarDay, moved_at: instant })
  .meta({ id: 'DayMoveData' });

/** What an item of the weekly plan is: a strength or cardio session, or an explicit rest day. */
export const PLANNED_SESSION_KINDS = ['strength', 'cardio', 'rest'] as const;

export const plannedSessionKind = z
  .enum(PLANNED_SESSION_KINDS)
  .describe('strength or cardio session, or rest: an explicit rest day');

/** An item of the weekly plan on a calendar day of the lifter. */
export const plannedSessionData = z
  .object({
    day: calendarDay,
    kind: plannedSessionKind,
    sort_order: z.number().int().min(0).default(0).describe('Place within the day, from 0'),
    document: plannedSessionDocument.default({}),
    created_at: instant,
    edited_at: instant,
  })
  .meta({ id: 'PlannedSessionData' });

/**
 * A coach's note for a calendar day of the client, or for one planned session of that day. Only
 * the coach writes it; the client's devices set `read_at` alone (docs/adr/0005-coach-features.md).
 */
export const dayNoteData = z
  .object({
    day: calendarDay,
    planned_session_id: z
      .string()
      .min(1)
      .max(200)
      .nullable()
      .default(null)
      .describe('The planned session of that day the note is about; null for the whole day'),
    body: z.string().trim().min(1).max(2000).describe('The note as the coach wrote it'),
    author_id: z.uuid().describe('User id of the coach who wrote it'),
    author_name: z
      .string()
      .min(1)
      .max(80)
      .nullable()
      .default(null)
      .describe('Display name of the coach when the note was written'),
    written_at: instant,
    read_at: nullableInstant.describe('When the client marked it read; a new text clears it'),
  })
  .meta({ id: 'DayNoteData' });

export const bodyWeightData = z
  .object({ day: calendarDay, kilograms: z.number().gt(0).lt(1000) })
  .meta({ id: 'BodyWeightData' });

/** The kinds of body measurement the REST API takes; sync takes any {@link measurementKind}. */
export const MEASUREMENT_KINDS = [
  'body_fat',
  'neck',
  'shoulders',
  'chest',
  'waist',
  'hips',
  'biceps_left',
  'biceps_right',
  'forearm_left',
  'forearm_right',
  'thigh_left',
  'thigh_right',
  'calf_left',
  'calf_right',
] as const;

export type MeasurementKind = (typeof MEASUREMENT_KINDS)[number];

/** A kind of measurement; open, so a newer app can add kinds an older server passes through. */
export const measurementKind = z
  .string()
  .regex(/^[a-z][a-z0-9_]{0,39}$/)
  .describe('What was measured, e.g. waist or body_fat');

export const bodyMeasurementData = z
  .object({
    day: calendarDay,
    kind: measurementKind,
    value: z.number().gt(0).lt(1000).describe('Centimetres; percent for body_fat'),
  })
  .meta({ id: 'BodyMeasurementData' });

/** The data schema of every collection. */
export const ROW_DATA = {
  exercises: exerciseData,
  gyms: gymData,
  settings: settingData,
  programs: programData,
  program_runs: programRunData,
  slot_changes: slotChangeData,
  routine_folders: routineFolderData,
  routines: routineData,
  workouts: workoutData,
  workout_exercises: workoutExerciseData,
  logged_sets: loggedSetData,
  exercise_notes: exerciseNoteData,
  progress_resets: progressResetData,
  week_plan_days: weekPlanDayData,
  day_moves: dayMoveData,
  planned_sessions: plannedSessionData,
  day_notes: dayNoteData,
  body_weights: bodyWeightData,
  body_measurements: bodyMeasurementData,
  wellness_days: wellnessDayData,
  wellness_check_ins: wellnessCheckInData,
} as const satisfies Record<Collection, z.ZodType>;

export type RowDataOf<C extends Collection> = z.output<(typeof ROW_DATA)[C]>;

/**
 * The ids a collection takes: a weekday for the standing week, the calendar day for a collection
 * with one row a day, any row id elsewhere.
 */
export function rowIdOf(collection: Collection): z.ZodType<string> {
  if (collection === 'week_plan_days') return weekday;
  return isDayKeyed(collection) ? calendarDay : rowId;
}

/** Whether a row of `collection` has the day as its id, and the same day in `data.day`. */
export function isDayKeyed(collection: Collection): boolean {
  return (DAY_KEYED as readonly string[]).includes(collection);
}

/** The database columns of a collection's data, in the order of its schema. */
export function dataColumns(collection: Collection): string[] {
  const schema = ROW_DATA[collection] as z.ZodObject;
  return Object.keys(schema.shape);
}
