import type { UserScope } from '../../db/user-scope.js';
import { flat, type ExerciseDetailResource, type ExerciseResource } from '../../model/resources.js';
import type { ExerciseDetailReader } from './exercise-detail.js';
import type {
  CatalogEntry,
  ExerciseCatalog,
  ExerciseSearch,
  PicturedEntry,
} from './exercise-catalog.service.js';
import type { ExercisesRepository } from './exercises.repository.js';

export interface ExercisesService {
  list(userId: string): Promise<ExerciseResource[]>;
  /** One exercise in full: of the lifter, else of the library. */
  get(userId: string, id: string): Promise<ExerciseDetailResource | null>;
  search(userId: string, wanted: ExerciseSearch, limit: number): Promise<CatalogEntry[]>;
  catalog(userId: string): Promise<PicturedEntry[]>;
}

export function createExercisesService(
  scope: UserScope,
  repository: ExercisesRepository,
  catalog: ExerciseCatalog,
  detail: ExerciseDetailReader,
): ExercisesService {
  return {
    search: (userId, wanted, limit) => scope(userId, (trx) => catalog.search(trx, wanted, limit)),
    catalog: (userId) => scope(userId, (trx) => catalog.all(trx)),
    list: (userId) => scope(userId, async (trx) => (await repository.list(trx)).map(flat)),
    get: (userId, id) => scope(userId, (trx) => detail(trx, id)),
  };
}
