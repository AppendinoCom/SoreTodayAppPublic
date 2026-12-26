import { useQueryClient } from '@tanstack/react-query';
import { useCallback } from 'react';
import { RUNNING_KEY } from '../liveStores';

const SHOWS_TRAINING = [
  RUNNING_KEY,
  ...[
    ['workouts'],
    ['workout'],
    ['plan-today'],
    ['run-days'],
    ['programs'],
    ['planned-sessions'],
    ['week-plan'],
    ['routine-week'],
    ['smart-workout'],
    ['adapted-day'],
    ['cardio-today'],
    ['readiness-today'],
  ],
];

/** Reads again what the pages show of the log and the plan once a workout began or ended. */
export function useTrainingChanged(): () => void {
  const queryClient = useQueryClient();
  return useCallback(() => {
    for (const queryKey of SHOWS_TRAINING) void queryClient.invalidateQueries({ queryKey });
  }, [queryClient]);
}
