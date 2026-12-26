import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import { dataDeletion, historyDeletion, wellnessDeletion } from './data-deletion.schemas.js';
import type { DataDeletionService } from './data-deletion.service.js';

/** Only for a session: no API key may empty the log. */
export function registerDataDeletionRoutes(
  app: FastifyInstance,
  service: DataDeletionService,
): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();

  typed.delete(
    '/v1/training-history',
    {
      onRequest: [app.auth('session'), app.requires()],
      schema: {
        tags: ['history'],
        operationId: 'deleteTrainingHistory',
        summary:
          'Deletes every workout with its sets and the progress baselines, on every device with its next sync; programs, exercises, notes and settings stay',
        security,
        response: { 200: historyDeletion, ...authErrors },
      },
    },
    (request) => service.history(currentUser(request).id),
  );

  typed.delete(
    '/v1/wellness-data',
    {
      onRequest: [app.auth('session'), app.requires()],
      schema: {
        tags: ['wellness'],
        operationId: 'deleteWellnessData',
        summary:
          'Deletes every wellness day, check-in and Readiness answer, on every device with its next sync; workouts and body weight stay',
        security,
        response: { 200: wellnessDeletion, ...authErrors },
      },
    },
    (request) => service.wellness(currentUser(request).id),
  );

  typed.delete(
    '/v1/account/data',
    {
      onRequest: [app.auth('session'), app.requires()],
      schema: {
        tags: ['account'],
        operationId: 'deleteAccountData',
        summary:
          'Deletes programs, routines, exercises, workouts, notes, gyms, body weight, measurements and wellness data, on every device with its next sync; the settings and the account stay',
        security,
        response: { 200: dataDeletion, ...authErrors },
      },
    },
    (request) => service.everything(currentUser(request).id),
  );
}
