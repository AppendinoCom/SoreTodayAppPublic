import { createHash, timingSafeEqual } from 'node:crypto';
import type { Database } from '../../db/database.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { instantOf, parseInstant } from '../../engine/sync/instant.js';
import {
  hashSecret,
  newSecret,
  sameHash,
  secretPrefix,
  type SecretTag,
} from '../../plugins/bearer-secrets.js';
import { redirectTarget } from './oauth-client.js';
import type { CodeRow, OAuthRepository, TokenRow } from './oauth.repository.js';

/**
 * Codes and tokens, whoever the client is (docs/adr/0008-oauth-sign-in.md): a code becomes a
 * connection, a refresh token its next pair of tokens. Who may ask for a code is up to the caller.
 */

const MINUTE = 60_000;
export const DAY = 24 * 60 * MINUTE;
const CODE_LIFE = 5 * MINUTE;
export const ACCESS_LIFE = 60 * MINUTE;
/**
 * A refresh token works once, and again for this long: an app that asked twice at a time, or lost
 * the first answer, keeps its connection. Used later, it is taken for a stolen one.
 */
const REFRESH_GRACE = 5 * MINUTE;
/** How long an exchanged refresh token is remembered, to notice it coming back. */
const USED_REFRESH_KEPT = 7 * DAY;

/** What an app asks for when it sends the lifter to the consent page. */
export interface AuthorizationRequest {
  client_id: string;
  redirect_uri: string;
  code_challenge: string;
  scope?: string | undefined;
  resource?: string | undefined;
  state?: string | undefined;
}

export interface TokenAnswer {
  access_token: string;
  token_type: 'Bearer';
  expires_in: number;
  refresh_token: string;
  scope: string;
}

/** An error of the token endpoint, in the words of RFC 6749 §5.2. */
export class OAuthError extends Error {
  constructor(
    readonly error: 'invalid_request' | 'invalid_client' | 'invalid_grant' | 'invalid_target',
    message: string,
  ) {
    super(message);
    this.name = 'OAuthError';
  }
}

export interface TokenDeps<S extends string> {
  db: Database;
  scope: UserScope;
  repository: OAuthRepository<S>;
  /** Who gives the tokens out: the public address of this API. */
  issuer: string;
  /** What the tokens are for. */
  resource: string;
  /** What the secrets start with, which tells whose they are. */
  tags: { code: SecretTag; access: SecretTag; refresh: SecretTag };
  /** How long a connection nobody uses lasts, in ms; every use starts it again. */
  refreshLife: number;
  now: () => Date;
  newId: () => string;
}

export interface CodeInput {
  code: string;
  clientId: string;
  redirectUri: string;
  verifier: string;
  resource?: string | undefined;
  /** Only an app with a client set up on this server has one. */
  clientSecret?: string | undefined;
}

export interface RefreshInput {
  refreshToken: string;
  clientId?: string | undefined;
  clientSecret?: string | undefined;
}

/** An address without its trailing slash, to compare the ones clients write by hand. */
const plain = (address: string): string => address.replace(/\/+$/, '');

export function isForResource(resource: string | undefined, own: string): boolean {
  if (resource === undefined) return true;
  // Some clients name the server only, without the path of the endpoint.
  return plain(resource) === plain(own) || plain(resource) === new URL(own).origin;
}

/** The app's address with the answer; `iss` says who answers (RFC 9207). */
export function answerUrl(
  issuer: string,
  request: AuthorizationRequest,
  answer: Record<string, string>,
): string {
  const url = new URL(request.redirect_uri);
  for (const [name, value] of Object.entries(answer)) url.searchParams.set(name, value);
  if (request.state !== undefined) url.searchParams.set('state', request.state);
  url.searchParams.set('iss', issuer);
  return url.toString();
}

const after = (now: Date, ms: number): string => instantOf(new Date(now.getTime() + ms));

const isOver = (expiresAt: string, now: Date): boolean =>
  (parseInstant(expiresAt) ?? '') <= instantOf(now);

function provesVerifier(challenge: string, verifier: string): boolean {
  const expected = Buffer.from(challenge);
  const actual = Buffer.from(createHash('sha256').update(verifier).digest('base64url'));
  return expected.length === actual.length && timingSafeEqual(expected, actual);
}

/** Makes the code an app gets for the lifter's yes, and says where to send them with it. */
export async function giveCode<S extends string>(
  deps: TokenDeps<S>,
  userId: string,
  request: AuthorizationRequest,
  given: { clientName: string; scopes: S[] },
): Promise<string> {
  const code = newSecret(deps.tags.code);
  await deps.scope(userId, (trx) =>
    deps.repository.insertCode(trx, {
      user_id: userId,
      prefix: code.prefix,
      secret_hash: code.hash,
      client_id: request.client_id,
      client_name: given.clientName,
      redirect_uri: request.redirect_uri,
      code_challenge: request.code_challenge,
      scopes: given.scopes,
      resource: deps.resource,
      expires_at: after(deps.now(), CODE_LIFE),
    }),
  );
  return answerUrl(deps.issuer, request, { code: code.secret });
}

