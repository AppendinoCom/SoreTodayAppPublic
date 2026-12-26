import { ApiProblem } from '../../../api/client';
import { t } from '../../../text/text';

/** What an app sends a person to `/authorize` with (docs/adr/0008-oauth-sign-in.md). */
export interface AuthorizeRequest {
  response_type: string;
  client_id: string;
  redirect_uri: string;
  code_challenge: string;
  code_challenge_method: string;
  scope?: string;
  resource?: string;
  state?: string;
}

const NEEDED = [
  'response_type',
  'client_id',
  'redirect_uri',
  'code_challenge',
  'code_challenge_method',
] as const;
const OPTIONAL = ['scope', 'resource', 'state'] as const;

/** The request of the address; null when a part it needs is missing. The API checks the rest. */
export function requestFrom(search: string): AuthorizeRequest | null {
  const query = new URLSearchParams(search);
  const entries = [...NEEDED, ...OPTIONAL].flatMap((name) => {
    const value = query.get(name);
    return value ? [[name, value] as const] : [];
  });
  const request = Object.fromEntries(entries);
  return NEEDED.every((name) => name in request) ? (request as unknown as AuthorizeRequest) : null;
}

export type Access = 'write' | 'read';

/** The person's answer for the API; a checked app has one fixed access, so none is sent for it. */
export const decisionOf = (request: AuthorizeRequest, allow: boolean, access: Access | null) => ({
  request,
  allow,
  ...(access && { scopes: access === 'write' ? ['read', 'write'] : ['read'] }),
});

const START_AGAIN = t('Go back to the app and start connecting again.');

const REFUSED: Record<string, string> = {
  validation_failed: t('The link the app sent you with is not complete. {startAgain}', {
    startAgain: START_AGAIN,
  }),
  oauth_unknown_client: t('This server does not know the app the link is for. {startAgain}', {
    startAgain: START_AGAIN,
  }),
  oauth_redirect_mismatch: t(
    'The app asked to send you back to an address it did not give before, so nothing was connected.',
  ),
  oauth_wrong_resource: t('The app asked for access to another server than this one.'),
  oauth_wrong_scope: t('The app asked for more than it may see here, so nothing was connected.'),
  not_found: t('This server does not let apps connect by signing in.'),
};

/** Why the app cannot connect, for the person who was sent here. */
export function refusalText(error: unknown): string {
  if (error instanceof ApiProblem) return REFUSED[error.code] ?? error.message;
  return error instanceof Error ? error.message : t('Something went wrong.');
}
export const INCOMPLETE_LINK = REFUSED.validation_failed as string;
export const UNKNOWN_CHECKED_APP = t(
  'This page cannot say what the app would see, so nothing was connected. Reload it and try again.',
);
