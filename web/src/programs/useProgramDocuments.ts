import { useQueries } from '@tanstack/react-query';
import type { Program } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import type { ProgramDocument } from '../editor/model';
import { planUnitOf, type PlanUnit } from '../editor/planUnit';

type Id = string | null | undefined;

/** The documents of the given programs by id, from the `['program', id]` the editor reads too. */
export function useProgramDocuments(ids: readonly Id[]): ReadonlyMap<string, ProgramDocument> {
  const { api } = useAuth();
  const each = [...new Set(ids.filter((id): id is string => !!id))];
  const results = useQueries({
    queries: each.map((id) => ({
      queryKey: ['program', id],
      queryFn: () => api.get<Program>(`/v1/programs/${encodeURIComponent(id)}`),
      staleTime: 5 * 60_000,
      retry: false,
    })),
  });
  const programs = new Map<string, ProgramDocument>();
  results.forEach((result, index) => {
    const document = result.data?.document;
    if (document) programs.set(each[index]!, document as unknown as ProgramDocument);
  });
  return programs;
}

/** What the weeks of the given programs are called, by id; weeks until a program is known. */
export function usePlanUnits(ids: readonly Id[]): (id: Id) => PlanUnit {
  const programs = useProgramDocuments(ids);
  return (id) => planUnitOf(id ? programs.get(id) : null);
}

export const usePlanUnit = (id: Id): PlanUnit => usePlanUnits([id])(id);
