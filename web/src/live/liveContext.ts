import { createContext, useContext } from 'react';
import type { PartClocks } from './cardio/partClocks';
import type { LiveStores } from './liveStores';
import type { RestSound } from './rest/restSound';
import type { RestClock } from './rest/restTimer';

/** Training on the web: what is running, what is still unsent, the rest between sets, and cardio. */
export interface LiveContextValue {
  stores: LiveStores;
  rest: RestClock;
  /** The clocks of the cardio sessions being done. */
  clocks: PartClocks;
  sound: RestSound;
}

export const LiveContext = createContext<LiveContextValue | null>(null);

export function useLive(): LiveContextValue {
  const context = useContext(LiveContext);
  if (!context) throw new Error('useLive must be used inside LiveProvider');
  return context;
}

/** Whether training is possible here at all: not while a coach acts for a client. */
export const useMayTrain = (): boolean => useContext(LiveContext) !== null;
