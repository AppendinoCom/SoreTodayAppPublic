import { keepPreviousData, useQueries, useQuery } from '@tanstack/react-query';
import { useCallback } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import type { ApiClient } from '../../api/client';
import type { CatalogPlan } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import {
  bestFirst,
  criteriaOf,
  filterOf,
  queryOf,
  searchOf,
  without,
  type Loosening,
  type PlanFilter,
} from './planFilter';

const plansQuery = (api: ApiClient, filter: PlanFilter) => ({
  queryKey: ['catalog-plans', queryOf(filter)],
  queryFn: () => api.get<{ plans: CatalogPlan[] }>('/v1/catalog/plans', queryOf(filter)),
  staleTime: 60_000,
});

/** The filter of the page's address and the way to change it: a step back is one change back. */
export function usePlanFilter() {
  const [params] = useSearchParams();
  const navigate = useNavigate();
  const setFilter = useCallback(
    (filter: PlanFilter, options?: { replace: boolean }) =>
      void navigate({ search: searchOf(filter) }, options),
    [navigate],
  );
  return { filter: filterOf(params), setFilter };
}

/** The plans that fit, from the server; the ones before stay on the page while it is asked again. */
export function useReadyPlans(filter: PlanFilter) {
  const { api } = useAuth();
  return useQuery({ ...plansQuery(api, filter), placeholderData: keepPreviousData });
}

/** What to leave out of a filter nothing fits: the same question asked without each part of it. */
export function useLoosenings(filter: PlanFilter): { isPending: boolean; found: Loosening[] } {
  const { api } = useAuth();
  const criteria = criteriaOf(filter);
  return useQueries({
    queries: criteria.map((criterion) => plansQuery(api, without(filter, criterion))),
    combine: (results) => ({
      isPending: results.some((result) => result.isPending),
      found: bestFirst(
        criteria.map((criterion, index) => ({
          criterion,
          count: results[index]?.data?.plans.length ?? 0,
        })),
      ),
    }),
  });
}
