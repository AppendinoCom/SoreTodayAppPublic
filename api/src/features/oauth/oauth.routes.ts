import type { FastifyInstance, FastifyRequest } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import type { CapabilityPurpose } from '../../plugins/capabilities.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import type { OAuthService } from './oauth.service.js';

const scope = z.enum(['read', 'write']);
const text = z.string().min(1).max(8000);

/** The query the app sent the lifter to `/authorize` with, as the web passes it on. */
const authorizationRequest = z.object({
  response_type: z.literal('code'),
  client_id: text,
  redirect_uri: z.string().min(1).max(2000),
  code_challenge: z.string().regex(/^[A-Za-z0-9_-]{43}$/),
  code_challenge_method: z.literal('S256'),
  scope: z.string().max(1000).optional(),
  resource: z.string().max(2000).optional(),
  state: text.optional(),
});

const verified = z
  .string()
  .nullable()
  .describe('The key of an app the owner of this server has checked; null for any other');

const consent = z
  .object({
    client_name: z.string().describe('What the app calls itself; nobody has checked it'),
    redirect_host: z.string().describe('Where the lifter goes back to'),
    on_device: z.boolean().describe('The app runs on the device the browser is on'),
    scopes: z.array(scope).describe('What the app asks for; empty for a checked app'),
    verified,
  })
  .meta({ id: 'OAuthConsent' });

const connection = z
  .object({
    id: z.uuid(),
    client_name: z.string(),
    redirect_host: z.string(),
    scopes: z.array(scope).describe('`write` always comes with `read`; empty for a checked app'),
    created_at: z.string(),
    last_used_at: z.string().nullable().describe('Kept to within a minute'),
    verified,
  })
  .meta({ id: 'ConnectedApp' });

const base = { tags: ['connected-apps'], security };

/** The lifter's side of connecting an app: the consent page and the list of connected apps. */
export function registerOAuthRoutes(
  app: FastifyInstance,
  service: OAuthService,
  /** The `client_id` of the app this server's owner has checked, if there is one. */
  verifiedClientId: string | null = null,
): void {
  registerConsent(app, service, verifiedClientId);
  registerConnections(app, service);
}

function registerConsent(
  app: FastifyInstance,
  service: OAuthService,
  verifiedClientId: string | null,
): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  // An app that uses the API needs the `api` capability; the checked one has routes of its own.
  const own = [app.auth('session'), app.requires()];
  const mayConnect = async (
    request: FastifyRequest,
    clientId: string,
    purpose: CapabilityPurpose,
  ): Promise<void> => {
    if (clientId !== verifiedClientId) await app.checkCapability(request, 'api', purpose);
  };

  typed.post(
    '/v1/oauth/consent',
    {
      onRequest: own,
      schema: {
        ...base,
        operationId: 'getOAuthConsent',
        summary: 'What an app that wants to connect asks for (signed-in session only)',
        body: authorizationRequest,
        response: { 200: consent, ...authErrors },
      },
    },
    async (request) => {
      await mayConnect(request, request.body.client_id, 'look');
      return service.consent(request.body);
    },
  );

  typed.post(
    '/v1/oauth/decision',
    {
      onRequest: own,
      schema: {
        ...base,
        operationId: 'decideOAuthConsent',
        summary: 'Let an app connect, or not; answers where to send the lifter back to',
        body: z.object({
          request: authorizationRequest,
          allow: z.boolean(),
          scopes: z.array(scope).min(1).default(['read']),
        }),
        response: { 200: z.object({ redirect_to: z.string() }), ...authErrors },
      },
    },
    async (request) => {
      const { request: asked, allow, scopes } = request.body;
      await mayConnect(request, asked.client_id, allow ? 'use' : 'look');
      if (!allow) return { redirect_to: service.deny(asked) };
      return { redirect_to: await service.allow(currentUser(request).id, asked, scopes) };
    },
  );
}

function registerConnections(app: FastifyInstance, service: OAuthService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();

  typed.get(
    '/v1/oauth/connections',
    {
      onRequest: [app.auth('session'), app.requires()],
      schema: {
        ...base,
        operationId: 'listConnectedApps',
        summary: 'The apps the lifter let in by signing in, newest first',
        response: { 200: z.object({ connections: z.array(connection) }), ...authErrors },
      },
    },
    async (request) => ({ connections: await service.connections(currentUser(request).id) }),
  );

  typed.delete(
    '/v1/oauth/connections/:id',
    {
      onRequest: [app.auth('session'), app.requires()],
      schema: {
        ...base,
        operationId: 'disconnectApp',
        summary: 'Disconnect an app; it loses access at once',
        params: z.object({ id: z.uuid() }),
        response: { 204: z.null(), ...authErrors, 404: problemSchema },
      },
    },
    async (request, reply) => {
      const gone = await service.disconnect(currentUser(request).id, request.params.id);
      if (!gone) throw new ApiError(404, 'not_found', 'No such connected app');
      return reply.status(204).send(null);
    },
  );
}
