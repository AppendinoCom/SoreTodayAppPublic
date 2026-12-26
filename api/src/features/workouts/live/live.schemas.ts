import { z } from 'zod';
import { PROGRESSION_RULES } from '../../../engine/progression/progression-rule.js';
import { RULE_OUTCOMES } from '../../../engine/progression/rule-step.js';
import { TIP_TRENDS } from '../../../engine/tips/sheet-tips.js';
import { TIP_REASONS } from '../../../engine/tips/tip.js';
import { weekKinds } from '../../../engine/plan/week-kind.js';
import { BAR_KINDS } from '../../../engine/workout/exercise-load.js';
import { guidePart } from '../../../model/cardio-guide.js';
import { plannedSetDocument, slotDocument } from '../../../model/documents.js';
import { exerciseNoteResource, noteText } from '../../../model/exercise-note.js';
import { instant, rowId, setType } from '../../../model/primitives.js';
import { loggedSetResource, planLoadResource } from '../../../model/resources.js';
import { cardioDetailsChange } from '../../../model/rows.js';

/** The contract of a workout in progress: how it is laid out, and the changes made to it. */

const number = z.number().nullable();
const whole = z.number().int().min(0).nullable();

const setValues = z
  .object({
    weight: number.describe('Kilograms'),
    weight_text: z.string().nullable(),
    reps: whole,
    seconds: whole,
    meters: number,
    rir: number,
  })
  .meta({ id: 'SetValues' });

const tip = z
  .object({
    reason: z
      .enum([...TIP_REASONS, 'harderChoice'])
      .describe('Why; `harderChoice` is the next value of a list or the next band'),
    trend: z.enum(TIP_TRENDS).describe('Against what it starts from; always steady on a warm-up'),
    weight: number.describe('Kilograms, a weight the gym and the plates can make'),
    weight_text: z.string().nullable().describe('The value to pick from `choices`'),
    reps_min: number.describe('The reps to aim for; both the same for a single number'),
    reps_max: number,
    or_more: z.boolean().describe('The reps are a minimum: as many as possible'),
    seconds: number.describe('The time to hold, for an exercise logged by time'),
    rir: number.describe('The effort to aim for, where the plan leaves it out on this set'),
    base_weight: number.describe('The weight it starts from'),
    base_weight_text: z.string().nullable(),
    base_reps: number.describe('The reps done at it'),
    factor: number.describe('The share of the weight it starts from, where the reason is a share'),
    percent: z
      .string()
      .nullable()
      .describe('With the reason `percent`, what the plan asks for: `75`, `75-80`'),
    one_rep_max: number.describe('The one-rep max that percentage counts from, kilograms'),
    values: setValues.describe('What to fill the empty fields of the set with to follow it'),
  })
  .meta({ id: 'SetTip' });

const liveLine = z
  .object({
    type: setType,
    set_index: z.number().int().describe('Place among the sets of its type, from 0'),
    extra: z.boolean().describe('On top of the plan: added by the lifter, or logged beyond it'),
    removable: z.boolean().describe('False for the last set that counts'),
    planned: plannedSetDocument.nullable(),
    logged: loggedSetResource.nullable(),
    previous: setValues
      .nullable()
      .describe('The same set in the last workout the exercise was trained in'),
    suggested: setValues
      .nullable()
      .describe(
        'What to fill the fields with without a `tip`: what the plan itself asks for as a ' +
          'percentage of a known one-rep max, else the best earlier set of this place',
      ),
    tip: tip
      .nullable()
      .describe(
        "What to do in this set and why, by the lifter's past, today's sets, the week, the gym " +
          'and the progression rule; null where nothing can be said and in a finished workout',
      ),
  })
  .meta({ id: 'LiveSet' });

const cardioGuide = z
  .object({
    parts: z.array(guidePart).describe('A part for each of the planned sets, in order'),
    run_walk: z.boolean().describe('Its hard parts are runs between walks'),
    goal: z
      .object({
        kind: z.enum(['none', 'time', 'distance']),
        value: z.number().nullable().describe('Seconds or metres'),
      })
      .nullable()
      .describe('Of a session started freely: one part that only the lifter ends'),
  })
  .meta({ id: 'CardioGuide' });

const progressionStep = z
  .object({
    rule: z.enum(PROGRESSION_RULES),
    outcome: z.enum(RULE_OUTCOMES).describe('What the rule concluded from the last session'),
    weight: number.describe('What it asks for today, kilograms; null without a weight'),
    base_weight: number.describe('The weight of the last session'),
    reps: number.describe("The reps it asks for; null keeps the plan's"),
    seconds: number,
    base_seconds: number,
    reached: number.describe('The reps that earned the step'),
    misses: z.number().int().describe('Missed sessions in a row'),
    miss_limit: number.describe('How many of them lower the weight'),
  })
  .meta({ id: 'ProgressionStep' });

