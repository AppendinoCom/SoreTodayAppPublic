import { isTrainingPath } from '../../live/kept/livePath';
import { visibleTabs, type AppPrefsWeb, type AppTab } from '../../prefs/appPrefs';

const CLIENT_MODE_TABS: AppTab[] = ['today', 'workouts', 'progress'];

/** The parts of the portal shown: by the lifter's focus, or those a coach sees of a client. */
export const shownTabs = (
  prefs: Pick<AppPrefsWeb, 'focus' | 'wellnessEnabled'>,
  clientMode: boolean,
): AppTab[] => (clientMode ? CLIENT_MODE_TABS : visibleTabs(prefs));

const PAST_WORKOUT = '/progress/history/';

/**
 * Whether a page belongs to a part that is not shown. A past workout stays without Progress, as
 * the app keeps it in Wellness focus (`focus_routes.dart`): Today lists those of the day.
 */
export function isHiddenPath(pathname: string, tabs: AppTab[], clientMode: boolean): boolean {
  if (clientMode) {
    return !(
      pathname === '/' ||
      pathname.startsWith('/workouts') ||
      pathname.startsWith('/progress')
    );
  }
  if (pathname.startsWith('/coaching') || pathname.startsWith(PAST_WORKOUT)) return false;
  if (!tabs.includes('workouts') && isTrainingPath(pathname)) return true;
  if (!tabs.includes('workouts') && pathname.startsWith('/workouts')) return true;
  if (!tabs.includes('progress') && pathname.startsWith('/progress')) return true;
  if (!tabs.includes('wellness') && pathname.startsWith('/wellness')) return true;
  return false;
}
