import { useMutation, useQueryClient } from '@tanstack/react-query';
import type { ProgramRunView } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { overviewKeys } from '../coaching/useCoachOverview';
import { useTrainingChanged } from '../live/start/useTrainingChanged';
import { useNotice } from '../ui/Notice';
import { t } from '../text/text';

export const OWN_RUNS_KEY = ['program-runs'] as const;

export interface RunStart {
  program_id: string;
  start_day?: string;
  restart?: boolean;
}

/** Reads the runs of `clientId` again, or the lifter's own with all that follows from them. */
function useRunRefresh(clientId: string | null) {
  const queryClient = useQueryClient();
  const trainingChanged = useTrainingChanged();
  return async () => {
    const keys =
      clientId === null
        ? [OWN_RUNS_KEY]
        : [overviewKeys.runs(clientId), overviewKeys.client(clientId), overviewKeys.overview];
    if (clientId === null) trainingChanged();
    await Promise.all(keys.map((queryKey) => queryClient.invalidateQueries({ queryKey })));
  };
}

/** What can be done to the runs of `clientId`, or of the lifter's own account without one. */
export function useRunWrites(clientId: string | null = null) {
  const { api } = useAuth();
  const notice = useNotice();
  const refresh = useRunRefresh(clientId);
  const scoped = clientId === null ? api : api.forClient(clientId);
  const path = (programId: string, end = '') =>
    `/v1/program-runs/${encodeURIComponent(programId)}${end}`;
  const options = (message: string) => ({
    onSuccess: async () => {
      notice.show(message);
      await refresh();
    },
    onError: (error: unknown) => notice.error(error),
  });
  return {
    start: useMutation({
      mutationFn: (input: RunStart) => scoped.post<ProgramRunView>('/v1/program-runs', input),
      ...options(t('Program started')),
    }),
    pause: useMutation({
      mutationFn: ({ programId, paused }: { programId: string; paused: boolean }) =>
        scoped.patch<ProgramRunView>(path(programId), { paused }),
      ...options(t('Program updated')),
    }),
    stop: useMutation({
      mutationFn: (programId: string) => scoped.delete(path(programId)),
      ...options(t('Program stopped')),
    }),
    nextCycle: useMutation({
      mutationFn: (programId: string) => scoped.post<ProgramRunView>(path(programId, '/cycles')),
      ...options(t('Started again from the first day')),
    }),
    restart: useMutation({
      mutationFn: ({ programId, cycle }: { programId: string; cycle: number }) =>
        scoped.post<ProgramRunView>(path(programId, '/restart'), { cycle }),
      ...options(t('Started over')),
    }),
  };
}

export type RunWrites = ReturnType<typeof useRunWrites>;
