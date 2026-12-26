import { useQuery } from '@tanstack/react-query';
import type { LastTime, RunDays, Workout } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import type { PlanDayView } from '../planView/planDay';
import { loggedIn } from './dayLog';

export interface DayLog {
  /** The workout of the day; null before it is begun. */
  workout: Workout | null;
  lastTimes: ReadonlyMap<string, LastTime>;
}

/** What is logged in a day of the run, and the last time of the exercises that are not yet. */
export function useDayLog(run: RunDays | null, week: number, day: PlanDayView): DayLog {
  const { api } = useAuth();
  const days = run?.weeks.find(({ week_number }) => week_number === week)?.days ?? [];
  const id = days.find(({ day_id }) => day_id === day.id)?.workout_id ?? null;
  const workout = useQuery({
    queryKey: ['workout', id],
    queryFn: () => api.get<Workout>(`/v1/workouts/${encodeURIComponent(id ?? '')}`),
    enabled: id !== null,
  });
  const { data: logged } = workout;
  const ahead = day.rows.filter((row) => !logged || loggedIn(logged, row.id) === 0);
  const ids = [...new Set(ahead.map((row) => row.exercise.id))].join(',');
  const before = logged?.started_at;
  const last = useQuery({
    queryKey: ['workouts', 'last-time', ids, before],
    queryFn: () => api.get<{ exercises: LastTime[] }>('/v1/exercises/last-time', { ids, before }),
    // The day's own workout is not the last time: it waits for when that began.
    enabled: run !== null && ids !== '' && (id === null || before !== undefined),
  });
  return {
    workout: (id !== null && workout.data) || null,
    lastTimes: new Map(last.data?.exercises.map((each) => [each.exercise_id, each])),
  };
}
