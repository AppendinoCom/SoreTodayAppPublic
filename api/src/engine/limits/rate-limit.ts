/**
 * Fixed-window request counting per key: at most `limit` requests in each window of
 * `windowMs`. Pure: the caller passes the time, so it is deterministic in tests.
 */
export interface RateLimiter {
  /** Counts a request; says whether it may go on and, if not, in how many ms the window ends. */
  take(key: string, nowMs: number): { allowed: true } | { allowed: false; retryAfterMs: number };
}

export function createRateLimiter(limit: number, windowMs: number): RateLimiter {
  const windows = new Map<string, { start: number; count: number }>();
  let lastSweep = 0;
  return {
    take(key, nowMs) {
      // Forget windows that are over now and then, so the map does not grow without end.
      if (nowMs - lastSweep >= windowMs) {
        for (const [k, w] of windows) if (nowMs - w.start >= windowMs) windows.delete(k);
        lastSweep = nowMs;
      }
      const current = windows.get(key);
      if (current === undefined || nowMs - current.start >= windowMs) {
        windows.set(key, { start: nowMs, count: 1 });
        return { allowed: true };
      }
      if (current.count >= limit)
        return { allowed: false, retryAfterMs: current.start + windowMs - nowMs };
      current.count += 1;
      return { allowed: true };
    },
  };
}
