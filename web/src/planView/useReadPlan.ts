import { useCallback } from 'react';
import type { CatalogPlanDay } from '../api/types';
import { useExerciseCatalog } from '../catalog/useExerciseCatalog';
import { useEffortShown } from '../prefs/EffortShown';
import { usePreferences } from '../prefs/PreferencesProvider';
import { exercisePath } from '../stats/opens';
import { daysOf, type PlanDayView, type ReadPlan } from './planDay';

/** Days of the lifter's own plan as a page shows them, their exercises by the lifter's names. */
export function useReadPlan(
  days: readonly CatalogPlanDay[],
  { techniques, loads }: Pick<ReadPlan, 'techniques' | 'loads'>,
) {
  const { exercises, byId, isLoading } = useExerciseCatalog();
  const { weightUnit: unit } = usePreferences().prefs;
  const effort = useEffortShown();
  const plan = { week: { days: [...days] }, exercises, techniques, loads, unit };
  return {
    days: daysOf(plan, effort) satisfies PlanDayView[],
    effort,
    isLoading,
    exerciseTo: useCallback((id: string) => (byId.has(id) ? exercisePath(id) : null), [byId]),
  };
}
