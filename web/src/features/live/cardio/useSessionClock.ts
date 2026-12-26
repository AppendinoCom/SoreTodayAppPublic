import { useEffect, useSyncExternalStore } from 'react';
import type { LiveExercise } from '../../../api/types';
import { isRunning, type PartClock } from '../../../live/cardio/partClock';
import { beepsAhead } from '../../../live/cardio/partCues';
import type { LiveSession } from '../../../live/cardio/session';
import { useLive } from '../../../live/liveContext';
import { useTimerBeep } from '../../../live/rest/timerSound';
import { useNow } from '../../../live/useNow';
import { usePreferences } from '../../../prefs/PreferencesProvider';
import { useLivePage } from '../livePageContext';

/** The clock of a session on the page: it goes on, logs the parts as they end and sounds them. */
export function useSessionClock(
  exercise: LiveExercise,
  session: LiveSession,
): { clock: PartClock; now: number } {
  const { cardio } = useLivePage();
  const { clocks, sound } = useLive();
  const { phaseCues, timerBeep: setting } = usePreferences().prefs;
  const timerBeep = useTimerBeep(setting);
  useSyncExternalStore(clocks.subscribe, clocks.snapshot);
  const clock = cardio.clockOf(exercise, session);
  const runs = isRunning(clock);
  const now = Math.max(useNow(runs), Date.parse(clock.startedAt ?? '') || 0);
  useEffect(() => cardio.look(exercise, session), [cardio, exercise, session, now]);

  const { guide } = session;
  const sounds = phaseCues && timerBeep !== 'off';
  useEffect(() => {
    sound.schedule('parts', sounds ? beepsAhead(clock, guide, Date.now()) : []);
    return () => sound.schedule('parts', []);
  }, [sound, sounds, guide, clock]);
  return { clock, now };
}
