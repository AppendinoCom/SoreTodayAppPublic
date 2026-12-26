import type { PlanFile } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { downloadJson } from '../lib/download';
import { useNotice } from '../ui/Notice';
import { planFileName } from './planFile';

/** What a plan file is made of; exactly one of them. */
export type PlanFileOf = { program: string } | { routines: readonly string[] } | { folder: string };

/** Downloads what is saved as a plan file of the app, with the own exercises it uses. */
export function usePlanExport(): (what: PlanFileOf) => Promise<void> {
  const { api } = useAuth();
  const notice = useNotice();
  return async (what) => {
    const query = 'routines' in what ? { routines: what.routines.join(',') } : what;
    try {
      const plan = await api.get<PlanFile>('/v1/plan-file', query);
      downloadJson(planFileName(plan.name ?? '', plan.kind, new Date()), plan);
    } catch (error) {
      notice.error(error);
    }
  };
}
