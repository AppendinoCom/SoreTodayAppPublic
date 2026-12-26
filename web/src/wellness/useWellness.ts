import { useQuery } from '@tanstack/react-query';
import type { Tonight, WeighIn, WellnessDay } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { addDays, todayString } from '../lib/format';

/** The blocks of a snapshot a view reads; `none` for the scores alone, all when left out. */
export type SnapshotDetails = string;

interface DaysOptions {
  details?: SnapshotDetails;
  enabled?: boolean;
}

/** The days with wellness data from `from` to `to`, newest first; at most half a year at once. */
export function useWellnessDays(from: string, to: string, options: DaysOptions = {}) {
  const { api } = useAuth();
  const { details, enabled = true } = options;
  return useQuery({
    queryKey: ['wellness', from, to, details ?? 'all'],
    queryFn: () =>
      api.get<{ days: WellnessDay[] }>('/v1/wellness/days', {
        from,
        to,
        ...(details === undefined ? {} : { details }),
      }),
    staleTime: 30_000,
    enabled,
  });
}

/** The last `count` days of wellness, newest first as the API returns them. */
export function useRecentWellness(count: number, options: DaysOptions = {}) {
  const today = todayString();
  return useWellnessDays(addDays(today, 1 - count), today, options);
}

/** Sleep needed tonight, the debt and the bedtime, for the night after today. */
export function useTonight() {
  const { api } = useAuth();
  const day = todayString();
  return useQuery({
    queryKey: ['wellness-tonight', day],
    queryFn: () => api.get<Tonight>('/v1/wellness/tonight', { day }),
    staleTime: 30_000,
  });
}

export function useBodyWeights(limit = 100) {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['body-weights', limit],
    queryFn: () => api.get<{ weigh_ins: WeighIn[] }>('/v1/body-weights', { limit }),
    staleTime: 30_000,
  });
}

export function dayOf(days: WellnessDay[] | undefined, day: string): WellnessDay | undefined {
  return days?.find((entry) => entry.day === day);
}
