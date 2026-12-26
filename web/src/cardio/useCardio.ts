import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { useState } from 'react';
import type { ApiClient } from '../api/client';
import { useAuth } from '../auth/AuthProvider';
import { blocksShown } from './blocks';
import type {
  CardioBlock,
  CardioCatalogue,
  CardioRequest,
  CardioSession,
  CardioSettings,
  CardioTemplate,
  CardioWeek,
  NewBlock,
} from './types';

/** The ways to do cardio and what a session can be built of; the same for everyone. */
export function useCardioCatalogue() {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['cardio-catalogue'],
    queryFn: () => api.get<CardioCatalogue>('/v1/cardio/catalogue'),
    staleTime: Infinity,
  });
}

export const cardioSettingsKey = ['cardio', 'settings'] as const;

export function useCardioSettings() {
  const { api } = useAuth();
  return useQuery({
    queryKey: cardioSettingsKey,
    queryFn: () => api.get<CardioSettings>('/v1/cardio/settings'),
  });
}

/** The cardio of the week `day` is in: the target, what is done, planned and left. */
export function useCardioWeek(day: string, enabled = true) {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['cardio', 'week', day],
    queryFn: () => api.get<CardioWeek>('/v1/cardio/week', { day }),
    enabled,
  });
}

/** The question what the API makes of a session; the same one is asked only once. */
export const sessionQuery = (
  api: Pick<ApiClient, 'post'> | null,
  request: CardioRequest | null,
) => ({
  queryKey: ['cardio-session', request] as const,
  queryFn: () => api!.post<CardioSession>('/v1/cardio/session', request),
  staleTime: Infinity,
});

/** What the API makes of a session: its blocks, parts, length and the sets a slot stores. */
export function useCardioSession(request: CardioRequest | null) {
  const { api } = useAuth();
  return useQuery({
    ...sessionQuery(api, request),
    enabled: request !== null,
    placeholderData: keepPreviousData,
  });
}

export interface SessionDraft {
  request: CardioRequest;
  blocks: readonly CardioBlock[];
  /** The API's answer; while `settled` is false it is still that of the change before. */
  session: CardioSession | undefined;
  settled: boolean;
  error: unknown;
  start: (request: CardioRequest) => void;
  fill: (template: CardioTemplate, minutes: number) => void;
  change: (blocks: readonly CardioBlock[]) => void;
  add: (block: NewBlock) => void;
  move: (from: number, to: number) => void;
}

/**
 * A session being built: every change shows at once and is worked out by the API. `onBuild` hears
 * of the changes made here, not of a session it starts from.
 */
export function useSessionDraft(
  first: CardioRequest,
  onBuild?: (request: CardioRequest) => void,
): SessionDraft {
  const [request, setRequest] = useState(first);
  const query = useCardioSession(request);
  const blocks = blocksShown(request, query.data);
  const settled = query.data !== undefined && !query.isPlaceholderData;
  const template = query.data?.template ?? request.template;
  const build = (next: CardioRequest) => {
    setRequest(next);
    onBuild?.(next);
  };
  const from = (blocksNow: readonly CardioBlock[], extra: CardioRequest = {}) =>
    build({ ...(template && { template }), blocks: [...blocksNow], ...extra });
  // A block being added or moved is not among the blocks yet; an edit made meanwhile keeps it.
  const waiting: CardioRequest = settled ? {} : request;
  const { add, move } = waiting;
  return {
    request,
    blocks,
    session: query.data,
    settled,
    error: query.error,
    start: setRequest,
    fill: (picked, minutes) => build({ template: picked, minutes }),
    change: (next) => from(next, { ...(add && { add }), ...(move && { move }) }),
    add: (block) => from(blocks, { add: block }),
    move: (at, to) => from(blocks, { move: { from: at, to } }),
  };
}
