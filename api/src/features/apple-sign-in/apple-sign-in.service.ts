import { ApiError } from '../../plugins/api-error.js';
import { AppleRefusedError, AppleUnavailableError, type AppleId } from './apple-id.js';
import type { AppleSignInRepository } from './apple-sign-in.repository.js';

export interface AppleSignInService {
  /**
   * Exchanges the code the app got from Apple and keeps the token for the day the account is
   * deleted. That the code is the lifter's own is not checked further: whoever holds it could have
   * signed in with it.
   */
  keep(userId: string, code: string, clientId: string): Promise<void>;
  /** Revokes the token at Apple and forgets it. Apple not answering does not stop the deletion. */
  revoke(userId: string): Promise<void>;
}

export interface AppleSignInDeps {
  repository: AppleSignInRepository;
  /** Null on a server without a Sign in with Apple key. */
  apple: AppleId | null;
  /** The bundle ids of the app; a code belongs to one of them. */
  clientIds: readonly string[];
  now: () => Date;
  warn: (context: object, message: string) => void;
}

function problemOf(error: unknown, warn: AppleSignInDeps['warn']): unknown {
  if (error instanceof AppleRefusedError)
    return new ApiError(400, 'apple_code_refused', 'Apple did not accept the code');
  if (error instanceof AppleUnavailableError) {
    warn({ reason: error.message }, 'Sign in with Apple: code not exchanged');
    return new ApiError(502, 'apple_unavailable', 'Apple could not be reached');
  }
  return error;
}

export function createAppleSignInService(deps: AppleSignInDeps): AppleSignInService {
  const { repository, apple, clientIds, now, warn } = deps;
  return {
    async keep(userId, code, clientId) {
      if (apple === null)
        throw new ApiError(503, 'apple_sign_in_unavailable', 'This server has no Apple key');
      if (!clientIds.includes(clientId))
        throw new ApiError(400, 'apple_client_unknown', 'Not an app of this server');
      const refreshToken = await apple.exchangeCode(code, clientId).catch((error: unknown) => {
        throw problemOf(error, warn);
      });
      await repository.save(userId, { refreshToken, clientId }, now());
    },
    async revoke(userId) {
      const token = await repository.find(userId);
      if (token === null) return;
      try {
        if (apple === null) throw new AppleUnavailableError('no key on this server');
        await apple.revoke(token.refreshToken, token.clientId);
      } catch (error) {
        const reason = error instanceof AppleUnavailableError ? error.message : 'unexpected error';
        warn({ reason }, 'Sign in with Apple: token not revoked');
      }
      await repository.remove(userId);
    },
  };
}
