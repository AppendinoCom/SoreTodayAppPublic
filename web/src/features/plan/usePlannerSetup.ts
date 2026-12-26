import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '../../auth/AuthProvider';
import { settingsQueryKey } from '../../prefs/PreferencesProvider';
import { useNotice } from '../../ui/Notice';
import { refreshPlan } from '../../programs/planKeys';
import type { SetupAnswers } from './PlannerSetup';

/** Keeps what the planner asks where the app keeps it: the training profile and `weekPlanner`. */
export function useSavePlannerSetup(onDone: () => void) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: async ({ profile, minRestDays }: SetupAnswers) => {
      if (profile) await api.patch('/v1/training-profile', profile);
      await api.patch('/v1/settings', { changes: { weekPlanner: { minRestDays } } });
    },
    onSuccess: async () => {
      onDone();
      await Promise.all([
        refreshPlan(queryClient),
        ...[settingsQueryKey, ['training-profile'], ['cardio']].map((queryKey) =>
          queryClient.invalidateQueries({ queryKey }),
        ),
      ]);
    },
    onError: (error) => notice.error(error),
  });
}
