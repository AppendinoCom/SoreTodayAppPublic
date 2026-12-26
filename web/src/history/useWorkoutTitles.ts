import { useMemo } from 'react';
import type { Workout } from '../api/types';
import { planUnitOf } from '../editor/planUnit';
import { useProgramDocuments } from '../programs/useProgramDocuments';
import { easyWeekOf, workoutPosition, workoutTitle } from './workoutTitle';

type Titled = Pick<Workout, 'program_id' | 'week_number' | 'day_id' | 'name'>;

/**
 * The programs behind the given workouts, and functions that name a workout as the app does and
 * say where in its program it was.
 */
export function useWorkoutTitles(workouts: readonly Titled[] | undefined) {
  const ids = useMemo(() => (workouts ?? []).map(({ program_id: id }) => id), [workouts]);
  const programs = useProgramDocuments(ids);
  const programOf = (id: string | null | undefined) => (id ? programs.get(id) : undefined);
  return {
    title: (workout: Titled) => workoutTitle(programs, workout),
    programName: (id: string | null | undefined) => programOf(id)?.name ?? null,
    easyWeek: (workout: Pick<Workout, 'program_id' | 'week_number'>) =>
      easyWeekOf(programs, workout),
    position: (workout: Pick<Workout, 'program_id' | 'cycle' | 'week_number'>) =>
      workoutPosition(workout, planUnitOf(programOf(workout.program_id))),
  };
}
