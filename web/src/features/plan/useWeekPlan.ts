import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import type { WeekPlan } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { todayString } from '../../lib/format';
import { useNotice } from '../../ui/Notice';
import { refreshPlan } from '../../programs/planKeys';
import { CHANGE_NOTICE, postChange, undoOf, type WeekChange } from './weekChange';
import { t } from '../../text/text';

/** The week `day` is in: what is planned, what was done and what the planner offers. */
export function useWeekPlan(day: string) {
  const { api } = useAuth();
  const today = todayString();
  return useQuery({
    queryKey: ['week-plan', day, today],
    queryFn: () => api.get<WeekPlan>('/v1/week-plan', { day, today }),
    // The week before stays on the page while the next one loads.
    placeholderData: (before) => before,
  });
}

/** Accepting this week's proposal and changing the week, each shown at once and undone if it can be. */
export function useWeekPlanActions(week: WeekPlan | undefined) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const today = week?.today ?? todayString();
  const shown = (next: WeekPlan) => {
    queryClient.setQueryData(['week-plan', next.week_start, todayString()], next);
    return refreshPlan(queryClient);
  };
  const onError = (error: unknown) => {
    notice.error(error);
    void refreshPlan(queryClient);
  };
  const accept = useMutation({
    mutationFn: () => api.post<WeekPlan>('/v1/week-plan/accept', { today }),
    onSuccess: (next) => {
      notice.show(
        week?.is_accepted ? t('Rest of the week planned again') : t('Your week is planned'),
      );
      return shown(next);
    },
    onError,
  });
  const undo = useMutation({
    mutationFn: (back: (client: typeof api) => Promise<unknown>) => back(api),
    onSuccess: () => refreshPlan(queryClient),
    onError,
  });
  const change = useMutation({
    mutationFn: (input: Exclude<WeekChange, { type: 'rest_days' }>) =>
      postChange(api, today, input),
    onSuccess: (next, input) => {
      const back = week ? undoOf(week, input) : null;
      const action = back ? { label: t('Undo'), onClick: () => undo.mutate(back) } : undefined;
      notice.show(CHANGE_NOTICE[input.type], 'success', action);
      return shown(next);
    },
    onError,
  });
  return { accept, change, isBusy: accept.isPending || change.isPending || undo.isPending };
}

export type WeekPlanActions = ReturnType<typeof useWeekPlanActions>;
