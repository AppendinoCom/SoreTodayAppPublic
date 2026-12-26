import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useMemo } from 'react';
import type { EasedPlan, ReadinessToday, SlotDocument } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { todayString } from '../lib/format';
import { settingsQueryKey, usePreferences } from '../prefs/PreferencesProvider';
import { refreshPlan } from '../programs/planKeys';
import { useNotice } from '../ui/Notice';
import type { Choice } from './offerText';

export interface ReadinessAsk {
  /** Before a Smart workout: the lifting offer, even with no lifting planned. */
  smart?: boolean;
}

const URL = '/v1/wellness/readiness';

/** What today's Readiness asks of the plan: only the lifter's own, and only while it may ask. */
export function useReadinessToday({ smart = false }: ReadinessAsk = {}) {
  const { api, activeClient } = useAuth();
  const { prefs } = usePreferences();
  const today = todayString();
  return useQuery({
    queryKey: ['readiness-today', today, smart],
    queryFn: () => api.get<ReadinessToday>(URL, { today, ...(smart && { smart: 'true' }) }),
    staleTime: 30_000,
    enabled:
      activeClient === null && prefs.wellnessActive && prefs.scores && prefs.readinessAdjusts,
  });
}

/**
 * The exercises of a workout that is about to start, as today's Readiness makes them, by slot id;
 * undefined when they stay as planned.
 */
export function useEasedSlots(slots: readonly SlotDocument[]) {
  const { api } = useAuth();
  const { prefs } = usePreferences();
  const day = useReadinessToday().data;
  const isEasing = day?.answer
    ? day.answer.choice === 'lighter'
    : day !== undefined && prefs.readinessApplies === 'auto';
  const eased = useQuery({
    queryKey: ['readiness-today', 'eased', slots],
    queryFn: () => api.post<EasedPlan>(`${URL}/eased`, { slots }),
    staleTime: 30_000,
    enabled: isEasing && slots.length > 0,
  });
  const now = isEasing ? eased.data?.slots : null;
  return useMemo(() => (now ? new Map(now.map((slot) => [slot.id, slot])) : undefined), [now]);
}

/** What shows an answer: the plan of the day with it, and the workouts made for the day. */
const SHOWS_ANSWER = [
  ['readiness-today'],
  ['wellness'],
  ['smart-workout'],
  ['cardio-today'],
  settingsQueryKey,
];

/** Answers what is asked; null takes the answer back. */
export function useAnswerReadiness({ smart = false }: ReadinessAsk = {}) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (choice: Choice | null) =>
      api.put<ReadinessToday>(`${URL}/answer`, { choice, today: todayString(), smart }),
    onError: (error) => notice.error(error),
    onSettled: () =>
      Promise.all([
        ...SHOWS_ANSWER.map((queryKey) => queryClient.invalidateQueries({ queryKey })),
        refreshPlan(queryClient),
      ]),
  });
}
