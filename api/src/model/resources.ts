import { z } from 'zod';
import type { Collection } from '../engine/sync/collections.js';
import type { DecodedRow } from './decode.js';
import { planDay, planTechnique, weekHead } from './plan-week.js';
import { instant, rowId } from './primitives.js';
import {
  exerciseData,
  loggedSetData,
  dayNoteData,
  plannedSessionData,
  programData,
  programRunData,
  routineData,
  slotChangeData,
  workoutData,
  workoutExerciseData,
  type RowDataOf,
} from './rows.js';

/**
 * What the read endpoints answer: a row's data with its id and last write, flat, children nested.
 * The public API and the MCP server reuse these shapes.
 */
const head = { id: rowId, updated_at: instant };

export const loggedSetResource = loggedSetData.safeExtend(head).meta({ id: 'LoggedSet' });

export const workoutExerciseResource = workoutExerciseData
  .safeExtend({ ...head, sets: z.array(loggedSetResource) })
  .meta({ id: 'WorkoutExercise' });

export const workoutTotalsResource = z
  .object({
    work_sets: z.number().int().describe('Sets that are not warm-ups and hold something done'),
    volume: z.number().describe('Weight × reps of the work sets, in the unit the weights are in'),
    exercises: z.number().int().describe('Exercises with at least one set'),
    duration_seconds: z
      .number()
      .int()
      .nullable()
      .describe(
        'Start to finish, or to the last set of an unfinished workout; null without sets or past six hours',
      ),
    cardio_meters: z.number().describe('Distance of its cardio exercises, warm-ups included'),
    cardio_heart_rate: z
      .number()
      .int()
      .nullable()
      .describe('Average heart rate of its cardio, by the time of the sets that have one'),
  })
  .describe('What the workout amounts to, counted as the app counts it; clients show it as is')
  .meta({ id: 'WorkoutTotals' });

export const workoutResource = workoutData
  .safeExtend({
    ...head,
    exercises: z.array(workoutExerciseResource),
    totals: workoutTotalsResource,
  })
  .meta({ id: 'Workout' });

const kilograms = z.number().min(0);

/** What the planned percentages of an exercise come to (the app's `PercentLoad`). */
export const planLoadResource = z
  .object({
    exercise_id: z.string().describe('The `exercise` of the slot'),
    max_of: z
      .string()
      .describe('Whose one-rep max it counts from: `percentOf` of the slot, else its exercise'),
    one_rep_max_kg: kilograms
      .nullable()
      .describe(
        'The best Epley estimate of the last 120 days, of sets up to 12 reps; null while the log tells none',
      ),
    loads: z
      .array(
        z.object({
          percent: z.string().describe('As the planned set has it: `75`, `75-80`'),
          from_kg: kilograms,
          to_kg: kilograms.describe('The same as `from_kg` for a single percentage'),
        }),
      )
      .describe(
        'Each percentage with its weight, taken down to what the lifter can load in the gym they train at; empty while no weight can be told (no maximum yet, a bodyweight exercise)',
      ),
  })
  .meta({ id: 'PlanLoad' });

const percentLoads = {
  percent_loads: z
    .array(planLoadResource)
    .optional()
    .describe(
      'What the planned `percent`s come to for the lifter now, by exercise; left out of a plan without percentages. Told, never stored: not a part of the document',
    ),
};

/** The answer's part with the weights of a plan; nothing for one without percentages. */
export const withPlanLoads = (loads: PlanLoadResource[] | null | undefined) =>
  loads == null ? {} : { percent_loads: loads };

export const routineResource = routineData
  .safeExtend({
    ...head,
    ...percentLoads,
    last_trained_at: instant
      .nullable()
      .describe('When a workout was last started from it; null for never'),
  })
  .meta({ id: 'Routine' });

export const exerciseResource = exerciseData.safeExtend(head).meta({ id: 'Exercise' });

/** One exercise in full; one of the library the lifter never changed is there too. */
export const exerciseDetailResource = exerciseData
  .safeExtend({
    id: rowId,
    updated_at: instant
      .nullable()
      .describe('Null for an exercise of the library the lifter never changed'),
    counts_from: instant
      .nullable()
      .describe(
        'Tips and the values shown in empty sets count from the last workout started by then; null: from all of them',
      ),
  })
  .meta({ id: 'ExerciseDetail' });
export type ExerciseDetailResource = z.infer<typeof exerciseDetailResource>;

export const plannedSessionResource = plannedSessionData
  .safeExtend(head)
  .meta({ id: 'PlannedSession' });

export const dayNoteResource = dayNoteData.safeExtend(head).meta({ id: 'DayNote' });

export const programRunResource = programRunData.safeExtend(head).meta({ id: 'ProgramRun' });
export const slotChangeResource = slotChangeData.safeExtend(head).meta({ id: 'SlotChange' });

export const programSummaryResource = z
  .object({ ...head, name: z.string(), run: programRunResource.nullable() })
  .meta({ id: 'ProgramSummary' });

export const programWeekResource = z
  .object({
    program_id: rowId,
    name: z.string(),
    description: z.string().nullable(),
    effort: z.unknown().optional(),
    cycle_days: z
      .number()
      .int()
      .nullable()
      .describe('How many days a week of the program takes where it is not seven, e.g. 10'),
    cycle: z.number().int().describe("The run the lifter's changes are counted for; 1 before any"),
    techniques: z.array(planTechnique),
    week_list: z.array(z.object(weekHead)).describe('Every week, by its number'),
    week: z
      .object({ ...weekHead, days: z.array(planDay) })
      .describe('The days the week trains, with what the lifter changed in them for the run'),
    ...percentLoads,
  })
  .meta({ id: 'ProgramWeekView' });
export type ProgramWeekResource = z.infer<typeof programWeekResource>;

export const programResource = programData
  .safeExtend({
    ...head,
    run: programRunResource.nullable(),
    changes: z.array(slotChangeResource).describe("The lifter's changes, oldest first"),
    trained: z
      .object({
        week: z
          .number()
          .int()
          .min(0)
          .describe('The last week of the current cycle with a workout in it; 0 for none'),
        day_ids: z.array(z.string()).describe('The days with a workout in any cycle'),
      })
      .describe(
        'What the log holds in place: these days stay in the program and the weeks up to `week` ' +
          'keep their numbers',
      ),
    ...percentLoads,
  })
  .meta({ id: 'Program' });

/** `{ id, updated_at, ...data }` of a row. */
export function flat<C extends Collection>(
  row: DecodedRow<C>,
): RowDataOf<C> & { id: string; updated_at: string } {
  return { ...row.data, id: row.id, updated_at: row.updatedAt };
}

export type PlanLoadResource = z.output<typeof planLoadResource>;
export type RoutineResource = z.output<typeof routineResource>;
export type ExerciseResource = z.output<typeof exerciseResource>;
export type ProgramResource = z.output<typeof programResource>;
export type ProgramSummaryResource = z.output<typeof programSummaryResource>;
export type WorkoutResource = z.output<typeof workoutResource>;
export type PlannedSessionResource = z.output<typeof plannedSessionResource>;
