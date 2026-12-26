import type { WellnessDay } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { usePreferences } from '../prefs/PreferencesProvider';
import { useRecentWellness } from './useWellness';

/** The heart-rate zones the phone worked out for the lifter. */
export interface AutomaticZones {
  /** The lowest bpm of zones 2 to 5. */
  lowers: number[];
  /** From the maximum heart rate alone, while no resting rate is known. */
  isRough: boolean;
}

/** Days looked back for them: only the last day the phone wrote as today has them. */
const LOOK_BACK = 14;

/** The zones of the latest of these days, newest first; null from an app that does not send them. */
export function automaticZonesOf(days: readonly WellnessDay[]): AutomaticZones | null {
  for (const { scores } of days) {
    const zones = scores?.heartZones;
    if (!zones) continue;
    const { lowers, from } = zones;
    const rising = lowers.every((bpm, i) => i === 0 || bpm > lowers[i - 1]!);
    return lowers.length === 4 && rising ? { lowers, isRough: from === 'maximum' } : null;
  }
  return null;
}

/**
 * The lifter's automatic zones. They come with the numbers of Wellness, so there are none with it
 * off, and none for a coach in a client's account: they are made of the client's resting heart rate.
 * Undefined until they are read.
 */
export function useAutomaticZones(): AutomaticZones | null | undefined {
  const { activeClient } = useAuth();
  const { prefs } = usePreferences();
  const enabled = activeClient === null && prefs.wellnessActive;
  const { data, isError } = useRecentWellness(LOOK_BACK, { details: 'heartZones', enabled });
  if (!enabled || isError) return null;
  return data && automaticZonesOf(data.days);
}
