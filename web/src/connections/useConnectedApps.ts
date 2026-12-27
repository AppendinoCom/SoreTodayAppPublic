import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import type { ConnectedApp } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { useNotice } from '../ui/Notice';

export const CONNECTED_APPS_KEY = ['connected-apps'];

/** The apps the person let into the account by signing in. */
export function useConnectedApps() {
  const { api } = useAuth();
  return useQuery({
    queryKey: CONNECTED_APPS_KEY,
    // Someone who has just signed an assistant in comes back to the page that lists them.
    refetchOnWindowFocus: true,
    queryFn: () => api.own().get<{ connections: ConnectedApp[] }>('/v1/oauth/connections'),
  });
}

/** Puts one of them out again. */
export function useDisconnectApp(onDone: () => void) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (id: string) => api.own().delete(`/v1/oauth/connections/${id}`),
    onSuccess: async () => {
      onDone();
      await queryClient.invalidateQueries({ queryKey: CONNECTED_APPS_KEY });
    },
    onError: (error) => notice.error(error),
  });
}
