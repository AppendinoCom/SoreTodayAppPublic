import type { QueryClient } from '@tanstack/react-query';

/** What a plan brought into the account can hold: programs, routines, folders and own exercises. */
const BROUGHT_IN = ['exercise-catalog', 'programs', 'routines', 'routine-folders'] as const;

/** Reads again what an import may have changed; the exercises first, for the plans to name them. */
export async function refreshPlans(client: Pick<QueryClient, 'invalidateQueries'>): Promise<void> {
  for (const key of BROUGHT_IN) await client.invalidateQueries({ queryKey: [key] });
}
