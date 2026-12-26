import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import { gettingStarted } from './getting-started.schemas.js';
import type { GettingStartedService } from './getting-started.service.js';

/** Where a new lifter stands: the first start and the first steps on Home. */
export function registerGettingStartedRoutes(app: FastifyInstance, service: GettingStartedService) {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/getting-started',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['profile'],
        security,
        operationId: 'getGettingStarted',
        summary: 'Whether the first start is still ahead, and which first steps are done',
        response: { 200: gettingStarted, ...authErrors },
      },
    },
    async (request) => service.get(currentUser(request).id),
  );
}
