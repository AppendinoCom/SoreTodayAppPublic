import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { trainingProfile, trainingProfileChange } from './training-profile.schemas.js';
import type { TrainingProfileService } from './training-profile.service.js';

/** The lifter's training profile: the goal, level, days a week and the rest the app asks for. */
export function registerTrainingProfileRoutes(
  app: FastifyInstance,
  service: TrainingProfileService,
) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { tags: ['profile'], security };

  typed.get(
    '/v1/training-profile',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getTrainingProfile',
        summary: 'The training profile: goal, experience, days a week, session length, split',
        response: { 200: trainingProfile, ...authErrors },
      },
    },
    async (request) => service.get(currentUser(request).id),
  );

  typed.patch(
    '/v1/training-profile',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'updateTrainingProfile',
        summary: 'Change fields of the training profile, for example the goal',
        body: trainingProfileChange,
        response: { 200: trainingProfile, ...authErrors, 409: problemSchema },
      },
    },
    async (request) => service.update(currentUser(request).id, request.body),
  );
}
