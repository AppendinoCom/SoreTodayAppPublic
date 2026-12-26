import type { PlanLoadsReader } from '../../db/plan-loads.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import type { DecodedRow } from '../../model/decode.js';
import { flat, withPlanLoads, type RoutineResource } from '../../model/resources.js';
import type { RoutinesRepository } from './routines.repository.js';

export interface RoutinesService {
  list(userId: string): Promise<RoutineResource[]>;
  get(userId: string, id: string): Promise<RoutineResource | null>;
}

/** What it takes to answer with a routine. */
export interface RoutineReading {
  repository: Pick<RoutinesRepository, 'lastTrained'>;
  planLoads: PlanLoadsReader;
}

/**
 * Routines as the read and write endpoints answer them: their percentages with weights and when
 * each was last trained.
 */
export async function routineResourcesOf(
  { repository, planLoads }: RoutineReading,
  trx: UserTransaction,
  rows: readonly DecodedRow<'routines'>[],
): Promise<RoutineResource[]> {
  const loads = await planLoads(
    trx,
    rows.map((row) => row.data.document.slots ?? []),
  );
  const trained = await repository.lastTrained(
    trx,
    rows.map((row) => row.id),
  );
  return rows.map((row, index) => ({
    ...flat(row),
    ...withPlanLoads(loads[index]),
    last_trained_at: trained.get(row.id) ?? null,
  }));
}

export function createRoutinesService(
  scope: UserScope,
  repository: RoutinesRepository,
  planLoads: PlanLoadsReader,
): RoutinesService {
  const reading = { repository, planLoads };
  return {
    list: (userId) =>
      scope(userId, async (trx) => routineResourcesOf(reading, trx, await repository.list(trx))),
    get: (userId, id) =>
      scope(userId, async (trx) => {
        const row = await repository.get(trx, id);
        return row === null ? null : (await routineResourcesOf(reading, trx, [row]))[0]!;
      }),
  };
}
