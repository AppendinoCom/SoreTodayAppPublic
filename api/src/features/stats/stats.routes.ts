import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import { calendarDay, rowId } from '../../model/primitives.js';
import type { RecentSpan, StatsService } from './stats.service.js';

const best = z
  .object({ value: z.number(), workoutId: z.string(), startedAt: z.string() })
  .nullable();

const history = z
  .object({
    exercise: z.object({ id: z.string(), name: z.string().nullable() }),
    records: z.object({
      heaviestWeight: best,
      bestOneRepMax: best.describe('Epley estimate from sets of up to 12 reps'),
      mostReps: best,
      bestSessionVolume: best.describe('Weight × reps of the work sets of one workout'),
      longestSeconds: best,
      longestMeters: best,
      fastestPace: best.describe(
        'Seconds per kilometre of the fastest work set with a time and a distance; lower is better',
      ),
    }),
    repRecords: z
      .array(
        z.object({
          reps: z.number().int(),
          weight: z.number().describe('Kilograms'),
          setReps: z
            .number()
            .int()
            .describe('Reps of the set behind it; more than `reps` where a longer set was heavier'),
          workoutId: z.string(),
          startedAt: z.string(),
        }),
      )
      .describe(
        'The heaviest weight for each number of reps, 1 to 12, as the app shows them; a set counts for its reps and every lower count',
      ),
    sessions: z.array(
      z.object({
        workoutId: z.string(),
        startedAt: z.string(),
        workSets: z
          .number()
          .int()
          .describe(
            'Sets that are not warm-ups and hold reps, a weight, a distance, or a time (not a hold)',
          ),
        topWeight: z.number().nullable(),
        topReps: z.number().nullable(),
        bestOneRepMax: z.number().nullable(),
        volume: z.number(),
        meters: z.number().nullable().describe('Distance of the work sets together'),
        seconds: z.number().nullable().describe('Time of the work sets together'),
        pace: z
          .number()
          .nullable()
          .describe('Seconds per kilometre over the work sets with a time and a distance'),
      }),
    ),
    session_count: z.number().int(),
  })
  .meta({ id: 'ExerciseHistory' });

const bestsSchema = z
  .object({
    exercises: z.array(
      z.object({
        exerciseId: z.string(),
        name: z.string().nullable(),
        records: history.shape.records,
        sessionCount: z.number().int(),
        lastAt: z.string().describe('Start of the latest workout it was done in'),
        latestRecordAt: z.string().describe('Start of the workout its newest record comes from'),
      }),
    ),
  })
  .meta({ id: 'RecordsSummary' });

const volume = z
  .object({
    weeks: z.array(
      z.object({
        weekStart: calendarDay,
        workSets: z
          .number()
          .int()
          .describe('Work sets of the week, each set once whatever muscles it trains'),
        muscles: z
          .array(
            z.object({
              muscle: z
                .string()
                .describe(
                  'A muscle of the app’s figure; a region’s name (Back, Shoulders, Legs, Full Body) is spread over its muscles',
                ),
              sets: z
                .number()
                .describe(
                  'Sets for the muscle as the app counts them, the figure to show: a working set 1, a drop, partial, hold, myo-rep or extension 0.5, times the muscle’s share of the exercise (primary 1, secondary 0.5)',
                ),
              directSets: z
                .number()
                .int()
                .describe('Work sets of exercises with the muscle as a primary one, each once'),
              indirectSets: z
                .number()
                .int()
                .describe('Work sets of exercises with it only as a secondary one, each once'),
            }),
          )
          .describe('Most sets first'),
      }),
    ),
  })
  .meta({ id: 'WeeklyVolume' });

const cardio = z
  .object({
    weeks: z.array(
      z.object({
        weekStart: calendarDay,
        seconds: z.number().describe('Time of every cardio work set of the week'),
        meters: z.number().describe('Distance of every cardio work set of the week'),
        exercises: z.array(
          z.object({
            exerciseId: z.string(),
            sessions: z.number().int().describe('Workouts in which it was done'),
            seconds: z.number(),
            meters: z.number(),
          }),
        ),
      }),
    ),
  })
  .meta({ id: 'WeeklyCardio' });

const weeksQuery = z.object({
  weeks: z.coerce.number().int().min(1).max(52).default(4),
  day: calendarDay.optional().describe("A day of the last week; the lifter's today when left out"),
});

