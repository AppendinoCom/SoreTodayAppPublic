import { useQuery } from '@tanstack/react-query';
import { useCallback } from 'react';
import { useSearchParams } from 'react-router-dom';
import { useAuth } from '../auth/AuthProvider';
import { usePreferences } from '../prefs/PreferencesProvider';
import { DEFAULT_PERIOD, parsePeriod, withPeriod, type Period } from './period';
import { PICKED_DAYS, withPickedDays } from './pickedDays';
import type { Units } from './words';

type Query = Record<string, string | number | boolean | undefined>;

/** What makes a statistic stale: a changed workout, weigh-in or measurement. */
export const sourceOf = (path: string) =>
  ['body-weights', 'body-measurements'].find((source) => path.startsWith(`/v1/${source}/`)) ??
  'workouts';

/**
 * One of the API's statistics. The answer of the period before stays on the page while the next
 * one loads, so that charts do not blink.
 */
export function useStats<T>(path: string, query: Query = {}, enabled = true) {
  const { api, activeClient } = useAuth();
  return useQuery({
    queryKey: [sourceOf(path), 'stats', activeClient?.userId ?? 'own', path, query],
    queryFn: () => api.get<T>(path, query),
    // Only while the period changes: another muscle or exercise starts empty, not with the last one.
    placeholderData: (old, before) => (before?.queryKey[3] === path ? old : undefined),
    staleTime: 30_000,
    enabled,
  });
}

/** The period in the address, how to change it and how links carry it along. */
export function usePeriod() {
  const [params, setParams] = useSearchParams();
  const period = parsePeriod(params.get('period'));
  const setPeriod = useCallback(
    (next: Period) =>
      setParams(
        (old) => {
          const changed = new URLSearchParams(old);
          changed.delete(PICKED_DAYS);
          if (next === DEFAULT_PERIOD) changed.delete('period');
          else changed.set('period', next);
          return changed;
        },
        { replace: true },
      ),
    [setParams],
  );
  const days = params.get(PICKED_DAYS);
  const link = useCallback(
    (path: string) => withPickedDays(withPeriod(path, period), days),
    [period, days],
  );
  return { period, setPeriod, link };
}

export function useUnits(): Units {
  const { weightUnit, distanceUnit, effortScale } = usePreferences().prefs;
  return { weight: weightUnit, distance: distanceUnit, effort: effortScale };
}
