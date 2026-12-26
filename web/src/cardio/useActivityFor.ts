import { useCallback } from 'react';
import type { useExerciseCatalog } from '../catalog/useExerciseCatalog';
import { activityOf, type ActivityFor } from './activityOf';
import { useCardioCatalogue } from './useCardio';

/** Tells cardio from lifting among the exercises of a workout. */
export function useActivityFor({
  byId,
}: Pick<ReturnType<typeof useExerciseCatalog>, 'byId'>): ActivityFor {
  const catalogue = useCardioCatalogue();
  const activities = catalogue.data?.activities;
  return useCallback(
    (row) => activityOf(row, activities ?? [], byId.get(row.exercise_id)?.input_mode),
    [activities, byId],
  );
}
