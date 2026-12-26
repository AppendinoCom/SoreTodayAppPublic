import { usePreferences } from '../prefs/PreferencesProvider';
import { useAutomaticZones } from '../wellness/heartZones';
import { useCardioSettings } from './useCardio';

/**
 * The lowest bpm of zones 2 to 5 a target is told by: the lifter's own, else the phone's automatic
 * ones. Null says it in words, with nothing known of the heart or no heart rate wanted.
 */
export function useZoneBounds(): readonly number[] | null {
  const { prefs } = usePreferences();
  const own = useCardioSettings().data?.heart_zones ?? null;
  const automatic = useAutomaticZones();
  if (prefs.heartRateSource === 'none') return null;
  return own ?? automatic?.lowers ?? null;
}
