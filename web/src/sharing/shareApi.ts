import { withShownNames } from '../catalog/shownExercises';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { ApiProblem } from '../api/client';
import { problemText } from '../api/problemText';
import type { PlanImportResult, PublicShare, PublicShareSummary, Share } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { config } from '../config';
import { refreshPlans } from '../planFiles/refreshPlans';
import { t } from '../text/text';

/** What a share is made of; exactly one is set. */
export type ShareSource =
  { program_id: string } | { routine_ids: string[] } | { folder_id: string };

export const shareKeys = {
  mine: ['shares'] as const,
  public: (slug: string) => ['public-share', slug] as const,
  library: (q: string) => ['public-library', q] as const,
};

/** Whether `share` was made of `source` (the dialog finds an existing link this way). */
export function sharesSource(share: Share, source: ShareSource): boolean {
  if ('program_id' in source) return share.source.program_id === source.program_id;
  if ('folder_id' in source) return share.source.folder_id === source.folder_id;
  const ids = [...share.source.routine_ids].sort().join('\n');
  return ids === [...source.routine_ids].sort().join('\n');
}

export function useMyShares(enabled = true) {
  const { api } = useAuth();
  return useQuery({
    queryKey: shareKeys.mine,
    queryFn: () => api.get<{ shares: Share[] }>('/v1/shares'),
    enabled,
  });
}

export interface NewShareInput {
  source: ShareSource;
  name?: string | undefined;
  author_name?: string | null | undefined;
  listed: boolean;
}

/** Create, change, refresh and revoke the lifter's links; each keeps the list fresh. */
export function useShareMutations() {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const settle = () => queryClient.invalidateQueries({ queryKey: shareKeys.mine });
  return {
    create: useMutation({
      mutationFn: (input: NewShareInput) => api.post<Share>('/v1/shares', input),
      onSuccess: settle,
    }),
    change: useMutation({
      mutationFn: ({
        id,
        ...change
      }: {
        id: string;
        name?: string;
        author_name?: string | null;
        listed?: boolean;
      }) => api.patch<Share>(`/v1/shares/${id}`, change),
      onSuccess: settle,
    }),
    refresh: useMutation({
      mutationFn: (id: string) => api.post<Share>(`/v1/shares/${id}/refresh`, {}),
      onSuccess: settle,
    }),
    revoke: useMutation({
      mutationFn: (id: string) => api.delete(`/v1/shares/${id}`),
      onSuccess: settle,
    }),
  };
}

/** Reads a public endpoint without a token: the pages work for anyone. */
async function publicGet<T>(path: string): Promise<T> {
  const response = await fetch(`${config.apiBaseUrl}${path}`, {
    headers: { Accept: 'application/json' },
  });
  if (!response.ok) {
    let body: { code?: string; title?: string } = {};
    try {
      body = (await response.json()) as typeof body;
    } catch {
      // Not a problem document.
    }
    throw new ApiProblem(
      body.title === undefined
        ? t('The server answered {status}', { status: response.status })
        : problemText(body.title),
      response.status,
      body.code ?? 'http_error',
    );
  }
  return withShownNames(path, (await response.json()) as T);
}

export function usePublicShare(slug: string) {
  return useQuery({
    queryKey: shareKeys.public(slug),
    queryFn: () => publicGet<PublicShare>(`/v1/public/shares/${encodeURIComponent(slug)}`),
  });
}

export interface LibraryPage {
  shares: PublicShareSummary[];
  next_cursor: string | null;
}

export function fetchLibraryPage(q: string, cursor: string | null): Promise<LibraryPage> {
  const params = new URLSearchParams({ limit: '20' });
  if (q.trim()) params.set('q', q.trim());
  if (cursor) params.set('cursor', cursor);
  return publicGet<LibraryPage>(`/v1/public/shares?${params.toString()}`);
}

/** Copies a share into the signed-in account (or the managed client's). */
export function useAddShare() {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (slug: string) => api.post<PlanImportResult>('/v1/plan-imports', { share: slug }),
    onSuccess: () => refreshPlans(queryClient),
  });
}

/** A plan to share: what it is made of and what it is called. */
export interface ShareTarget {
  source: ShareSource;
  name: string;
}
