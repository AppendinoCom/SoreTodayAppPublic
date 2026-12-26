import type { PlanLoad } from '../engine/loads/plan-loads.js';
import type { JsonRecord } from '../engine/plan/program-day.js';
import type { UserTransaction } from './user-scope.js';

/**
 * What the planned percentages of plans come to for the lifter now, plan by plan, each given by
 * its slots. Null for a plan without percentages, which then costs no query.
 */
export type PlanLoadsReader = (
  trx: UserTransaction,
  plans: readonly (readonly JsonRecord[])[],
) => Promise<(PlanLoad[] | null)[]>;
