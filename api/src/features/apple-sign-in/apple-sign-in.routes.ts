import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import type { AppleSignInService } from './apple-sign-in.service.js';

const appleSignIn = z
  .strictObject({
    code: z.string().min(1).max(2048).describe('authorizationCode of the Apple ID credential'),
    client_id: z.string().min(1).max(200).describe('Bundle id of the app that got the code'),
  })
  .meta({ id: 'AppleSignIn' });

export function registerAppleSignInRoutes(app: FastifyInstance, service: AppleSignInService): void {
  app.withTypeProvider<ZodTypeProvider>().post(
    '/v1/account/apple-sign-in',
    {
      onRequest: [app.auth('session'), app.requires()],
      schema: {
        tags: ['account'],
        operationId: 'keepAppleSignIn',
        summary:
          'Hand over the code of a Sign in with Apple, so deleting the account can revoke it',
        description:
          'The code works once and for five minutes. `apple_code_refused` (400): Apple did not ' +
          'take it; `apple_client_unknown` (400): not an app of this server; `apple_unavailable` ' +
          '(502); `apple_sign_in_unavailable` (503): this server has no Sign in with Apple key.',
        security,
        body: appleSignIn,
        response: { 204: z.null(), ...authErrors, 502: problemSchema, 503: problemSchema },
      },
    },
    async (request, reply) => {
      const { code, client_id: clientId } = request.body;
      await service.keep(currentUser(request).id, code, clientId);
      return reply.status(204).send(null);
    },
  );
}
