import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import type { DayNote } from '../api/types';
import { useAuth } from '../auth/AuthProvider';

export const dayNotesKey = ['day-notes'] as const;

/**
 * The coach's notes for the days between `from` and `to`: the client's own, or the managed
 * client's while a coach acts for them.
 */
export function useDayNotes(from: string, to: string, enabled = true) {
  const { api, activeClient } = useAuth();
  return useQuery({
    queryKey: [...dayNotesKey, activeClient?.userId ?? 'own', from, to],
    queryFn: () => api.get<{ notes: DayNote[] }>('/v1/day-notes', { from, to }),
    enabled,
    staleTime: 15_000,
  });
}

/** The client marks a note read; the coach sees when. */
export function useMarkNoteRead() {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => api.post<DayNote>(`/v1/day-notes/${encodeURIComponent(id)}/read`),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: dayNotesKey }),
  });
}
