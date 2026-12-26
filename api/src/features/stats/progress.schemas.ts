import { z } from 'zod';
import { statsPeriod as period, statsSpan as span } from '../../model/period.js';
import { calendarDay, instant, rowId } from '../../model/primitives.js';
import {
  EXPERIENCE_LEVELS,
  LOAD_STATES,
  OUTLOOKS,
  TRAINING_GOALS,
} from '../../engine/stats/muscle-load.js';
import { VERDICTS } from '../../engine/stats/progress-verdict.js';
import { MUSCLE_STATUSES } from '../../engine/stats/muscle-progress.js';
import { REGIONS } from '../../engine/stats/muscles.js';
import { BODY_PARTS } from '../../engine/stats/part-recovery.js';

/** The answers of the statistics over a period (`progress.routes.ts`). */

export const weekKind = z.enum(['normal', 'intro', 'deload']);
export const recordKind = z.enum([
  'weight',
  'oneRepMax',
  'reps',
  'volume',
  'distance',
  'duration',
  'pace',
]);

const adherence = {
  planned: z
    .number()
    .int()
    .describe('Program days and sessions of the weekly plan that were due; none still to come'),
  done: z.number().int(),
  skipped: z.number().int().describe('Program days the lifter skipped on purpose'),
};

const totals = {
  workouts: z.number().int(),
  training_days: z.number().int(),
  seconds: z.number().int().describe('Time of the workouts whose length is known'),
  median_seconds: z.number().int().nullable().describe('The usual length of a workout'),
  sets: z.number().int().describe('Work sets; warm-ups do not count'),
  volume: z.number().describe('Weight × reps of the work sets, kilograms'),
  records: z.number().int().describe('One per exercise and kind'),
  ...adherence,
};

const timeShare = {
  workouts: z.number().int(),
  sets: z.number().int(),
  seconds: z.number().int(),
};

export const activeRun = z.object({
  program_id: rowId,
  program_name: z.string(),
  cycle: z.number().int(),
  week: z.number().int().describe('The week the lifter is in, from 1'),
  weeks: z.number().int().nullable(),
  paused: z.boolean(),
});

export const trainingView = z
  .object({
    period,
    first_day: calendarDay.nullable().describe('The first day of the log'),
    totals: z.object(totals),
    before: z.object(totals).nullable(),
    series: z.array(span.extend(totals)).describe('Per week or month, empty ones included'),
    weekdays: z
      .array(z.object({ weekday: z.number().int().describe('1 Monday to 7 Sunday'), ...timeShare }))
      .describe('From the first day of the lifter’s week'),
    hours: z.array(z.object({ hour: z.number().int(), ...timeShare })),
    program_weeks: z
      .array(
        z.object({
          program_id: rowId,
          program_name: z.string(),
          cycle: z.number().int(),
          week_number: z.number().int(),
          kind: weekKind,
          started_on: calendarDay,
          ...adherence,
          is_last: z.boolean().describe('The last week trained: its open days may still come'),
        }),
      )
      .describe('The program weeks begun in the period'),
    run: activeRun.nullable(),
  })
  .meta({ id: 'TrainingOverTime' });

const bestSet = z.object({
  weight: z.number(),
  reps: z.number().int(),
  rir: z.number().nullable().describe('Counted into the estimate when every set compared has it'),
  estimate: z.number().describe('Estimated one-rep max; a score to compare with for high reps'),
  at: instant,
});

export const trend = z
  .object({
    exercise_id: rowId,
    exercise_name: z.string().nullable(),
    measure: z.enum(['oneRepMax', 'highReps']),
    earlier: bestSet,
    recent: bestSet,
    sessions: z.number().int(),
    counts_rir: z.boolean(),
    change: z.number().describe('0.04 is 4 % up'),
    direction: z.enum(['up', 'flat', 'down']),
  })
  .meta({ id: 'StrengthTrend' });

const muscleStatus = z.enum(MUSCLE_STATUSES);