const liveExercise = z
  .object({
    key: z.string().describe('Tells the exercises of the workout apart: `<slot id>/<exercise id>`'),
    place: z.string().describe('Its name in `order_exercises`'),
    exercise_id: rowId,
    slot_id: z.string().nullable().describe('The slot its sets are logged under'),
    slot: slotDocument.nullable().describe('Its slot of the plan; null outside the plan'),
    name: z.string().nullable(),
    equipment: z.array(z.string()),
    primary_muscles: z.array(z.string()),
    input_mode: z.string().describe('`numeric`, `time`, `text`, `distance` or `choice`'),
    choices: z
      .array(
        z.object({
          label: z.string(),
          color: z.string().nullable().describe('#RRGGBB'),
          aka: z.array(z.string()).describe('Other names a logged set may carry for it'),
        }),
      )
      .nullable()
      .describe(
        'With `choice`, what the load is picked from, in order; the bands of the gym trained at ' +
          'now where the plan or the exercise goes by bands',
      ),
    technique: z
      .object({ name: z.string(), description: z.string().nullable() })
      .nullable()
      .describe('The named technique of its last sets, as the program explains it'),
    bodyweight: z.boolean().describe("The weight entered is added to the lifter's own"),
    bar: z.enum(BAR_KINDS).nullable().describe('What plates go on; null where they make no sense'),
    skipped: z.boolean(),
    completed_at: instant.nullable().describe('Completed with sets left undone'),
    swapped: z.boolean().describe("Done in place of the slot's exercise in this workout"),
    removable: z.boolean(),
    lasting: z
      .enum(['routine', 'program'])
      .nullable()
      .describe('Where a change of its plan can be kept for later workouts; null for today only'),
    last_time: z
      .object({
        at: instant.describe('The start of the workout'),
        week: z.number().int().nullable().describe('Of a program that goes by weeks'),
      })
      .nullable()
      .optional()
      .describe('When it was trained last before this workout; null the first time'),
    best_weight: z
      .number()
      .nullable()
      .describe(
        'The heaviest weight lifted in it before this workout; a heavier set with reps is a record',
      ),
    counts_from: instant
      .nullable()
      .describe('Earlier workouts are left out of its suggestions; null counts them all'),
    week_before: z
      .object({
        week: z.number().int().describe('The last week before this one that is not an easy one'),
        weight: z.number().describe('Kilograms of its last working set on the same program day'),
        this_week: z.enum(weekKinds).describe('An intro or a deload week is no step back'),
      })
      .meta({ id: 'WeekBefore' })
      .nullable()
      .describe('What the last working set is held against; null with nothing to compare'),
    notes: z.array(exerciseNoteResource).describe("The lifter's notes on it, the first shown"),
    extra_sets: z.record(z.string(), z.number().int()),
    removed_sets: z.record(z.string(), z.array(z.number().int())),
    easy_week: z
      .enum(['intro', 'deload'])
      .nullable()
      .describe('Trained as a week that is not to be pushed: its effort is a limit, not a goal'),
    effort_limit: number.describe('The highest RIR its sets aim for in such a week'),
    break_days: number.describe('Days since anything was trained, when no weight should go up'),
    progression: progressionStep
      .nullable()
      .describe('The next step of its progression rule; null without one and in an easy week'),
    percent_load: planLoadResource
      .safeExtend({ max_of_name: z.string().nullable().describe('The exercise the maximum is of') })
      .meta({ id: 'ExercisePercentLoad' })
      .nullable()
      .describe('What the planned `percent`s come to for the lifter; null where its plan has none'),
    guide: cardioGuide
      .nullable()
      .describe('How its planned sets are led as one cardio session; null for plain sets'),
    lines: z.array(liveLine).describe('Every set asked for or logged, in order'),
  })
  .meta({ id: 'LiveExercise' });

export const liveWorkoutResource = z
  .object({
    id: rowId,
    name: z.string().nullable().describe('Its own name, else that of its program day'),
    program_name: z.string().nullable(),
    program_id: z.string().nullable(),
    week_number: z.number().int().nullable(),
    day_id: z.string().nullable(),
    routine_id: z.string().nullable(),
    started_at: instant,
    completed_at: instant.nullable(),
    paused_at: instant.nullable(),
    paused_seconds: z.number().int(),
    note: z.string().nullable().describe("The lifter's note on this workout"),
    plan_note: z.string().nullable().describe('The note of its routine or program day'),
    is_free: z.boolean().describe('Outside a program: its plan is its own and changes with it'),
    effort: z
      .enum(['on', 'off'])
      .nullable()
      .describe('Whether its program or routine tracks effort; null follows the setting'),
    readiness: z
      .object({
        level: z.enum(['hold', 'lighter']),
        score: number,
        cardio_only: z.boolean().describe('Only its cardio was made easier'),
        cardio_change: z
          .object({
            intervals: z
              .object({
                rounds: z.number().int(),
                seconds: z.number().describe('Of one work part'),
              })
              .nullable()
              .describe('The intervals one steady part took the place of'),
            seconds_before: z.number().describe('The main part as it was planned'),
            seconds_after: z.number(),
            zone: z.number().int().describe('What it is held at now'),
          })
          .meta({ id: 'CardioEaseChange' })
          .nullable()
          .describe('What easing changed in its first eased cardio session; null without one'),
      })
      .nullable()
      .describe("How it was eased for the day's Readiness; null for a coach acting for the client"),
    done_sets: z
      .number()
      .int()
      .describe('Logged sets, warm-ups and the parts of a cardio session left out'),
    total_sets: z
      .number()
      .int()
      .describe('Sets asked for, warm-ups and the parts of a cardio session left out'),
    exercises: z.array(liveExercise),
  })
  .meta({ id: 'LiveWorkout' });

