import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { cardioToday, cardioTodayQuery } from './cardio-today.schemas.js';
import type { CardioTodayService } from './cardio-today.service.js';

/**
 * The cardio suggested for today. It says what the lifter answered about their Readiness, so it
 * is not under `/v1/cardio`, which a coach may read.
 */
export function registerCardioTodayRoute(app: FastifyInstance, service: CardioTodayService): void {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/smart-workout/cardio',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['smart workout'],
        security,
        operationId: 'getCardioToday',
        summary: 'Whether cardio is still needed today, and the session for it with its paces',
        description:
          'Once today is covered it has the session of the next cardio day and what more today would be. Start one with POST /v1/workouts and `cardio`.',
        querystring: cardioTodayQuery,
        response: { 200: cardioToday, ...authErrors, 400: problemSchema },
      },
    },
    (request) => service.today(currentUser(request).id, request.query),
  );
}
