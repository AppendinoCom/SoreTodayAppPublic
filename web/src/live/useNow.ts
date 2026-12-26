import { useSyncExternalStore } from 'react';

const TICK_MS = 250;

const never = () => () => undefined;
const everyTick = (onTick: () => void) => {
  const interval = setInterval(onTick, TICK_MS);
  return () => clearInterval(interval);
};
const currentTick = () => Math.floor(Date.now() / TICK_MS) * TICK_MS;

/** The time in ms, going on while `on`: for a clock that is on the page. */
export const useNow = (on: boolean): number =>
  useSyncExternalStore(on ? everyTick : never, currentTick);