/** Where a muscle stands and what says so. */
const progressFields = {
  status: muscleStatus,
  change: z.number().nullable(),
  lifts: z.array(trend).describe('Its lifts with a trend, the biggest gain first'),
  earlier_sets_per_week: z.number(),
  recent_sets_per_week: z.number(),
  no_trend_reason: z.enum(['notTrainedRecently', 'tooFewSessions', 'noLoads']).nullable(),
};

const eventFields = {
  workout_id: rowId,
  started_at: instant,
  exercise_id: rowId,
  exercise_name: z.string().nullable(),
  kind: recordKind,
  value: z
    .number()
    .describe('Kilograms, reps, metres or seconds; for a pace seconds per kilometre'),
  previous: z.number().describe('The best it beat'),
  previous_weight: z
    .number()
    .nullable()
    .describe('Of the set behind that best: as many reps with more weight are a record too'),
  weight: z.number().nullable(),
  reps: z.number().nullable(),
  seconds: z.number().nullable(),
  meters: z.number().nullable(),
};

const insight = z
  .discriminatedUnion('kind', [
    z.object({ kind: z.literal('biggest_gain'), trend }),
    z.object({ kind: z.literal('biggest_loss'), trend }),
    z.object({
      kind: z.literal('stalled'),
      exercise_id: rowId,
      exercise_name: z.string().nullable(),
      best: z.number().describe('The best estimated one-rep max'),
      since: instant,
      weeks: z.number().int(),
      sessions_since: z.number().int(),
    }),
    z.object({
      kind: z.literal('new_records'),
      records: z.number().int(),
      exercises: z.number().int(),
      top: z.object(eventFields),
    }),
    z.object({
      kind: z.literal('muscle_drop'),
      muscle: z.string(),
      sets_per_week: z.number(),
      before: z.number(),
    }),
    z.object({
      kind: z.literal('muscle_idle'),
      muscle: z.string(),
      days: z.number().int(),
      last_trained_on: calendarDay,
    }),
    z.object({
      kind: z.literal('longest_run'),
      weeks: z.number().int(),
      ends_with: calendarDay,
      is_running: z.boolean(),
    }),
    z.object({
      kind: z.literal('record_week'),
      week_start: calendarDay,
      volume: z.number(),
      previous: z.number(),
    }),
  ])
  .meta({ id: 'TrainingInsight' });

export const progressView = z
  .object({
    period,
    goal: z.string().nullable(),
    verdict: z.enum(VERDICTS).describe('The last four weeks against the four before'),
    change: z
      .number()
      .nullable()
      .describe('Behind the verdict: a share of the estimated maxes, or kilograms a week'),
    key_lifts: z.array(trend).describe('The lifts done most, most sessions first'),
    muscles: z
      .array(z.object({ muscle: z.string(), ...progressFields }))
      .describe('Every muscle trained on purpose, worst news first'),
    insights: z
      .array(insight)
      .describe('What stands out in the period; what does not reach its threshold is left out'),
  })
  .meta({ id: 'TrainingProgress' });

const muscleSpan = z.object({
  sets: z.number(),
  sets_per_week: z.number(),
  share: z.number().describe('Of all sets, 0 to 1'),
  days_per_week: z.number().describe('Days with at least one set of it'),
});

const aim = z
  .object({
    goal: z.enum(TRAINING_GOALS),
    level: z.enum(EXPERIENCE_LEVELS),
    is_goal_set: z.boolean(),
    is_level_set: z.boolean(),
  })
  .describe('Whose ranges they are: the goal and level of the training profile, or the defaults');

