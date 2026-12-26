import { useMutation, useQueryClient } from '@tanstack/react-query';
import type { PlanImportResult } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { useNotice } from '../ui/Notice';
import type { PlanImport } from './planFile';
import { refreshPlans } from './refreshPlans';
import { t } from '../text/text';

/** "Program imported", "2 routines imported": what came in, in the app's words. */
export function importedText(result: PlanImportResult): string {
  if (result.programs > 0)
    return t(
      '{programs, plural, =1{Program imported} one{{programs} program imported} other{{programs} programs imported}}',
      {
        programs: result.programs,
      },
    );
  return t(
    '{routines, plural, =1{Routine imported} one{{routines} routine imported} other{{routines} routines imported}}',
    {
      routines: result.routines,
    },
  );
}

/** Takes a plan file, an older JSON of the editor or a v2 program into the account. */
export function usePlanImport(onImported: (result: PlanImportResult) => void) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (source: PlanImport) => api.post<PlanImportResult>('/v1/plan-imports', source),
    onSuccess: async (result) => {
      notice.show(importedText(result));
      await refreshPlans(queryClient);
      onImported(result);
    },
    onError: (error) => notice.error(error),
  });
}
