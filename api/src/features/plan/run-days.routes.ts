import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { calendarDay, rowId } from '../../model/primitives.js';
import { runDayRef, weekLeftoverSchema } from './run-day.schemas.js';
import type { RunDaysService } from './run-days.service.js';

const runDay = runDayRef
  .safeExtend({
    status: z
      .enum(['rest', 'planned', 'up_next', 'in_progress', 'done', 'skipped'])
      .describe('skipped: the lifter chose not to train it; it is not counted as trained'),
    workout_id: z.string().nullable().describe('The workout of the day; null when never begun'),
  })
  .meta({ id: 'RunDay' });

const runDays = z
  .object({
    program_id: z.string(),
    program_name: z.string(),
    cycle: z.number().int(),
    logged_workouts: z
      .number()
      .int()
      .describe('Workouts logged in the cycle, begun or finished: what restarting it would delete'),
    paused: z.boolean(),
    starts_on: calendarDay
      .nullable()
      .describe('The day it begins while that lies ahead: until then it waits like a paused one'),
    next: runDayRef.nullable().describe('The day up next; null once the cycle is done'),
    weeks: z.array(z.object({ week_number: z.number().int(), days: z.array(runDay) })),
    leftover: weekLeftoverSchema.nullable(),
  })
  .meta({ id: 'RunDays' });

const position = z.object({ week_number: z.number().int().min(1), day_id: z.string().min(1) });

const skipBody = position
  .safeExtend({
    scope: z
      .enum(['day', 'rest_of_week'])
      .default('day')
      .describe('rest_of_week also skips every open training day after it in its week'),
  })
  .meta({ id: 'RunDaySkip' });

const unskipBody = z
  .object({
    days: z.array(position).min(1).max(50),
    carry_on: z
      .boolean()
      .default(true)
      .describe(
        'Also answer the leftover question of the week with "carry on", so it is not asked again; false for an undo that puts the question back',
      ),
  })
  .meta({ id: 'RunDayUnskip' });

const params = z.object({ programId: rowId });
const base = { tags: ['programs'], security };
const errors = { ...authErrors, 404: problemSchema, 409: problemSchema };
const toPosition = (p: z.infer<typeof position>) => ({
  weekNumber: p.week_number,
  dayId: p.day_id,
});

export function registerRunDaysRoutes(app: FastifyInstance, service: RunDaysService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/program-runs/:programId/days',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'listProgramRunDays',
        summary:
          "Every day of the run's current cycle with where it stands (done, skipped, up next…) and the leftover of a week",
        params,
        response: { 200: runDays, ...errors },
      },
    },
    (request) => service.days(currentUser(request).id, request.params.programId),
  );
  registerSkips(app, service);
  registerUpNext(app, service);
}

function registerUpNext(app: FastifyInstance, service: RunDaysService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.post(
    '/v1/program-runs/:programId/next',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'moveProgramRunUpNext',
        summary:
          'Train this day next: up next moves to it until a workout of the program is started; a skipped day is taken back first. A client managed by a coach may do it',
        params,
        body: position.meta({ id: 'RunDayUpNext' }),
        response: { 200: runDays, ...errors },
      },
    },
    (request) =>
      service.moveUpNext(
        currentUser(request).id,
        request.params.programId,
        toPosition(request.body),
      ),
  );
}

function registerSkips(app: FastifyInstance, service: RunDaysService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  typed.post(
    '/v1/program-runs/:programId/skip',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'skipProgramRunDay',
        summary:
          'Skip a day of the run, or the rest of its week; up next moves on. A client managed by a coach may skip, and a coach may skip for a client',
        params,
        body: skipBody,
        response: {
          200: runDays.safeExtend({
            skipped: z.array(position).describe('The days this skipped, for an undo'),
          }),
          ...errors,
        },
      },
    },
    async (request) => {
      const view = await service.skip(
        currentUser(request).id,
        request.params.programId,
        request.body,
      );
      return {
        ...view,
        skipped: view.skipped.map((d) => ({ week_number: d.weekNumber, day_id: d.dayId })),
      };
    },
  );
  typed.post(
    '/v1/program-runs/:programId/unskip',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'unskipProgramRunDays',
        summary: 'Take skips back: train a skipped day anyway, or undo a skip',
        params,
        body: unskipBody,
        response: { 200: runDays, ...errors },
      },
    },
    (request) =>
      service.unskip(
        currentUser(request).id,
        request.params.programId,
        request.body.days.map(toPosition),
        request.body.carry_on,
      ),
  );
}
