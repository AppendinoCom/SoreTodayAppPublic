import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import type { RoutineWeek } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useNotice } from '../../ui/Notice';
import { refreshPlan } from '../../programs/planKeys';

const KEY = ['routine-week'];

/** The lifter's own week of routines: every week, and this one with its moves. */
export function useRoutineWeek() {
  const { api } = useAuth();
  return useQuery({ queryKey: KEY, queryFn: () => api.get<RoutineWeek>('/v1/routine-week') });
}

export type RoutineWeekChange =
  | { type: 'weekday'; weekday: number; routineId: string | null }
  | { type: 'move'; from: string; to: string }
  | { type: 'undo' };

export function useRoutineWeekChange() {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (change: RoutineWeekChange) => {
      if (change.type === 'undo') return api.delete<RoutineWeek>('/v1/routine-week/moves');
      if (change.type === 'move') {
        const { from, to } = change;
        return api.post<RoutineWeek>('/v1/routine-week/moves', { from, to });
      }
      const path = `/v1/routine-week/weekdays/${change.weekday}`;
      return api.put<RoutineWeek>(path, { routine_id: change.routineId });
    },
    onSuccess: (week) => {
      queryClient.setQueryData(KEY, week);
      void queryClient.invalidateQueries({ queryKey: ['plan-check'] });
      return refreshPlan(queryClient);
    },
    onError: (error) => notice.error(error),
  });
}
