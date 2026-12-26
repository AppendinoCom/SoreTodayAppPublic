import { keepPreviousData, useQuery } from '@tanstack/react-query';
import type { PlanVolume, PlanWeekVolume } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useSettled } from '../../lib/useSettled';
import type { ProgramDocument } from '../model';

/**
 * What the draft asks for week by week: sets per muscle, length of the days and muscles that drop.
 * The server counts, by the rule of the weekly volume of the log; the page only shows it.
 */
export function usePlanVolume(program: ProgramDocument): {
  weeks: readonly PlanWeekVolume[];
  isError: boolean;
} {
  const { api } = useAuth();
  const settled = useSettled(program);
  const query = useQuery({
    queryKey: ['plan-volume', settled],
    queryFn: () =>
      api.post<PlanVolume>('/v1/stats/plan-volume', {
        document: { ...settled, name: settled.name.trim() || 'Program' },
      }),
    placeholderData: keepPreviousData,
    staleTime: Infinity,
    gcTime: 60_000,
  });
  return { weeks: query.data?.weeks ?? [], isError: query.isError };
}
