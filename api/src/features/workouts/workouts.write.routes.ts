import type { FastifyInstance, FastifyRequest } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { withoutReadiness } from '../../engine/coaching/health-redaction.js';
import { actsForClient, currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { MODALITY_IDS } from '../../engine/cardio/modality.js';
import { cardioSegmentDocument } from '../../model/documents.js';
import { instant, rowId, setType } from '../../model/primitives.js';
import { loggedSetResource, workoutResource } from '../../model/resources.js';
import type { WorkoutWritesService } from './workouts.write.service.js';

const byId = z.object({ id: rowId });
const nullableNumber = z.number().nullable().optional();
const nullableInt = z.number().int().min(0).nullable().optional();

const setFields = {
  weight: nullableNumber.describe(
    'In kilograms, whatever unit the lifter reads (setting `weightUnit`)',
  ),
  weight_text: z.string().max(200).nullable().optional().describe('A load in words: "red band"'),
  reps: nullableInt,
  seconds: nullableInt.describe('How long a hold or a cardio set lasted'),
  meters: z.number().min(0).nullable().optional().describe('Distance (cardio)'),
  rir: z
    .number()
    .min(0)
    .max(10)
    .nullable()
    .optional()
    .describe('Reps in reserve; only where it was asked for, never on a warm-up'),
  rest_seconds_actual: nullableInt,
};

const cardioStart = z
  .object({
    activity: z.enum(MODALITY_IDS).describe('A way to do cardio, by its catalogue id'),
    segments: z
      .array(cardioSegmentDocument)
      .min(1)
      .max(1000)
      .optional()
      .describe('The session part by part, as GET /v1/smart-workout/cardio gives it'),
    goal: z
      .object({
        kind: z.enum(['none', 'time', 'distance']),
        value: z.number().gt(0).max(1_000_000).optional().describe('Seconds or metres'),
      })
      .refine(({ kind, value }) => (kind === 'none') === (value === undefined), {
        message: 'A time or a distance has a value, no goal has none',
      })
      .optional()
      .describe('Without `segments`: what the session runs towards; left out, nothing'),
  })
  .refine(({ segments, goal }) => segments === undefined || goal === undefined, {
    message: 'Give the parts or a goal, not both',
  });

const startBody = z
  .object({
    id: rowId.optional().describe('Made by the server when left out'),
    started_at: instant.optional(),
    completed_at: instant
      .optional()
      .describe('A workout done earlier: it is logged finished at once; after started_at'),
    name: z.string().min(1).max(500).optional(),
    routine_id: rowId.optional().describe('Copies this routine into the workout as its plan'),
    program_day: z
      .boolean()
      .optional()
      .describe('Trains the day the active program run is up to (GET /v1/plan/today)'),
    week_number: z
      .number()
      .int()
      .min(1)
      .optional()
      .describe('With `day_id`: trains this day of the current cycle instead'),
    day_id: rowId.optional(),
    repeat_workout_id: rowId
      .optional()
      .describe('Trains the exercises logged in this workout again, as a free workout'),
    planned_session_id: rowId
      .optional()
      .describe(
        'Trains this item of the weekly plan (GET /v1/planned-sessions): its program day, its routine or the cardio session it stands for. A cardio item then says which workout it became (`document.workoutId`)',
      ),
    cardio: cardioStart.optional().describe('Trains this cardio session as a workout of its own'),
  })
  .refine((body) => (body.week_number === undefined) === (body.day_id === undefined), {
    message: 'Give the week and the day together',
  })
  .meta({ id: 'StartWorkout' });

const changeBody = z
  .object({
    name: z.string().min(1).max(500).nullable().optional(),
    started_at: instant
      .optional()
      .describe('Moves a finished workout: it lasts as long as before and its sets move with it'),
    completed_at: instant.nullable().optional().describe('null opens a finished workout again'),
    duration_seconds: z
      .number()
      .int()
      .min(60)
      .max(12 * 3600)
      .optional()
      .describe('How long a finished workout lasted, without pauses; instead of completed_at'),
    note: z
      .string()
      .max(5000)
      .nullable()
      .optional()
      .describe("The lifter's note on the whole workout; null or blank takes it off"),
  })
  .refine((body) => body.duration_seconds === undefined || body.completed_at === undefined, {
    message: 'Give the end or the duration, not both',
  })
  .meta({ id: 'WorkoutChange' });

const newSetBody = z
  .object({
    exercise_id: rowId.describe("`lib.<id>` for a library exercise, or one of the lifter's own"),
    slot_id: rowId
      .nullable()
      .optional()
      .describe(
        'The slot of the plan it is done for; left out, the slot of the exercise with nothing ' +
          'logged yet; null for an exercise outside the plan',
      ),
    workout_exercise_id: rowId.optional().describe('Adds to this exercise row of the workout'),
    type: setType.default('working'),
    logged_at: instant
      .optional()
      .describe('Now when left out; in a finished workout the moment it ended'),
    ...setFields,
  })
  .meta({ id: 'NewSet' });

const setChangeBody = z
  .object({ type: setType.optional(), ...setFields })
  .meta({ id: 'SetChange' });

const writeErrors = { ...authErrors, 404: problemSchema, 409: problemSchema };

const base = { tags: ['workouts'], security };
const writeAccess = (app: FastifyInstance) => ({
  onRequest: [app.auth('write'), app.requires('sync')],
});
const found = <T>(value: T | null, what: string): T => {
  if (value === null) throw new ApiError(404, 'not_found', `No such ${what}`);
  return value;
};
/** The workout as the caller may see it: a coach gets it without the Readiness mark. */
const shown = <T extends { readiness: unknown }>(request: FastifyRequest, workout: T): T =>
  actsForClient(request) ? withoutReadiness(workout) : workout;

function startRoutes(app: FastifyInstance, service: WorkoutWritesService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = writeAccess(app);

  typed.post(
    '/v1/workouts',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'startWorkout',
        summary:
          'Start a workout: free, from a routine, a day of the active program, or a past one',
        description:
          'A program day with an unfinished workout is gone on with: that workout is answered. So ' +
          'is the workout with the given `id` when it is there already.',
        body: startBody,
        response: { 201: workoutResource, ...writeErrors },
      },
    },
    async (request, reply) =>
      reply.status(201).send(
        shown(
          request,
          await service.start(currentUser(request).id, request.body, {
            byCoach: actsForClient(request),
          }),
        ),
      ),
  );

  typed.patch(
    '/v1/workouts/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'changeWorkout',
        summary: 'Change the name or times of a workout',
        params: byId,
        body: changeBody,
        response: { 200: workoutResource, ...writeErrors },
      },
    },
    async (request) =>
      shown(
        request,
        found(
          await service.change(currentUser(request).id, request.params.id, request.body),
          'workout',
        ),
      ),
  );
}

