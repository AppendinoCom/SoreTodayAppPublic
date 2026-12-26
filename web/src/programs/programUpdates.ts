import { useQuery } from '@tanstack/react-query';
import type { AvailableProgramUpdate } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { useManagedByCoach } from '../coaching/useCoaching';

/** The setting with the versions the lifter turned down, by program; the app writes it, too. */
export const KEPT_VERSIONS = 'programUpdates.kept';

export const PROGRAM_UPDATES_KEY = ['program-updates'];

/**
 * The newer version of a program the lifter has; none while a coach manages the plan, as in the
 * app, nor for a coach looking at a client.
 */
export function useProgramUpdate(programId: string): AvailableProgramUpdate | null {
  const { api, activeClient } = useAuth();
  const { managed, loading } = useManagedByCoach();
  const query = useQuery({
    queryKey: PROGRAM_UPDATES_KEY,
    queryFn: () => api.get<{ updates: AvailableProgramUpdate[] }>('/v1/catalog/updates'),
    enabled: activeClient === null && !loading && !managed,
    staleTime: 60_000,
  });
  if (activeClient !== null || loading || managed) return null;
  return query.data?.updates.find(({ program_id }) => program_id === programId) ?? null;
}
