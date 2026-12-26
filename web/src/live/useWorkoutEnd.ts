import { useMemo } from 'react';
import { useAuth } from '../auth/AuthProvider';
import { useLive } from './liveContext';

/** Finishing and discarding a workout. What is still unsent goes first, so nothing is lost. */
export function useWorkoutEnd() {
  const { api } = useAuth();
  const { stores, rest } = useLive();
  return useMemo(() => {
    const path = (id: string) => `/v1/workouts/${encodeURIComponent(id)}`;
    const ended = (id: string) => {
      rest.stopFor(id);
      stores.drop(id);
    };
    return {
      async finish(id: string): Promise<void> {
        rest.stopFor(id);
        await stores.of(id).outbox.drain();
        await api.post(`${path(id)}/finish`, {});
        ended(id);
      },
      async discard(id: string): Promise<void> {
        stores.of(id).outbox.abandon();
        await api.delete(path(id));
        ended(id);
      },
    };
  }, [api, rest, stores]);
}