const muscleOverTime = z.object({
  muscle: z.string(),
  region: z.enum(REGIONS),
  now: muscleSpan,
  before: muscleSpan.nullable(),
  series: z.array(z.number()).describe('Sets in each of `buckets`'),
  last_trained_on: calendarDay.nullable(),
  days_since: z.number().int().nullable(),
  graded_as: z
    .string()
    .nullable()
    .describe('What its range is for: itself, the whole `Back` for its two parts, or nothing'),
  range: z
    .array(z.number().int())
    .length(2)
    .nullable()
    .describe('Sets a week `aim` asks for; null for a muscle mostly worked along the way'),
  load: z
    .object({
      state: z.enum(LOAD_STATES),
      sets_per_week: z.number(),
      weeks: z.number().int(),
    })
    .nullable()
    .describe('Where the whole weeks of the period stand against `range`; null before the first'),
  recent: z
    .object({
      sets_per_week: z.number().describe('Of what it is graded as'),
      load: z.enum(LOAD_STATES).nullable(),
      outlook: z
        .enum(OUTLOOKS)
        .describe('What the sets and the lifts say for the goal; never that the muscle grew'),
    })
    .describe('The last four weeks, whatever the period'),
  recovery: z.object({
    freshness: z.number().describe('0 just trained to exhaustion, 1 recovered'),
    is_ready: z.boolean(),
    ready_at: instant.nullable(),
  }),
  progress: z
    .object(progressFields)
    .nullable()
    .describe('How its lifts moved over the last four weeks; null when not trained on purpose'),
});

export const recoveryView = z
  .object({
    parts: z
      .array(
        z.object({
          part: z
            .enum(BODY_PARTS)
            .describe('Legs; chest, shoulders and triceps (`push`); back and biceps (`pull`)'),
          freshness: z.number().describe('0 just trained hard, 1 fresh'),
          ready_at: instant
            .nullable()
            .describe('When its last tired muscle is fresh again; null when none is tired'),
          ready_on: calendarDay.nullable().describe('That moment as a day of the lifter'),
        }),
      )
      .describe('Legs first'),
    tired: z
      .array(
        z.object({
          muscle: z.string(),
          freshness: z.number(),
          ready_at: instant.nullable(),
          ready_on: calendarDay.nullable(),
        }),
      )
      .describe('The muscles that still recover, the most tired first'),
  })
  .meta({ id: 'BodyRecovery' });

const plannedMuscles = z.array(
  z.object({ muscle: z.string(), planned: z.number(), done: z.number() }),
);

export const musclesView = z
  .object({
    period,
    buckets: z.array(span),
    aim,
    muscles: z.array(muscleOverTime).describe('Every muscle of the figure, head to toe'),
    regions: z
      .array(
        z.object({
          region: z.enum(REGIONS),
          sets: z.number(),
          share: z.number().describe('Of all sets, 0 to 1'),
          share_before: z.number().nullable(),
        }),
      )
      .describe('How the sets were split between the parts of the body'),
    plan: z
      .object({
        weeks: z.number().int().describe('Program weeks begun in the period and behind'),
        muscles: plannedMuscles.describe('Sets a program week'),
      })
      .nullable(),
    run: activeRun
      .extend({ muscles: plannedMuscles.describe('The week the lifter is in, so far') })
      .nullable(),
  })
  .meta({ id: 'MusclesOverTime' });

export const muscleView = muscleOverTime
  .extend({
    period,
    buckets: z.array(span),
    aim,
    lifts: z.array(trend),
    exercises: z
      .array(
        z.object({
          exercise_id: rowId,
          exercise_name: z.string().nullable(),
          is_primary: z.boolean(),
          sets: z.number(),
          series: z.array(z.number()),
          workouts: z.number().int(),
          last_at: instant,
        }),
      )
      .describe('Where its sets came from, most first'),
    workouts: z
      .array(
        z.object({
          workout_id: rowId,
          name: z.string().nullable(),
          started_at: instant,
          sets: z.number(),
        }),
      )
      .describe('The workouts of the period that trained it, newest first'),
  })
  .meta({ id: 'MuscleOverTime' });

const topSet = z.object({
  weight: z.number().nullable(),
  reps: z.number().nullable(),
  seconds: z.number().nullable(),
  meters: z.number().nullable(),
  started_at: instant,
  workout_id: rowId,
});

