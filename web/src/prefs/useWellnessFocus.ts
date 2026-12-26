import { useAuth } from '../auth/AuthProvider';
import { usePreferences } from './PreferencesProvider';

/** The lifter's own portal is about wellness: training and its pages are hidden. */
export function useWellnessFocus(): boolean {
  const { prefs } = usePreferences();
  const { activeClient } = useAuth();
  return prefs.focus === 'wellness' && activeClient === null;
}
