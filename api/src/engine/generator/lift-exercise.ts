import type { Candidate } from '../library/substitutes.js';
import type { ExerciseInfo } from '../stats/log.js';

/** An exercise as the generator knows it. */
export interface LiftExercise extends Candidate {
  secondary_muscles: readonly string[];
  /** What its plan or its owner says can stand in for it. */
  substitution_ids: readonly string[];
}

/** What the statistics read of it. */
export const infoOfLift = (exercise: LiftExercise): ExerciseInfo => ({
  name: exercise.name,
  primaryMuscles: exercise.primary_muscles,
  secondaryMuscles: exercise.secondary_muscles,
  libraryId: exercise.library_id,
  inputMode: exercise.input_mode,
});

/** Every exercise the lifter could be handed, by id. */
export type LiftCatalogue = ReadonlyMap<string, LiftExercise>;
