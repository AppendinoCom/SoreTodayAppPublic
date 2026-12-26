import { useQuery } from '@tanstack/react-query';
import type { Routine, RoutineFolder } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { routineChoices } from './routineChoices';

/** The routines for a picker, told apart by folder when names repeat; asked for while `enabled`. */
export function useRoutineChoices(routines: readonly Routine[], enabled = true) {
  const { api } = useAuth();
  const folders = useQuery({
    queryKey: ['routine-folders'],
    enabled,
    queryFn: () => api.get<{ folders: RoutineFolder[] }>('/v1/routine-folders'),
  });
  return routineChoices(routines, folders.data?.folders ?? []);
}