const exerciseRow = z.object({
  exercise_id: rowId,
  name: z.string().nullable(),
  muscles: z.array(z.string()),
  is_cardio: z.boolean(),
  last_at: instant,
  sessions_ever: z.number().int(),
  sessions: z.number().int().describe('In the period, as everything below'),
  sessions_before: z.number().int().nullable(),
  sets: z.number().int(),
  volume: z.number(),
  meters: z.number(),
  seconds: z.number(),
  top: topSet.nullable(),
  one_rep_max: z.number().nullable(),
  pace: z.number().nullable().describe('Seconds per kilometre of the fastest session'),
  change: z.number().nullable().describe('Of the estimated max between the halves of the period'),
  measure: z.enum(['oneRepMax', 'weight', 'reps', 'seconds', 'meters']),
  series: z
    .array(z.object({ at: instant, workout_id: rowId, value: z.number() }))
    .describe('What `measure` names, of each session'),
});

export const exercisesView = z
  .object({
    period,
    exercises: z
      .array(exerciseRow)
      .describe('Every exercise ever logged, the one trained last first'),
  })
  .meta({ id: 'ExercisesOverTime' });

const best = z.object({ value: z.number(), workout_id: rowId, started_at: instant }).nullable();

const listRecord = z.object({
  label: z.string().describe('The value of the list, by its name now'),
  color: z.string().nullable().describe('Of a band, `#RRGGBB`'),
  reps: z.number().nullable(),
  workout_id: rowId,
  started_at: instant,
});

export const exerciseView = z
  .object({
    period,
    summary: exerciseRow
      .nullable()
      .describe('The exercise over the period; null when it was never trained'),
    exercise_id: rowId,
    name: z.string().nullable(),
    muscles: z.array(z.string()),
    is_cardio: z.boolean(),
    records: z.object({
      heaviest_weight: best,
      best_one_rep_max: best,
      most_reps: best,
      best_session_volume: best,
      longest_seconds: best,
      longest_meters: best,
      fastest_pace: best,
    }),
    rep_records: z.array(
      z.object({
        reps: z.number().int(),
        weight: z.number(),
        set_reps: z.number().int(),
        workout_id: rowId,
        started_at: instant,
      }),
    ),
    list_records: z
      .object({
        hardest: listRecord.extend({
          estimated_weight: z
            .number()
            .nullable()
            .describe(
              'Kilograms: the middle of what the band pulls, or bodyweight less it where it helps; null when a number is missing',
            ),
        }),
        most_reps: z.array(listRecord).describe('One per value, the hardest first'),
        steps: z
          .object({
            values: z
              .array(z.object({ label: z.string(), color: z.string().nullable() }))
              .describe('The list, the easiest value first'),
            points: z
              .array(
                z.object({
                  value: z.number().int().describe('Its place in `values`'),
                  reps: z.number().int().nullable(),
                  workout_id: rowId,
                  started_at: instant,
                }),
              )
              .describe('The hardest set of each of the last twelve workouts, the earliest first'),
          })
          .meta({ id: 'ListSteps' }),
      })
      .nullable()
      .describe('The bests of an exercise whose load is picked from a list, such as a band'),
    events: z.array(z.object(eventFields).omit({ exercise_name: true })).describe('Newest first'),
    stalled: z
      .object({
        exercise_id: rowId,
        best: z.number(),
        since: instant,
        weeks: z.number().int(),
        sessions_since: z.number().int(),
      })
      .nullable(),
    trend: trend.omit({ exercise_name: true }).nullable(),
    sessions: z
      .array(
        z.object({
          workout_id: rowId,
          started_at: instant,
          is_in_period: z.boolean(),
          name: z.string().nullable(),
          program: z
            .object({
              program_id: rowId,
              name: z.string().nullable(),
              cycle: z.number().int(),
              week_number: z.number().int(),
              day_id: z.string(),
            })
            .nullable(),
          week_kind: weekKind,
          work_sets: z.number().int(),
          top_weight: z.number().nullable(),
          top_reps: z.number().nullable(),
          best_one_rep_max: z.number().nullable(),
          most_reps: z.number().nullable(),
          total_reps: z.number().int(),
          volume: z.number(),
          meters: z.number().nullable(),
          seconds: z.number().nullable(),
          pace: z.number().nullable(),
          records: z.array(recordKind),
          sets: z.array(
            z.object({
              type: z.string(),
              weight: z.number().nullable(),
              weight_text: z.string().nullable(),
              reps: z.number().nullable(),
              seconds: z.number().nullable(),
              meters: z.number().nullable(),
              rir: z.number().nullable(),
              heart_rate: z.number().nullable(),
            }),
          ),
        }),
      )
      .describe('Newest first'),
  })
  .meta({ id: 'ExerciseProgress' });

