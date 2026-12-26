import { createContext, useContext } from 'react';
import type { StartRequest } from './startRequest';

export interface StartApi {
  start(request: StartRequest): void;
  /** Something is being started: its buttons wait. */
  starting: boolean;
}

export const StartContext = createContext<StartApi | null>(null);

/** Starts workouts from anywhere on the web; null while a coach acts for a client. */
export const useStart = (): StartApi | null => useContext(StartContext);
