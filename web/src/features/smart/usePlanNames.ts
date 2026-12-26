import { useQuery } from '@tanstack/react-query';
import type { Routine } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useCardioCatalogue } from '../../cardio/useCardio';
import type { PlanNames } from '../../programs/plannedName';

/** What names the items of the weekly plan here. */
export function usePlanNames(): PlanNames {
  const { api } = useAuth();
  const catalogue = useCardioCatalogue().data;
  const { data } = useQuery({
    queryKey: ['routines'],
    queryFn: () => api.get<{ routines: Routine[] }>('/v1/routines'),
  });
  return {
    catalogue,
    routineName: (id) => data?.routines.find((routine) => routine.id === id)?.name,
  };
}
