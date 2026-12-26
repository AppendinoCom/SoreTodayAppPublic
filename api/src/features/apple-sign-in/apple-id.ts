import { z } from 'zod';
import {
  APPLE_ISSUER,
  createAppleClientSecret,
  type AppleSigningKey,
} from './apple-client-secret.js';

const TIMEOUT_MS = 10_000;

/** Apple's side of Sign in with Apple, as far as deleting an account needs it. */
export interface AppleId {
  /** Exchanges the app's one-time code (valid for five minutes) for a refresh token. */
  exchangeCode(code: string, clientId: string): Promise<string>;
  /** Ends the app's access to the lifter's Apple Account. */
  revoke(refreshToken: string, clientId: string): Promise<void>;
}

/** Apple did not take the code: used, too old, or another app's. */
export class AppleRefusedError extends Error {
  override name = 'AppleRefusedError';
}

/** Apple could not be reached or answered something else. */
export class AppleUnavailableError extends Error {
  override name = 'AppleUnavailableError';
}

const tokens = z.object({ refresh_token: z.string().min(1) });
const failure = z.object({ error: z.string().max(100) });

/** Apple's error code, or the bare status; nothing else of the answer is repeated. */
async function reasonOf(response: Response): Promise<string> {
  const body = failure.safeParse(await response.json().catch(() => null));
  return body.success ? `${response.status} ${body.data.error}` : String(response.status);
}

export function createAppleId(
  key: AppleSigningKey,
  { now, fetchImpl = fetch }: { now: () => Date; fetchImpl?: typeof fetch },
): AppleId {
  async function post(path: string, clientId: string, fields: Record<string, string>) {
    const secret = await createAppleClientSecret(key, clientId, now()).catch(() => {
      throw new AppleUnavailableError('The Sign in with Apple key cannot be read');
    });
    try {
      return await fetchImpl(`${APPLE_ISSUER}/auth/${path}`, {
        method: 'POST',
        body: new URLSearchParams({ client_id: clientId, client_secret: secret, ...fields }),
        signal: AbortSignal.timeout(TIMEOUT_MS),
      });
    } catch (error) {
      const kind = error instanceof Error ? error.name : 'unknown error';
      throw new AppleUnavailableError(`Apple could not be reached: ${kind}`);
    }
  }

  return {
    async exchangeCode(code, clientId) {
      const response = await post('token', clientId, { grant_type: 'authorization_code', code });
      if (!response.ok) {
        const reason = await reasonOf(response);
        // `invalid_client` is our key or app id, not the lifter's code.
        if (reason.endsWith('invalid_grant')) throw new AppleRefusedError(reason);
        throw new AppleUnavailableError(`Apple answered ${reason}`);
      }
      const body = tokens.safeParse(await response.json().catch(() => null));
      if (!body.success) throw new AppleUnavailableError('Apple sent no refresh token');
      return body.data.refresh_token;
    },
    async revoke(refreshToken, clientId) {
      const fields = { token: refreshToken, token_type_hint: 'refresh_token' };
      const response = await post('revoke', clientId, fields);
      if (!response.ok) {
        throw new AppleUnavailableError(`Apple answered ${await reasonOf(response)}`);
      }
    },
  };
}
