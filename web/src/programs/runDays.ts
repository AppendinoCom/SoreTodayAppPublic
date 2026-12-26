import { useQuery } from '@tanstack/react-query';
import type { RunDays } from '../api/types';
import { useAuth } from '../auth/AuthProvider';

/**
 * The days of the run of `programId` and where each stands (ADR 0007); `null` reads nothing. The
 * week card and the program's tile share it, so a skip refreshes both at once.
 */
export function useRunDays(programId: string | null) {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['run-days', programId],
    queryFn: () => api.get<RunDays>(`/v1/program-runs/${encodeURIComponent(programId ?? '')}/days`),
    enabled: programId !== null,
  });
}
