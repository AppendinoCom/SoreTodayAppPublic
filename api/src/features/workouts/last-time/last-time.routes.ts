import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import type { UserScope } from '../../../db/user-scope.js';
import { setTypeOrder } from '../../../engine/set-types.js';
import { instant, rowId } from '../../../model/primitives.js';
import { flat, loggedSetResource } from '../../../model/resources.js';
import { currentUser } from '../../../plugins/auth.js';
import { authErrors, security } from '../../../plugins/problem.schemas.js';
import { lastTimes, type LastTime } from './last-time.repository.js';

const query = z.object({
  ids: z
    .string()
    .min(1)
    .max(20_000)
    .transform((text) => [...new Set(text.split(',').filter((id) => id !== ''))])
    .pipe(z.array(rowId).min(1).max(100))
    .describe('The ids of the exercises, with commas between them'),
  before: instant
    .optional()
    .describe('Only workouts begun before this moment; every one begun so far when left out'),
});

const lastTime = z
  .object({
    exercise_id: rowId,
    workout_id: rowId,
    started_at: instant.describe('Start of the workout'),
    program_id: z.string().nullable(),
    cycle: z.number().int().nullable(),
    week_number: z.number().int().nullable().describe('The week of the program it was in'),
    sets: z.array(loggedSetResource).describe('Warm-ups first, in the order of the sheet'),
  })
  .meta({ id: 'LastTime' });

function view({ exerciseId, workoutId, startedAt, sets, ...of }: LastTime) {
  return {
    ...{ exercise_id: exerciseId, workout_id: workoutId, started_at: startedAt },
    ...{ program_id: of.programId, cycle: of.cycle, week_number: of.weekNumber },
    sets: [...sets]
      .sort(
        (a, b) =>
          setTypeOrder(a.data.type) - setTypeOrder(b.data.type) ||
          a.data.set_index - b.data.set_index,
      )
      .map(flat),
  };
}

/** What was done the last time, for exercises that are to be trained again. */
export function registerLastTimeRoute(
  app: FastifyInstance,
  { scope, now }: { scope: UserScope; now: () => Date },
): void {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/exercises/last-time',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['workouts'],
        operationId: 'lastTimeOfExercises',
        summary:
          'The sets of the last workout each of the exercises was logged in; one never logged is left out',
        security,
        querystring: query,
        response: {
          200: z.object({ exercises: z.array(lastTime) }).meta({ id: 'LastTimes' }),
          ...authErrors,
        },
      },
    },
    (request) =>
      scope(currentUser(request).id, async (trx) => {
        const { ids, before = now().toISOString() } = request.query;
        return { exercises: (await lastTimes(trx, ids, before)).map(view) };
      }),
  );
}
