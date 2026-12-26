import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import type { PlannedSession, Routine } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { addDays, startOfWeek, todayString } from '../../lib/format';
import { useNotice } from '../../ui/Notice';
import { refreshPlan } from '../../programs/planKeys';
import {
  markPlanItem,
  removePlanItem,
  savePlanItem,
  type MarkedItem,
  type PlanSave,
} from './planSave';
import { postChange } from './weekChange';
import { t } from '../../text/text';

/** The items of the week `day` is in, series laid out. */
export function useWeekSessions(day: string) {
  const { api } = useAuth();
  const from = startOfWeek(day);
  const to = addDays(from, 6);
  return useQuery({
    queryKey: ['planned-sessions', from, to],
    queryFn: () => api.get<{ sessions: PlannedSession[] }>('/v1/planned-sessions', { from, to }),
  });
}

export function useRoutines() {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['routines'],
    queryFn: () => api.get<{ routines: Routine[] }>('/v1/routines'),
  });
}

/** Saving, marking and removing an item; `onDone` runs once the server has it. */
export function usePlanItemActions(onDone: () => void) {
  const { api, activeClient } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  /**
   * An accepted week keeps a rest day wherever nothing is planned: one planned over goes, one left
   * empty comes. The planner is the lifter's own; a coach plans the week by hand.
   */
  const settle = async (days: readonly string[]) => {
    const today = todayString();
    const isHere = (day: string) => day >= today && startOfWeek(day) === startOfWeek(today);
    if (activeClient === null && days.some(isHere))
      await postChange(api, today, { type: 'rest_days' });
  };
  const options = <T>(words: (input: T) => string) => ({
    onSuccess: async (_done: unknown, input: T) => {
      notice.show(words(input));
      onDone();
      await refreshPlan(queryClient);
    },
    onError: (error: unknown) => notice.error(error),
  });
  return {
    save: useMutation({
      mutationFn: async (input: PlanSave) => {
        await savePlanItem(api, input);
        await settle([input.form.day, input.existing?.day ?? input.form.day]);
      },
      ...options<PlanSave>(({ existing }) =>
        existing ? t('Plan changed') : t('Added to the plan'),
      ),
    }),
    mark: useMutation({
      mutationFn: (input: { item: MarkedItem; done?: boolean; skipped?: boolean }) => {
        const { item, ...mark } = input;
        return markPlanItem(api, item, mark);
      },
      ...options<{ done?: boolean; skipped?: boolean }>(({ done, skipped }) =>
        done ? t('Marked as done') : skipped ? t('Skipped') : t('Back in the plan'),
      ),
    }),
    remove: useMutation({
      mutationFn: async (input: { item: MarkedItem; following: boolean }) => {
        await removePlanItem(api, input.item, input.following);
        await settle([input.item.day]);
      },
      ...options(() => t('Removed from the plan')),
    }),
  };
}
