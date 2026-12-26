import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { dayMoveBody, routineWeek, weekdayBody, weekdayParams } from './routine-week.schemas.js';
import type { RoutineWeekService } from './routine-week.service.js';

const base = { tags: ['plan'], security };
const written = { 200: routineWeek, ...authErrors, 409: problemSchema };

export function registerRoutineWeekRoutes(app: FastifyInstance, service: RoutineWeekService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  typed.get(
    '/v1/routine-week',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getRoutineWeek',
        summary: "The lifter's own week of routines: every week, and this one with its moves",
        response: { 200: routineWeek, ...authErrors },
      },
    },
    (request) => service.get(currentUser(request).id),
  );
  typed.put(
    '/v1/routine-week/weekdays/:weekday',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'setRoutineWeekday',
        summary: 'Put a routine on a weekday of every week, or make it a rest day',
        params: weekdayParams,
        body: weekdayBody,
        response: { ...written, 404: problemSchema },
      },
    },
    (request) =>
      service.setDay(currentUser(request).id, request.params.weekday, request.body.routine_id),
  );
  typed.post(
    '/v1/routine-week/moves',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'moveRoutineDay',
        summary: 'Move the workout of a day of this week to another day; only this week changes',
        body: dayMoveBody,
        response: { ...written, 400: problemSchema },
      },
    },
    (request) => service.move(currentUser(request).id, request.body),
  );
  typed.delete(
    '/v1/routine-week/moves',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'undoRoutineMoves',
        summary: "Undo this week's moves",
        response: written,
      },
    },
    (request) => service.undoMoves(currentUser(request).id),
  );
}
