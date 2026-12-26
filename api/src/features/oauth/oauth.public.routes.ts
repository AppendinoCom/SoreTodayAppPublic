import type { FastifyInstance, FastifyReply } from 'fastify';
import { z } from 'zod';
import { perAddressLimit, type AddressLimitOptions } from '../../plugins/address-limit.js';
import { clientRegistration, registerClient } from './oauth-client.js';
import { OAuthError } from './oauth-tokens.js';
import type { OAuthService } from './oauth.service.js';

export interface OAuthAddresses {
  /** The public address of this API: who gives the tokens out. */
  issuer: string;
  /** The web portal, whose `/authorize` asks the lifter. */
  webUrl: string;
}

export const METADATA_PATH = '/.well-known/oauth-authorization-server';

/** What a client reads to connect on its own (RFC 8414). */
export function authorizationServerMetadata({ issuer, webUrl }: OAuthAddresses) {
  return {
    issuer,
    authorization_endpoint: `${webUrl}/authorize`,
    token_endpoint: `${issuer}/oauth/token`,
    registration_endpoint: `${issuer}/oauth/register`,
    scopes_supported: ['read', 'write'],
    response_types_supported: ['code'],
    response_modes_supported: ['query'],
    grant_types_supported: ['authorization_code', 'refresh_token'],
    token_endpoint_auth_methods_supported: ['none'],
    code_challenge_methods_supported: ['S256'],
    authorization_response_iss_parameter_supported: true,
    service_documentation: `${webUrl}/developers`,
  };
}

const text = z.string().min(1).max(8000);

const tokenRequest = z.discriminatedUnion('grant_type', [
  z.object({
    grant_type: z.literal('authorization_code'),
    code: text,
    client_id: text,
    redirect_uri: text,
    code_verifier: z.string().min(43).max(128),
    resource: text.optional(),
    client_secret: text.optional(),
  }),
  z.object({
    grant_type: z.literal('refresh_token'),
    refresh_token: text,
    client_id: text.optional(),
    client_secret: text.optional(),
  }),
]);

/** OAuth clients read this shape, not problem+json (RFC 6749 §5.2). */
const refuse = (reply: FastifyReply, error: string, description: string) =>
  reply
    .status(error === 'invalid_client' ? 401 : 400)
    .send({ error, error_description: description });

async function answerToken(service: OAuthService, body: unknown, reply: FastifyReply) {
  reply.header('cache-control', 'no-store');
  const grantType = (body as { grant_type?: unknown } | null)?.grant_type;
  if (typeof grantType === 'string' && !['authorization_code', 'refresh_token'].includes(grantType))
    return refuse(reply, 'unsupported_grant_type', 'Use authorization_code or refresh_token');
  const parsed = tokenRequest.safeParse(body);
  if (!parsed.success) {
    const fields = [...new Set(parsed.error.issues.map((issue) => issue.path.join('.')))];
    return refuse(reply, 'invalid_request', `Missing or malformed: ${fields.join(', ')}`);
  }
  const input = parsed.data;
  try {
    if (input.grant_type === 'refresh_token')
      return await service.refresh({
        refreshToken: input.refresh_token,
        clientId: input.client_id,
        clientSecret: input.client_secret,
      });
    return await service.exchangeCode({
      code: input.code,
      clientId: input.client_id,
      redirectUri: input.redirect_uri,
      verifier: input.code_verifier,
      resource: input.resource,
      clientSecret: input.client_secret,
    });
  } catch (error) {
    if (error instanceof OAuthError) return refuse(reply, error.error, error.message);
    throw error;
  }
}

function answerRegistration(body: unknown, reply: FastifyReply, now: Date) {
  reply.header('cache-control', 'no-store');
  const parsed = clientRegistration.safeParse(body);
  if (!parsed.success) {
    const onAddress = parsed.error.issues.some((issue) => issue.path[0] === 'redirect_uris');
    return onAddress
      ? refuse(reply, 'invalid_redirect_uri', 'Use https, http on localhost or an app scheme')
      : refuse(reply, 'invalid_client_metadata', 'The registration is malformed');
  }
  const { clientId, client } = registerClient(parsed.data);
  return reply.status(201).send({
    client_id: clientId,
    client_id_issued_at: Math.floor(now.getTime() / 1000),
    client_name: client.name,
    redirect_uris: client.redirectUris,
    grant_types: ['authorization_code', 'refresh_token'],
    response_types: ['code'],
    token_endpoint_auth_method: 'none',
    scope: 'read write',
  });
}

/**
 * What an app calls on its own while connecting: who we are, its registration and its tokens. The
 * shapes are those of the OAuth RFCs, so these routes stay out of the OpenAPI document.
 */
export function registerOAuthPublicRoutes(
  app: FastifyInstance,
  service: OAuthService,
  options: AddressLimitOptions & OAuthAddresses & { now: () => Date },
): void {
  const metadata = authorizationServerMetadata(options);
  const hidden = { onRequest: [perAddressLimit(options)], schema: { hide: true } };
  // In a scope of its own: only these routes read a form.
  void app.register((scope, _options, done) => {
    scope.addContentTypeParser(
      'application/x-www-form-urlencoded',
      { parseAs: 'string', bodyLimit: 64 * 1024 },
      (_request, body, next) => next(null, Object.fromEntries(new URLSearchParams(String(body)))),
    );
    // Older clients take the path of the resource along; the answer is the same.
    for (const path of [METADATA_PATH, `${METADATA_PATH}/mcp`])
      scope.get(path, hidden, async (_request, reply) => {
        reply.header('cache-control', 'public, max-age=300');
        return metadata;
      });
    scope.post('/oauth/register', hidden, async (request, reply) =>
      answerRegistration(request.body, reply, options.now()),
    );
    scope.post('/oauth/token', hidden, async (request, reply) =>
      answerToken(service, request.body, reply),
    );
    done();
  });
}