const at = instant
  .optional()
  .describe('When the lifter did it, for a change sent later; now when left out');

const exercisePlace = {
  exercise_id: rowId,
  slot_id: rowId.nullable().default(null).describe('null for an exercise outside the plan'),
};

const plannedPlace = { exercise_id: rowId, slot_id: rowId };

const lasting = z
  .boolean()
  .default(false)
  .describe(
    'Also in the routine or in the later weeks of the program, where `lasting` of the exercise ' +
      'says it can be; otherwise the change stays with this workout',
  );

const setPlace = {
  ...exercisePlace,
  type: setType.default('working'),
  set_index: z.number().int().min(0).max(499).describe('Place among the sets of its type, from 0'),
};

const loggedValues = z.object({
  weight: number.optional().describe('Kilograms'),
  weight_text: z.string().max(200).nullable().optional(),
  reps: whole.optional(),
  seconds: whole.optional(),
  meters: z.number().min(0).nullable().optional(),
  rir: z.number().min(0).max(10).nullable().optional().describe('Never on a warm-up'),
  cardio: cardioDetailsChange
    .optional()
    .describe(
      'Heart rate and the like; a field left out keeps what the set has, null takes it off',
    ),
});

export const sheetChange = z
  .discriminatedUnion('kind', [
    z.object({ kind: z.literal('log_set'), at, ...setPlace, values: loggedValues }),
    z.object({ kind: z.literal('unlog_set'), at, ...setPlace }),
    z.object({ kind: z.literal('add_set'), at, ...setPlace }),
    z.object({ kind: z.literal('remove_set'), at, ...setPlace }),
    z.object({
      kind: z.literal('rest_taken'),
      at,
      ...setPlace,
      seconds: z.number().int().min(0).max(86_400),
    }),
    z.object({ kind: z.literal('skip_exercise'), at, ...exercisePlace, skipped: z.boolean() }),
    z.object({
      kind: z.literal('complete_exercise'),
      at,
      ...exercisePlace,
      completed: z.boolean(),
    }),
    z.object({
      kind: z.literal('add_exercise'),
      at,
      exercise_id: rowId,
      slot_id: rowId
        .nullable()
        .default(null)
        .describe('An id made by the client for the slot a free workout gets; made when left out'),
    }),
    z.object({ kind: z.literal('remove_exercise'), at, ...exercisePlace }),
    z.object({ kind: z.literal('reset_exercise'), at, ...exercisePlace }),
    z
      .object({ kind: z.literal('reset_workout'), at })
      .describe('Takes off everything logged, skipped, added or swapped for this workout only'),
    z.object({
      kind: z.literal('swap_exercise'),
      at,
      ...plannedPlace,
      to: rowId.describe('The exercise to do in the slot instead'),
      lasting,
    }),
    z.object({
      kind: z.literal('edit_slot'),
      at,
      ...plannedPlace,
      slot: slotDocument.describe('The slot as it is to be planned; its exercise stays'),
      lasting,
    }),
    z.object({
      kind: z.literal('save_note'),
      at,
      exercise_id: rowId,
      note_id: rowId.nullable().default(null).describe('The note to rewrite; null for a new one'),
      text: noteText,
    }),
    z.object({ kind: z.literal('delete_note'), at, exercise_id: rowId, note_id: rowId }),
    z.object({
      kind: z.literal('order_notes'),
      at,
      exercise_id: rowId,
      note_ids: z.array(rowId).max(500),
    }),
    z.object({
      kind: z.literal('note_workout'),
      at,
      text: z.string().max(5000).describe('Blank to take it off'),
    }),
    z.object({
      kind: z.literal('order_exercises'),
      at,
      places: z.array(z.string().min(1).max(500)).max(500),
    }),
    z
      .object({ kind: z.literal('undo_readiness'), at })
      .describe(
        "Takes back what the day's Readiness did to the workout; what is logged stays. Only the lifter's own",
      ),
  ])
  .meta({ id: 'SheetChange' });

export type SheetChange = z.output<typeof sheetChange>;
export type LiveWorkout = z.output<typeof liveWorkoutResource>;
export type LiveExercise = z.output<typeof liveExercise>;
export type LiveTip = z.output<typeof tip>;
export type SetValues = z.output<typeof setValues>;
