import { useQuery } from '@tanstack/react-query';
import type {
  ActiveCoach,
  CoachInvite,
  CoachNotificationList,
  CoachProfile,
  CoachRelationship,
} from '../api/types';
import { useAuth } from '../auth/AuthProvider';

export const coachingKeys = {
  profile: ['coach-profile'] as const,
  relationships: ['coach-relationships'] as const,
  invites: ['coach-invites'] as const,
  notifications: ['coach-notifications'] as const,
};

export function useCoachProfile() {
  const { api } = useAuth();
  return useQuery({
    queryKey: coachingKeys.profile,
    queryFn: () => api.get<CoachProfile>('/v1/coach/profile'),
    staleTime: 15_000,
  });
}

export function useCoachRelationships() {
  const { api } = useAuth();
  return useQuery({
    queryKey: coachingKeys.relationships,
    queryFn: () => api.get<{ relationships: CoachRelationship[] }>('/v1/coach/relationships'),
    staleTime: 15_000,
  });
}

export function useCoachInvites() {
  const { api } = useAuth();
  return useQuery({
    queryKey: coachingKeys.invites,
    queryFn: () => api.get<{ invites: CoachInvite[] }>('/v1/coach/invites'),
    staleTime: 15_000,
  });
}

export function useCoachNotifications() {
  const { api } = useAuth();
  return useQuery({
    queryKey: coachingKeys.notifications,
    queryFn: () => api.get<CoachNotificationList>('/v1/coach/notifications', { limit: 40 }),
    refetchInterval: 30_000,
    staleTime: 15_000,
  });
}

/**
 * Whether the signed-in lifter is managed by a coach. While a coach is viewing a client's
 * account, this is false: the coach is the one who may edit that client's plan.
 */
export function useManagedByCoach(): {
  managed: boolean;
  loading: boolean;
  coach: ActiveCoach | null;
} {
  const { activeClient } = useAuth();
  const profile = useCoachProfile();
  const coach = profile.data?.coach ?? null;
  return {
    managed: activeClient === null && coach !== null,
    loading: profile.isPending,
    coach,
  };
}
