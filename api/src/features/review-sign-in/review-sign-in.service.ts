import { createHash, timingSafeEqual } from 'node:crypto';
import { createLockout } from './lockout.js';
import type { OneTimeCodes } from './one-time-codes.js';

export interface ReviewSignInDeps {
  /** The one address this works for. */
  email: string;
  /** The code the owner gave the reviewers. */
  code: string;
  oneTimeCodes: OneTimeCodes;
  now: () => Date;
  /** Writes a warning to the server's log. */
  warn: (context: object, message: string) => void;
}

export interface ReviewSignInService {
  /** A fresh one-time code; null for another address, a wrong code, and while locked. */
  exchange(email: string, code: string): Promise<string | null>;
}

/** Whether [given] is the address the reviewers sign in with, however it was typed. */
export function isReviewAddress(given: string, reviewEmail: string | null): boolean {
  return reviewEmail !== null && given.trim().toLowerCase() === reviewEmail;
}

/** Compares in constant time; hashed first, so that both sides are as long. */
function isSame(given: string, expected: string): boolean {
  const digest = (value: string) => createHash('sha256').update(value).digest();
  return timingSafeEqual(digest(given), digest(expected));
}

/**
 * Signs App Review and Google Play reviewers in: they cannot read the mail of the demo account, so
 * they type a fixed code, and this gives the app a real one-time code for it.
 */
export function createReviewSignInService(deps: ReviewSignInDeps): ReviewSignInService {
  const lockout = createLockout();
  return {
    async exchange(email, code) {
      if (!isReviewAddress(email, deps.email)) return null;
      const at = deps.now();
      if (lockout.isLocked(at)) return null;
      if (!isSame(code.trim(), deps.code)) {
        deps.warn({ wrongCodes: lockout.fail(at) }, 'review sign-in: wrong code');
        return null;
      }
      lockout.clear();
      return deps.oneTimeCodes(deps.email);
    },
  };
}
