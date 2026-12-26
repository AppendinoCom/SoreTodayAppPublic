import type { UserTransaction } from '../../db/user-scope.js';
import type { ExerciseLibrary, LibraryExercise } from '../../library/exercise-library.js';
import type { DecodedRow } from '../../model/decode.js';
import { flat, type ExerciseDetailResource } from '../../model/resources.js';
import type { RowDataOf } from '../../model/rows.js';
import type { ExercisesRepository } from './exercises.repository.js';

type ExerciseData = RowDataOf<'exercises'>;

/** An exercise of the library as the row the app keeps of it. */
export const libraryData = (entry: LibraryExercise): ExerciseData => ({
  name: entry.name,
  primary_muscles: entry.primaryMuscles,
  secondary_muscles: entry.secondaryMuscles,
  equipment: entry.equipment,
  video_url: null,
  note: null,
  substitution_ids: [],
  input_mode: entry.inputMode,
  source: 'library',
  library_id: entry.libraryId,
  instructions: entry.instructions,
  is_archived: false,
});

/** The steps of a library exercise are the library's, also where its row was kept without them. */
function withSteps(row: DecodedRow<'exercises'>, library: ExerciseLibrary) {
  const { id, data } = row;
  const isWithout = data.source === 'library' && data.instructions.length === 0;
  const instructions = isWithout ? (library.get(id)?.instructions ?? []) : data.instructions;
  return { ...flat(row), instructions };
}

export type ExerciseDetailReader = (
  trx: UserTransaction,
  id: string,
) => Promise<ExerciseDetailResource | null>;

/** One exercise with all that is known of it: the lifter's own row over the library's. */
export const createExerciseDetailReader =
  (repository: ExercisesRepository, library: ExerciseLibrary): ExerciseDetailReader =>
  async (trx, id) => {
    const row = await repository.get(trx, id);
    const entry = library.get(id);
    if (row === null && entry === undefined) return null;
    const { countsFrom } = await repository.reference(trx, id);
    const exercise = row
      ? withSteps(row, library)
      : { ...libraryData(entry!), id, updated_at: null };
    return { ...exercise, counts_from: countsFrom };
  };
