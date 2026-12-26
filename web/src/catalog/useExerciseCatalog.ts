import { useQuery } from '@tanstack/react-query';
import { useMemo } from 'react';
import type { CatalogExercise } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { exerciseNameIn } from './exerciseName';

interface CatalogResponse {
  exercises: CatalogExercise[];
}

const NONE: CatalogExercise[] = [];

/**
 * Every exercise the lifter can pick: their own over the bundled library. Cached for the whole
 * session; the catalog changes only when the lifter edits an exercise in the app.
 */
export function useExerciseCatalog() {
  const { api } = useAuth();
  const query = useQuery({
    queryKey: ['exercise-catalog'],
    queryFn: () => api.get<CatalogResponse>('/v1/exercises/catalog'),
    staleTime: 10 * 60_000,
  });
  const exercises = query.data?.exercises ?? NONE;
  const byId = useMemo(
    () => new Map(exercises.map((exercise) => [exercise.id, exercise])),
    [exercises],
  );
  return {
    exercises,
    byId,
    nameOf: (id: string): string => exerciseNameIn(byId, id, query.isPending),
    isLoading: query.isPending,
    isError: query.isError,
  };
}
