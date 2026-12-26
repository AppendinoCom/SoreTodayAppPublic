import { useQuery } from '@tanstack/react-query';
import type { CollectionName, SyncOverview } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';

/** How many rows of each kind the server holds; null while it is asked or does not say. */
export function useStoredData(): ((collection: CollectionName) => number) | null {
  const { api } = useAuth();
  const { data } = useQuery({
    queryKey: ['sync-overview'],
    queryFn: () => api.get<SyncOverview>('/v1/sync/overview'),
  });
  if (!data) return null;
  const rows = new Map(data.collections.map((entry) => [entry.collection, entry.rows]));
  return (collection) => rows.get(collection) ?? 0;
}