export const activityView = z
  .object({
    year: z.number().int(),
    years: z.array(z.number().int()).describe('Newest first'),
    today: calendarDay,
    week_starts: z.array(calendarDay).describe('The columns of the map'),
    workouts: z.number().int(),
    training_days: z.number().int(),
    average_per_week: z.number(),
    longest_run: z.number().int().describe('Weeks in a row with a workout'),
    current_run: z.number().int(),
    counts: z
      .object({ week: z.number().int(), month: z.number().int(), total: z.number().int() })
      .describe('Workouts of the running week and month, and ever'),
    thresholds: z
      .array(z.number().int())
      .length(3)
      .describe('The least work sets of the shades 2, 3 and 4'),
    days: z.array(
      z.object({
        day: calendarDay,
        workout_ids: z.array(rowId),
        sets: z.number().int(),
        level: z.number().int().min(0).max(4),
      }),
    ),
  })
  .meta({ id: 'ActivityYear' });

export const workoutRecordsView = z
  .object({
    workouts: z
      .array(
        z.object({
          workout_id: rowId,
          records: z.number().int().describe('One per exercise and kind of record'),
        }),
      )
      .describe('Only the workouts that set some, oldest first'),
  })
  .meta({ id: 'WorkoutRecords' });

export const recordEventsView = z
  .object({
    period,
    before: z.number().int().nullable().describe('Records of the period before'),
    events: z
      .array(z.object({ ...eventFields, muscles: z.array(z.string()) }))
      .describe('Newest first'),
  })
  .meta({ id: 'RecordEvents' });

const cardioTotal = {
  seconds: z.number().int(),
  meters: z.number(),
  sessions: z.number().int(),
};
const cardioSum = z.object({
  ...cardioTotal,
  zone_seconds: z.array(z.number().int()).length(5).describe('Seconds in zones 1 to 5'),
});
const outing = z
  .object({ workout_id: rowId, at: instant, seconds: z.number(), meters: z.number() })
  .nullable();

export const cardioView = z
  .object({
    period,
    now: cardioSum,
    before: cardioSum.nullable(),
    series: z.array(
      cardioSum.extend({
        ...span.shape,
        modalities: z.array(cardioSum.extend({ modality: z.string() })),
      }),
    ),
    on_target: z
      .number()
      .nullable()
      .describe('The share of the time with a heart rate spent in the planned zone, 0 to 1'),
    modalities: z.array(
      z.object({
        modality: z.string(),
        name: z.string(),
        pace_style: z.enum(['perDistance', 'per500m', 'per100m', 'speed', 'none']),
        ...cardioSum.shape,
        before: z.object(cardioTotal).nullable(),
        heart_rate: z.number().int().nullable(),
        on_target: z.number().nullable().describe('As of all cardio, of this activity'),
        pace: z.array(
          z.object({
            at: instant,
            workout_id: rowId,
            pace: z.number().describe('Seconds per kilometre'),
          }),
        ),
        best: z.array(
          z.object({ meters: z.number(), seconds: z.number(), at: instant, workout_id: rowId }),
        ),
        longest: outing,
        farthest: outing,
      }),
    ),
  })
  .meta({ id: 'CardioOverTime' });