/** Makes the next access and refresh token of a grant. */
async function issue<S extends string>(
  { repository, tags, refreshLife }: TokenDeps<S>,
  trx: UserTransaction,
  grant: { user_id: string; grant_id: string; scopes: S[] },
  now: Date,
): Promise<TokenAnswer> {
  const [access, refresh] = [newSecret(tags.access), newSecret(tags.refresh)];
  const row = (
    kind: TokenRow['kind'],
    made: { prefix: string; hash: string },
    life: number,
  ): TokenRow => ({
    user_id: grant.user_id,
    grant_id: grant.grant_id,
    prefix: made.prefix,
    secret_hash: made.hash,
    kind,
    expires_at: after(now, life),
  });
  await repository.insertTokens(trx, [
    row('access', access, ACCESS_LIFE),
    row('refresh', refresh, refreshLife),
  ]);
  return {
    access_token: access.secret,
    token_type: 'Bearer',
    expires_in: ACCESS_LIFE / 1000,
    refresh_token: refresh.secret,
    scope: grant.scopes.join(' '),
  };
}

/** Finds the row a secret names and checks the secret against its hash. */
async function found<R extends { secret_hash: string }>(
  tag: SecretTag,
  secret: string,
  find: (prefix: string) => Promise<R | null>,
): Promise<R | null> {
  const prefix = secretPrefix(tag, secret);
  if (prefix === null) return null;
  const row = await find(prefix);
  return row !== null && sameHash(row.secret_hash, hashSecret(secret)) ? row : null;
}

function checkCode<R extends CodeRow<string>>(
  row: R | null,
  input: CodeInput,
  now: Date,
): asserts row is R {
  if (row === null || isOver(row.expires_at, now))
    throw new OAuthError('invalid_grant', 'The code is unknown or has expired');
  if (row.client_id !== input.clientId || row.redirect_uri !== input.redirectUri)
    throw new OAuthError('invalid_grant', 'The code was given to another client or address');
  if (!provesVerifier(row.code_challenge, input.verifier))
    throw new OAuthError('invalid_grant', 'code_verifier does not match the code_challenge');
}

export async function exchangeCode<S extends string>(
  deps: TokenDeps<S>,
  input: CodeInput,
): Promise<TokenAnswer> {
  const { db, scope, repository } = deps;
  const now = deps.now();
  if (!isForResource(input.resource, deps.resource))
    throw new OAuthError('invalid_target', 'The code is not for that resource');
  const row = await found(deps.tags.code, input.code, (prefix) => repository.findCode(db, prefix));
  checkCode(row, input, now);
  const grantId = deps.newId();
  const answer = await scope(row.user_id, async (trx) => {
    if (!(await repository.useCode(trx, row.prefix, grantId))) return null;
    await repository.sweep(trx, instantOf(now));
    await repository.insertGrant(trx, {
      user_id: row.user_id,
      id: grantId,
      client_name: row.client_name,
      redirect_host: redirectTarget(row.redirect_uri).host,
      client_id: row.client_id,
      scopes: row.scopes,
      resource: row.resource,
      created_at: instantOf(now),
    });
    return issue(deps, trx, { ...row, grant_id: grantId }, now);
  });
  if (answer !== null) return answer;
  // Someone holds a code that was already used: whatever it opened is closed (OAuth 2.1 §4.1.3).
  const used = await repository.findCode(db, row.prefix);
  const opened = used?.grant_id ?? null;
  if (opened !== null) await scope(row.user_id, (trx) => repository.deleteGrant(trx, opened));
  throw new OAuthError('invalid_grant', 'The code was already used');
}

export async function refreshTokens<S extends string>(
  deps: TokenDeps<S>,
  input: RefreshInput,
): Promise<TokenAnswer> {
  const { db, scope, repository } = deps;
  const now = deps.now();
  const token = await found(deps.tags.refresh, input.refreshToken, (prefix) =>
    repository.findToken(db, prefix),
  );
  if (token === null || isOver(token.expires_at, now))
    throw new OAuthError('invalid_grant', 'The refresh token is unknown or has expired');
  if (input.clientId !== undefined && input.clientId !== token.client_id)
    throw new OAuthError('invalid_grant', 'The refresh token was given to another client');
  const answer = await scope(token.user_id, async (trx) => {
    const keepUntil = after(now, USED_REFRESH_KEPT);
    const usedAt = await repository.useRefresh(trx, token.prefix, instantOf(now), keepUntil);
    if (usedAt === null) return null;
    if (isOver(after(new Date(Date.parse(parseInstant(usedAt) ?? '')), REFRESH_GRACE), now)) {
      await repository.deleteGrant(trx, token.grant_id);
      return null;
    }
    await repository.sweep(trx, instantOf(now));
    return issue(deps, trx, token, now);
  });
  if (answer === null) throw new OAuthError('invalid_grant', 'The refresh token was already used');
  return answer;
}
