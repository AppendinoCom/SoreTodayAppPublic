import type { Workout } from '../../api/types';
import { isCardioOnly } from '../../cardio/activityOf';
import { useActivityFor } from '../../cardio/useActivityFor';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { useWorkoutTitles } from '../../history/useWorkoutTitles';
import { useUnits } from '../../stats/useStats';
import type { DoneContext } from './dayDone';

/** What today's workouts are named and measured by. */
export function useDoneContext(workouts: readonly Workout[]): DoneContext {
  const { title } = useWorkoutTitles(workouts);
  const units = useUnits();
  const activityFor = useActivityFor(useExerciseCatalog());
  return {
    ...{ titleOf: title, units },
    isCardio: (workout) => isCardioOnly(workout, activityFor),
  };
}
