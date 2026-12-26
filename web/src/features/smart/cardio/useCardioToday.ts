import { keepPreviousData, useQuery } from '@tanstack/react-query';
import type { CardioToday } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import type { ActivityId } from '../../../cardio/types';
import { useGymNow } from '../../../gyms/useGyms';
import { todayString } from '../../../lib/format';

/** Whether cardio is still needed today and the session for it, at the gym trained at now. */
export function useCardioToday(activity: ActivityId | null) {
  const { api } = useAuth();
  const gym = useGymNow();
  const today = todayString();
  return useQuery({
    queryKey: ['cardio-today', today, activity, gym.data?.gym?.id ?? null],
    queryFn: () =>
      api.get<CardioToday>('/v1/smart-workout/cardio', { today, ...(activity && { activity }) }),
    enabled: !gym.isPending,
    placeholderData: keepPreviousData,
  });
}
