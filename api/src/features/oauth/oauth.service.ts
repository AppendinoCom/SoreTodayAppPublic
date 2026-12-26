import type { ApiKeyScope } from '../../plugins/auth.js';
import { ApiError } from '../../plugins/api-error.js';
import { instantOf } from '../../engine/sync/instant.js';
import { clientOf, mayRedirectTo, redirectTarget, type OAuthClient } from './oauth-client.js';
import {
  answerUrl,
  DAY,
  exchangeCode,
  giveCode,
  isForResource,
  OAuthError,
  refreshTokens,
  type AuthorizationRequest,
  type CodeInput,
  type RefreshInput,
  type TokenAnswer,
  type TokenDeps,
} from './oauth-tokens.js';

/** From the last use: an assistant asked about training twice a year stays connected. */
const REFRESH_LIFE = 180 * DAY;
const TAGS = { code: 'stc', access: 'sta', refresh: 'str' } as const;

/** What the consent page shows. */
export interface Consent {
  client_name: string;
  redirect_host: string;
  /** The answer goes to a program on the lifter's own device. */
  on_device: boolean;
  scopes: ApiKeyScope[];
  /** The key of an app the owner of this server has checked (verified-app.ts); null for any other. */
  verified: string | null;
}

export interface ConnectionView {
  id: string;
  client_name: string;
  redirect_host: string;
  scopes: ApiKeyScope[];
  created_at: string;
  last_used_at: string | null;
  verified: string | null;
}

export interface OAuthService {
  /** Checks what the app asks for; throws a problem the consent page can name. */
  consent(request: AuthorizationRequest): Consent;
  /** The lifter said yes, with these scopes; returns where to send them. */
  allow(userId: string, request: AuthorizationRequest, scopes: ApiKeyScope[]): Promise<string>;
  /** The lifter said no; returns where to send them. */
  deny(request: AuthorizationRequest): string;
  exchangeCode(input: CodeInput): Promise<TokenAnswer>;
  refresh(input: RefreshInput): Promise<TokenAnswer>;
  connections(userId: string): Promise<ConnectionView[]>;
  disconnect(userId: string, id: string): Promise<boolean>;
}

export type OAuthDeps = Omit<TokenDeps<ApiKeyScope>, 'tags' | 'refreshLife'>;

/** The known scopes of a request; none named means all of them (the lifter may still give less). */
export function scopesOf(scope: string | undefined): ApiKeyScope[] {
  const asked = (scope ?? '').split(/\s+/);
  if (asked.includes('write')) return ['read', 'write'];
  return asked.includes('read') ? ['read'] : ['read', 'write'];
}

/** The asked client and address, or the problem that stops the consent page. */
function checked(resource: string, request: AuthorizationRequest): OAuthClient {
  const client = clientOf(request.client_id);
  if (client === null) throw new ApiError(400, 'oauth_unknown_client', 'Unknown client_id');
  if (!mayRedirectTo(client, request.redirect_uri))
    throw new ApiError(400, 'oauth_redirect_mismatch', 'redirect_uri is not one of the client');
  if (!isForResource(request.resource, resource))
    throw new ApiError(400, 'oauth_wrong_resource', 'This server gives no access to that resource');
  return client;
}

/**
 * A client this server does not know is told so, and not that its token is over: the fault is in how
 * it is set up, and an app that hears of a token lets its connection go.
 */
function checkKnown(clientId: string | undefined): void {
  if (clientId !== undefined && clientOf(clientId) === null)
    throw new OAuthError('invalid_client', 'Unknown client_id');
}

export function createOAuthService(deps: OAuthDeps): OAuthService {
  const { scope, repository, issuer, resource } = deps;
  const tokens: TokenDeps<ApiKeyScope> = { ...deps, tags: TAGS, refreshLife: REFRESH_LIFE };
  return {
    consent(request) {
      const client = checked(resource, request);
      const target = redirectTarget(request.redirect_uri);
      return {
        client_name: client.name,
        redirect_host: target.host,
        on_device: target.device,
        scopes: scopesOf(request.scope),
        verified: null,
      };
    },
    async allow(userId, request, scopes) {
      const client = checked(resource, request);
      const mayWrite = scopes.includes('write') && scopesOf(request.scope).includes('write');
      return giveCode(tokens, userId, request, {
        clientName: client.name,
        // The lifter may give less than the app asked for, never more.
        scopes: mayWrite ? ['read', 'write'] : ['read'],
      });
    },
    deny(request) {
      checked(resource, request);
      return answerUrl(issuer, request, { error: 'access_denied' });
    },
    async exchangeCode(input) {
      checkKnown(input.clientId);
      return exchangeCode(tokens, input);
    },
    async refresh(input) {
      checkKnown(input.clientId);
      return refreshTokens(tokens, input);
    },
    connections: (userId) =>
      scope(userId, async (trx) => {
        await repository.sweep(trx, instantOf(deps.now()));
        return (await repository.listGrants(trx)).map((grant) => ({
          id: grant.id,
          client_name: grant.client_name,
          redirect_host: grant.redirect_host,
          scopes: grant.scopes,
          created_at: grant.created_at,
          last_used_at: grant.last_used_at,
          verified: null,
        }));
      }),
    disconnect: (userId, id) => scope(userId, (trx) => repository.deleteGrant(trx, id)),
  };
}