export function registerStatsRoutes(app: FastifyInstance, service: StatsService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { onRequest: [app.auth('read'), app.requires('sync')] };

  typed.get(
    '/v1/exercises/:id/history',
    {
      ...base,
      schema: {
        tags: ['stats'],
        operationId: 'exerciseHistory',
        summary: 'Records of an exercise and its sessions, latest first; warm-ups do not count',
        security,
        params: z.object({ id: rowId }),
        querystring: z.object({ limit: z.coerce.number().int().min(1).max(200).default(10) }),
        response: { 200: history, ...authErrors },
      },
    },
    (request) => service.history(currentUser(request).id, request.params.id, request.query.limit),
  );

  typed.get(
    '/v1/stats/records',
    {
      ...base,
      schema: {
        tags: ['stats'],
        operationId: 'recordsSummary',
        summary:
          'The bests of every exercise the lifter has one at, the newest record first; warm-ups do not count',
        security,
        response: { 200: bestsSchema, ...authErrors },
      },
    },
    (request) => service.records(currentUser(request).id),
  );

  typed.get(
    '/v1/stats/weekly-volume',
    {
      ...base,
      schema: {
        tags: ['stats'],
        operationId: 'weeklyVolume',
        summary: "Sets per muscle and week of the lifter's calendar, as the app counts them",
        description:
          'The app’s muscle volume: warm-ups count nothing, and neither does a set that covers a distance (a run or a row trains no muscle set by set) or a muscle name the app does not know. Clients show `sets`; they do not compute it again.',
        security,
        querystring: weeksQuery,
        response: { 200: volume, ...authErrors },
      },
    },
    async (request) => ({
      weeks: await service.weeklyVolume(
        currentUser(request).id,
        request.query.weeks,
        request.query.day,
      ),
    }),
  );

  registerCardioRoute(app, service);
  registerRecentRoute(app, service);
}

const recent = z
  .object({
    from: calendarDay.describe('First day of the span'),
    to: calendarDay.describe('Last day of the span, included'),
    workouts: z.number().int().describe('Workouts started in the span with at least one work set'),
    work_sets: z.number().int().describe('Work sets of those workouts; warm-ups do not count'),
    records: z
      .number()
      .int()
      .describe(
        'Records those workouts set, one per exercise and kind, as the history counts them',
      ),
    latest_records: z
      .array(
        z.object({
          exercise_id: z.string(),
          exercise_name: z.string().nullable(),
          workout_id: z.string(),
          started_at: z.string(),
          kinds: z
            .array(
              z.enum(['weight', 'oneRepMax', 'reps', 'volume', 'distance', 'duration', 'pace']),
            )
            .describe('The records the exercise set in that workout'),
          top_weight: z.number().nullable().describe('Kilograms of its heaviest work set that day'),
          top_reps: z.number().nullable().describe('Reps of that set'),
          meters: z.number().nullable().describe('Distance of its work sets together'),
          seconds: z.number().nullable().describe('Time of its work sets together'),
        }),
      )
      .describe('The five newest records up to the last day, also from before the span'),
  })
  .meta({ id: 'RecentTraining' });

function recentBody({ from, to, training, names }: RecentSpan): z.infer<typeof recent> {
  return {
    from,
    to,
    workouts: training.workouts,
    work_sets: training.workSets,
    records: training.records,
    latest_records: training.latestRecords.map((record) => ({
      exercise_id: record.exerciseId,
      exercise_name: names.get(record.exerciseId) ?? null,
      workout_id: record.workoutId,
      started_at: record.startedAt,
      kinds: record.kinds,
      top_weight: record.topWeight,
      top_reps: record.topReps,
      meters: record.meters,
      seconds: record.seconds,
    })),
  };
}

/** What the lifter did in the last days, for the web's Home. */
function registerRecentRoute(app: FastifyInstance, service: StatsService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/stats/recent',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['stats'],
        operationId: 'recentTraining',
        summary: "Workouts, work sets and records of the last days of the lifter's calendar",
        security,
        querystring: z.object({
          days: z.coerce.number().int().min(1).max(90).default(7),
          day: calendarDay
            .optional()
            .describe("The last day of the span; the lifter's today when left out"),
        }),
        response: { 200: recent, ...authErrors },
      },
    },
    async (request) =>
      recentBody(
        await service.recent(currentUser(request).id, request.query.days, request.query.day),
      ),
  );
}

/** Cardio time and distance per week, the counterpart of the weekly muscle volume. */
function registerCardioRoute(app: FastifyInstance, service: StatsService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { onRequest: [app.auth('read'), app.requires('sync')] };

  typed.get(
    '/v1/stats/weekly-cardio',
    {
      ...base,
      schema: {
        tags: ['stats'],
        operationId: 'weeklyCardio',
        summary: "Cardio time and distance per exercise and week of the lifter's calendar",
        description:
          'An exercise counts as cardio in a workout when a work set of it covers a distance. Warm-ups count nothing.',
        security,
        querystring: weeksQuery,
        response: { 200: cardio, ...authErrors },
      },
    },
    async (request) => ({
      weeks: await service.weeklyCardio(
        currentUser(request).id,
        request.query.weeks,
        request.query.day,
      ),
    }),
  );
}
