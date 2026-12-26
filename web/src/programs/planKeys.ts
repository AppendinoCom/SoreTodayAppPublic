import type { QueryClient } from '@tanstack/react-query';

/** What shows the plan of the week, wherever it was changed. */
const SHOWS_PLAN = [
  ['week-plan'],
  ['planned-sessions'],
  ['routine-week'],
  ['plan-today'],
  ['cardio', 'week'],
  ['readiness-today'],
  ['sync-overview'],
];

export const refreshPlan = (queryClient: QueryClient): Promise<unknown> =>
  Promise.all(SHOWS_PLAN.map((queryKey) => queryClient.invalidateQueries({ queryKey })));
