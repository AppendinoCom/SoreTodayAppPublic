import { useQuery } from '@tanstack/react-query';
import type { GettingStarted } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { usePreferences } from '../prefs/PreferencesProvider';

/** Where the first start opens. */
export const SETUP_PATH = '/setup';

/** The same questions for someone who has been through them. */
export const SETUP_AGAIN_PATH = `${SETUP_PATH}?again=1`;

/** Where the history of another app is taken in. */
export const IMPORT_PATH = '/profile/import';

/** The ready-made programs: the first way the first start and the first steps on Home offer. */
export const READY_MADE_PROGRAMS_PATH = '/workouts/ready-made';

/** The settings of the first start, the same as the app's (`OnboardingProfile.key…`). */
export const SETUP_KEY = {
  completed: 'onboarding.completed',
  step: 'onboarding.step',
  history: 'onboarding.history',
  start: 'onboarding.start',
  listHidden: 'onboarding.checklistDismissed',
} as const;

export const gettingStartedKey = ['getting-started'] as const;

/** Where a new lifter stands. Asked anew by every page: a gym or a routine changes it. */
export function useGettingStarted(enabled = true) {
  const { api } = useAuth();
  return useQuery({
    queryKey: gettingStartedKey,
    queryFn: () => api.get<GettingStarted>('/v1/getting-started'),
    staleTime: 0,
    enabled,
  });
}

/** Whether the first start is ahead; `unknown` while the server is asked. */
export type SetupStanding = 'unknown' | 'ahead' | 'over';

export function setupStanding(
  isOver: boolean,
  query: { data?: GettingStarted | undefined; isError: boolean; isFetching: boolean },
): SetupStanding {
  // A server that does not answer is no reason to keep the portal closed.
  if (isOver || query.isError) return 'over';
  if (!query.data) return 'unknown';
  if (!query.data.setup_needed) return 'over';
  return query.isFetching ? 'unknown' : 'ahead';
}

/** Never ahead for a coach who acts for a client: it is the client's to answer. */
export function useSetupStanding(): SetupStanding {
  const { raw } = usePreferences();
  const { activeClient } = useAuth();
  const isOver = raw[SETUP_KEY.completed] === true || activeClient !== null;
  return setupStanding(isOver, useGettingStarted(!isOver));
}
