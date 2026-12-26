import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import type { AccountService } from './account.service.js';

export function registerAccountRoutes(app: FastifyInstance, service: AccountService): void {
  app.withTypeProvider<ZodTypeProvider>().delete(
    '/v1/account',
    {
      onRequest: [app.auth('session'), app.requires()],
      schema: {
        tags: ['account'],
        operationId: 'deleteAccount',
        summary:
          'Delete the account: every row of the lifter for good, then the sign-in where the server may',
        security,
        response: {
          200: z
            .object({
              deleted_rows: z.number().int(),
              auth_user: z
                .enum(['deleted', 'not_configured', 'failed'])
                .describe(
                  'The sign-in with its e-mail address. deleted: gone too; not_configured: the ' +
                    'server may not delete it, so it stays until the owner does; failed: it was ' +
                    'tried and did not work',
                ),
            })
            .meta({ id: 'AccountDeletion' }),
          ...authErrors,
        },
      },
    },
    (request) => service.delete(currentUser(request).id),
  );
}