/** Pause and resume: the workout's clock stops and goes on (docs/adr/0006-workout-pause.md). */
function pauseRoutes(app: FastifyInstance, service: WorkoutWritesService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = writeAccess(app);

  for (const [step, summary] of [
    ['pause', 'Pause a workout: its clock stops until it is resumed'],
    ['resume', 'Resume a paused workout; its time leaves the pause out'],
  ] as const) {
    typed.post(
      `/v1/workouts/:id/${step}`,
      {
        ...write,
        schema: {
          ...base,
          operationId: `${step}Workout`,
          summary,
          params: byId,
          response: { 200: workoutResource, ...writeErrors },
        },
      },
      async (request) => {
        const user = currentUser(request).id;
        const changed = await service[step](user, request.params.id);
        return shown(request, found(changed, 'workout'));
      },
    );
  }
}

function endRoutes(app: FastifyInstance, service: WorkoutWritesService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = writeAccess(app);

  typed.post(
    '/v1/workouts/:id/finish',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'finishWorkout',
        summary: 'Finish a workout, now or at the given moment',
        params: byId,
        body: z.object({ completed_at: instant.optional() }).optional(),
        response: { 200: workoutResource, ...writeErrors },
      },
    },
    async (request) => {
      const finished = await service.finish(
        currentUser(request).id,
        request.params.id,
        request.body?.completed_at,
      );
      return shown(request, found(finished, 'workout'));
    },
  );

  typed.delete(
    '/v1/workouts/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'deleteWorkout',
        summary: 'Delete a workout with everything logged in it',
        params: byId,
        response: { 204: z.null(), ...writeErrors },
      },
    },
    async (request, reply) => {
      found((await service.remove(currentUser(request).id, request.params.id)) || null, 'workout');
      return reply.status(204).send(null);
    },
  );
}

function setRoutes(app: FastifyInstance, service: WorkoutWritesService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = writeAccess(app);

  typed.post(
    '/v1/workouts/:id/sets',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'logSet',
        summary: 'Log a set; the exercise joins the workout with its first set',
        params: byId,
        body: newSetBody,
        response: { 201: loggedSetResource, ...writeErrors },
      },
    },
    async (request, reply) => {
      const set = await service.addSet(currentUser(request).id, request.params.id, request.body);
      return reply.status(201).send(found(set, 'workout'));
    },
  );

  typed.patch(
    '/v1/sets/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'changeSet',
        summary: 'Change a logged set; fields left out stay, null clears one',
        params: byId,
        body: setChangeBody,
        response: { 200: loggedSetResource, ...writeErrors },
      },
    },
    async (request) =>
      found(
        await service.changeSet(currentUser(request).id, request.params.id, request.body),
        'set',
      ),
  );

  typed.delete(
    '/v1/sets/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'removeSet',
        summary: 'Remove a logged set; later sets of its kind move up',
        params: byId,
        response: { 204: z.null(), ...writeErrors },
      },
    },
    async (request, reply) => {
      found((await service.removeSet(currentUser(request).id, request.params.id)) || null, 'set');
      return reply.status(204).send(null);
    },
  );
}

export function registerWorkoutWritesRoutes(app: FastifyInstance, service: WorkoutWritesService) {
  startRoutes(app, service);
  endRoutes(app, service);
  pauseRoutes(app, service);
  setRoutes(app, service);
}
