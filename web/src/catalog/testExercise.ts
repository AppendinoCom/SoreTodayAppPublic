import type { CatalogExercise } from '../api/types';

/** An exercise of the catalog for tests, with only what a test is about written out. */
export const testExercise = (change: Partial<CatalogExercise> = {}): CatalogExercise => ({
  id: 'x',
  name: 'X',
  primary_muscles: [],
  secondary_muscles: [],
  equipment: [],
  source: 'library',
  is_archived: false,
  input_mode: null,
  library_id: null,
  note: null,
  video_url: null,
  substitution_ids: [],
  movement_id: null,
  thumbnail_url: null,
  image_url: null,
  animation_url: null,
  similar_exercise: null,
  ...change,
});
