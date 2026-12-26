import type { CatalogExercise } from '../api/types';
import {
  ANY_EXERCISE,
  exerciseIndex,
  findExercises,
  type ExerciseFilter,
  type ExerciseIndex,
} from './exerciseIndex';

/** One index for each loaded catalogue, however many places search it. */
const indexes = new WeakMap<readonly CatalogExercise[], ExerciseIndex<CatalogExercise>>();

export function catalogIndex(exercises: readonly CatalogExercise[]) {
  const known = indexes.get(exercises);
  if (known) return known;
  const index = exerciseIndex(exercises);
  indexes.set(exercises, index);
  return index;
}

/** Local search over the loaded exercise catalog (their own over the library). */
export const searchCatalog = (
  exercises: readonly CatalogExercise[],
  query: string,
  limit = 30,
  filter: Partial<ExerciseFilter> = {},
): CatalogExercise[] =>
  findExercises(catalogIndex(exercises), { ...ANY_EXERCISE, ...filter, query }).slice(0, limit);
