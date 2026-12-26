import { useSyncExternalStore } from 'react';
import type { TimerBeep } from '../../prefs/appPrefs';

/**
 * Whether the timers sound in this browser. Its own switch beside the phone's setting: a computer
 * in an office stays quiet while the phone in the gym beeps.
 */
export type OwnSound = 'on' | 'off' | null;

const KEY = 'soretoday.sound';
const listeners = new Set<() => void>();

const own = (): OwnSound => {
  const kept = localStorage.getItem(KEY);
  return kept === 'on' || kept === 'off' ? kept : null;
};

function subscribe(listener: () => void): () => void {
  listeners.add(listener);
  window.addEventListener('storage', listener);
  return () => {
    listeners.delete(listener);
    window.removeEventListener('storage', listener);
  };
}

export function turnTimerSound(on: boolean): void {
  localStorage.setItem(KEY, on ? 'on' : 'off');
  for (const listener of listeners) listener();
}

/** The beeps here: the phone's own until this browser says otherwise. */
export function beepHere(choice: OwnSound, setting: TimerBeep): TimerBeep {
  if (choice === 'off') return 'off';
  return choice === 'on' && setting === 'off' ? 'end' : setting;
}

export const useTimerBeep = (setting: TimerBeep): TimerBeep =>
  beepHere(
    useSyncExternalStore(subscribe, own, () => null),
    setting,
  );
