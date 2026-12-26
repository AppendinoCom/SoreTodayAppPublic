import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import type { CatalogPlanAdded, CatalogPlanDetail, ProgramSummary } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useNotice } from '../../ui/Notice';

const planPath = (id: string): string => `/v1/catalog/plans/${encodeURIComponent(id)}`;

/** One plan with the days of a week; the week before stays on the page while the next one loads. */
export function useCatalogPlan(id: string, week: number) {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['catalog-plan', id, week],
    queryFn: () => api.get<CatalogPlanDetail>(planPath(id), { week }),
    placeholderData: (old, before) => (before?.queryKey[1] === id ? old : undefined),
    staleTime: 60_000,
  });
}

/** The program the lifter follows now; null for none, undefined while it is not known. */
export function useFollowedProgram(): ProgramSummary | null | undefined {
  const { api } = useAuth();
  const programs = useQuery({
    queryKey: ['programs'],
    queryFn: () => api.get<{ programs: ProgramSummary[] }>('/v1/programs'),
  });
  return programs.data && (programs.data.programs.find((each) => each.run?.is_active) ?? null);
}

/** What was added last on the page. */
export interface Added {
  result: CatalogPlanAdded;
  /** The one routine of a folder it was; null for the whole plan. */
  routineId: string | null;
}

const CHANGED = [
  ...['catalog-plans', 'catalog-plan', 'programs', 'routines', 'routine-folders'],
  ...['exercise-catalog', 'plan-today', 'sync-overview'],
];

/** Adds the plan, or one routine of a folder, to the account the page is about. */
export function useAddPlan(id: string) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const add = useMutation({
    mutationFn: async (routineId: string | null): Promise<Added> => ({
      result: await api.post<CatalogPlanAdded>(
        `${planPath(id)}/add`,
        routineId === null ? {} : { routine: routineId },
      ),
      routineId,
    }),
    onSuccess: () =>
      Promise.all(CHANGED.map((key) => queryClient.invalidateQueries({ queryKey: [key] }))),
    onError: (error) => notice.error(error),
  });
  return {
    added: add.data ?? null,
    /** The id of the routine being added, or `plan` for all of it. */
    adding: add.isPending ? (add.variables ?? 'plan') : null,
    addPlan: () => add.mutate(null),
    addRoutine: (routineId: string) => add.mutate(routineId),
  };
}
