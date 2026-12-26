import { useQuery } from '@tanstack/react-query';
import type { PlanCheck } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import type { ProgramDocument, RoutineDocument } from '../editor/model';
import { useSettled } from '../lib/useSettled';
import { t } from '../text/text';

/** The app's plan check: the server grades the plan and words what it finds, the web shows it. */

/** `summary` leaves the numbers of each week out: all a page needs that only says how it went. */
export type Detail = 'full' | 'summary';

export type CheckedPlan =
  | { kind: 'program' | 'routine'; id: string }
  /** The routines of the standing week. */
  | { kind: 'week' }
  /** The program followed, else the standing week. */
  | { kind: 'current' };

const pathOf = (plan: CheckedPlan): string => {
  switch (plan.kind) {
    case 'program':
      return `/v1/programs/${encodeURIComponent(plan.id)}/check`;
    case 'routine':
      return `/v1/routines/${encodeURIComponent(plan.id)}/check`;
    case 'week':
      return '/v1/routine-week/check';
    case 'current':
      return '/v1/plan-check';
  }
};

/** A coach has no plan check of a client's plan, as in the app. */
export const useHasPlanCheck = (): boolean => useAuth().activeClient === null;

/** The check of a plan as it is saved; null for a lifter who follows none. */
export function useSavedCheck(plan: CheckedPlan, detail: Detail = 'summary') {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['plan-check', plan, detail],
    queryFn: async (): Promise<PlanCheck | null> => {
      if (plan.kind !== 'current') return api.get<PlanCheck>(pathOf(plan), { detail });
      return (await api.get<{ check: PlanCheck | null }>(pathOf(plan), { detail })).check;
    },
    enabled: useHasPlanCheck(),
    // The plan or the goal may have changed on the page before.
    staleTime: 0,
  });
}

export type PlanDraft = { program: ProgramDocument } | { routine: RoutineDocument };

/** A plan has a name once it is saved; a check has no use for one. */
const named = (draft: PlanDraft): PlanDraft =>
  'program' in draft
    ? { program: { ...draft.program, name: draft.program.name.trim() || t('Program') } }
    : { routine: { ...draft.routine, name: draft.routine.name.trim() || t('Routine') } };

/** The check of a plan as an editor has it, saved or not; the last one stays while it changes. */
export function useDraftCheck(draft: PlanDraft, detail: Detail) {
  const { api } = useAuth();
  const document = useSettled('program' in draft ? draft.program : draft.routine);
  const kind = 'program' in draft ? 'program' : 'routine';
  return useQuery({
    queryKey: ['plan-check', 'draft', detail, kind, document],
    queryFn: () => {
      const settled = { [kind]: document } as unknown as PlanDraft;
      return api.post<PlanCheck>(`/v1/plan-check?detail=${detail}`, named(settled));
    },
    enabled: useHasPlanCheck(),
    // Not the check without its weeks for the one with them.
    placeholderData: (old, before) => (before?.queryKey[2] === detail ? old : undefined),
    gcTime: 60_000,
  });
}
