/** Wrong codes in a row that lock the review sign-in. */
export const MAX_WRONG_CODES = 5;
/** How long it stays locked after them. */
export const LOCKED_MS = 15 * 60_000;

/**
 * Counts wrong codes. In memory is enough: there is one address, one instance of the API, and a
 * restart gives a guesser five more tries at a code of at least eight digits.
 */
export function createLockout() {
  let wrong = 0;
  let lockedUntil = 0;
  return {
    isLocked: (now: Date) => now.getTime() < lockedUntil,
    /** One more wrong code; says how many there were in a row. */
    fail(now: Date): number {
      wrong += 1;
      if (wrong < MAX_WRONG_CODES) return wrong;
      const count = wrong;
      lockedUntil = now.getTime() + LOCKED_MS;
      wrong = 0;
      return count;
    },
    clear() {
      wrong = 0;
    },
  };
}
