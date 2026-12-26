import { useQuery } from '@tanstack/react-query';
import type {
  CoachClientCalendar,
  CoachClientNote,
  CoachClientSummary,
  CoachOverview,
  Program,
  ProgramRunView,
} from '../api/types';
import { useAuth } from '../auth/AuthProvider';

export const overviewKeys = {
  overview: ['coach-overview'] as const,
  client: (id: string) => ['coach-client', id] as const,
  calendar: (id: string, from: string, to: string) => ['coach-calendar', id, from, to] as const,
  notes: (id: string) => ['coach-client-notes', id] as const,
  runs: (id: string) => ['coach-client-runs', id] as const,
};

/** Every client with last workout, week, records and program, and the activity feed. */
export function useCoachOverview(enabled: boolean) {
  const { api } = useAuth();
  return useQuery({
    queryKey: overviewKeys.overview,
    queryFn: () => api.get<CoachOverview>('/v1/coach/overview'),
    enabled,
    staleTime: 30_000,
  });
}

export function useClientSummary(clientId: string) {
  const { api } = useAuth();
  return useQuery({
    queryKey: overviewKeys.client(clientId),
    queryFn: () => api.get<CoachClientSummary>(`/v1/coach/clients/${clientId}`),
  });
}

export function useClientCalendar(clientId: string, from: string, to: string) {
  const { api } = useAuth();
  return useQuery({
    queryKey: overviewKeys.calendar(clientId, from, to),
    queryFn: () =>
      api.get<CoachClientCalendar>(`/v1/coach/clients/${clientId}/calendar`, { from, to }),
  });
}

export function useClientNotes(clientId: string) {
  const { api } = useAuth();
  return useQuery({
    queryKey: overviewKeys.notes(clientId),
    queryFn: () => api.get<{ notes: CoachClientNote[] }>(`/v1/coach/clients/${clientId}/notes`),
  });
}

/** The client's programs and their runs, read as the coach acting for the client. */
export function useClientPrograms(clientId: string, enabled = true) {
  const { api } = useAuth();
  return useQuery({
    queryKey: overviewKeys.runs(clientId),
    enabled,
    queryFn: async () => {
      const scoped = api.forClient(clientId);
      const [programs, runs] = await Promise.all([
        scoped.get<{ programs: Program[] }>('/v1/programs'),
        scoped.get<{ runs: ProgramRunView[] }>('/v1/program-runs'),
      ]);
      return { programs: programs.programs, runs: runs.runs };
    },
  });
}
