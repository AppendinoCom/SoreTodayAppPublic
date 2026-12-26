import { useEffect, useSyncExternalStore } from 'react';
import { useNow } from '../useNow';
import { restProgress, secondsLeft, type RestClock, type RestTimer } from './restTimer';

/** The running rest and what is left of it, counted while something shows it. */
export function useRestLeft(clock: RestClock): {
  timer: RestTimer | null;
  left: number;
  progress: number;
} {
  const timer = useSyncExternalStore(clock.subscribe, clock.timer);
  const tick = useNow(timer !== null);
  const now = Math.max(tick, timer?.startedAt ?? 0);
  return {
    timer,
    left: timer ? secondsLeft(timer, now) : 0,
    progress: timer ? restProgress(timer, now) : 0,
  };
}

/** Keeps the screen on while `on`, where the browser can. */
export function useScreenOn(on: boolean): void {
  useEffect(() => {
    if (!on || !('wakeLock' in navigator)) return;
    let lock: WakeLockSentinel | null = null;
    let left = false;
    // The browser lets the lock go whenever the page is hidden.
    const ask = async () => {
      if (document.visibilityState !== 'visible') return;
      try {
        const granted = await navigator.wakeLock.request('screen');
        if (left) void granted.release();
        else lock = granted;
      } catch {
        // Refused, on a low battery for one: the screen sleeps as usual.
      }
    };
    void ask();
    document.addEventListener('visibilitychange', ask);
    return () => {
      left = true;
      document.removeEventListener('visibilitychange', ask);
      void lock?.release();
    };
  }, [on]);
}
